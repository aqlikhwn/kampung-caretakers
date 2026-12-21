const http = require("http");
const { WebSocketServer, WebSocket } = require("ws");

const PORT = Number(process.env.PORT || 8080);
const ROOM_LETTERS = "ABCDEFGHJKMNPQRSTUVWXYZ";
const ROOM_CODE_LEN = 6;
const MAX_ROOMS = 500;
const HEARTBEAT_MS = 25000;

// Map<code, { host: WebSocket, client: WebSocket | null, createdAt: number }>
const rooms = new Map();

function cleanCode(raw) {
  return String(raw || "")
    .toUpperCase()
    .replace(/[\s\-_]/g, "");
}

function generateUniqueCode() {
  for (let attempt = 0; attempt < 200; attempt++) {
    let code = "";
    for (let i = 0; i < ROOM_CODE_LEN; i++) {
      code += ROOM_LETTERS[Math.floor(Math.random() * ROOM_LETTERS.length)];
    }
    if (!rooms.has(code)) return code;
  }
  return null;
}

function sendJson(ws, obj) {
  if (ws && ws.readyState === WebSocket.OPEN) {
    ws.send(JSON.stringify(obj));
  }
}

function leaveRoom(ws) {
  const code = ws._roomCode;
  if (!code) return;
  const room = rooms.get(code);
  ws._roomCode = null;
  ws._role = null;
  if (!room) return;

  if (room.host === ws) {
    if (room.client && room.client.readyState === WebSocket.OPEN) {
      sendJson(room.client, { type: "host_left" });
      room.client._roomCode = null;
      room.client._role = null;
      room.client.close(1000, "host_left");
    }
    rooms.delete(code);
    console.log(`[ROOM CLOSED] ${code} (active: ${rooms.size})`);
  } else if (room.client === ws) {
    room.client = null;
    if (room.host && room.host.readyState === WebSocket.OPEN) {
      sendJson(room.host, { type: "partner_left" });
    }
    console.log(`[CLIENT LEFT] ${code}`);
  }
}

const server = http.createServer((req, res) => {
  if (req.url === "/" || req.url === "/health") {
    res.writeHead(200, { "Content-Type": "application/json" });
    res.end(
      JSON.stringify({
        ok: true,
        service: "kampung-caretakers-relay",
        activeRooms: rooms.size,
      })
    );
    return;
  }
  res.writeHead(404);
  res.end("Not found");
});

const wss = new WebSocketServer({ server, maxPayload: 512 * 1024 });

wss.on("connection", (ws) => {
  ws.isAlive = true;
  ws._roomCode = null;
  ws._role = null;

  ws.on("pong", () => {
    ws.isAlive = true;
  });

  ws.on("message", (data, isBinary) => {
    if (isBinary) {
      const code = ws._roomCode;
      if (!code) return;
      const room = rooms.get(code);
      if (!room) return;
      const target = ws._role === "host" ? room.client : room.host;
      if (target && target.readyState === WebSocket.OPEN) {
        target.send(data, { binary: true });
      }
      return;
    }

    let msg;
    try {
      msg = JSON.parse(data.toString("utf8"));
    } catch {
      sendJson(ws, { type: "error", message: "Invalid JSON control packet." });
      return;
    }

    if (msg.type === "create") {
      leaveRoom(ws);
      if (rooms.size >= MAX_ROOMS) {
        sendJson(ws, { type: "error", message: "Relay server is full. Try again later." });
        return;
      }
      const code = generateUniqueCode();
      if (!code) {
        sendJson(ws, { type: "error", message: "Could not allocate a room code." });
        return;
      }
      rooms.set(code, { host: ws, client: null, createdAt: Date.now() });
      ws._roomCode = code;
      ws._role = "host";
      sendJson(ws, { type: "created", code });
      console.log(`[ROOM CREATED] ${code} (active: ${rooms.size})`);
      return;
    }

    if (msg.type === "join") {
      leaveRoom(ws);
      const code = cleanCode(msg.code);
      if (code.length !== ROOM_CODE_LEN) {
        sendJson(ws, { type: "error", message: "Room Code must be 6 letters (e.g. HXQMPR)." });
        return;
      }
      const room = rooms.get(code);
      if (!room) {
        sendJson(ws, { type: "error", message: `Room ${code} not found or already closed.` });
        return;
      }
      if (room.client && room.client.readyState === WebSocket.OPEN) {
        sendJson(ws, { type: "error", message: `Room ${code} is already full (2/2 players).` });
        return;
      }
      room.client = ws;
      ws._roomCode = code;
      ws._role = "client";
      sendJson(ws, { type: "joined", code });
      sendJson(room.host, { type: "partner_joined" });
      console.log(`[CLIENT JOINED] ${code}`);
      return;
    }

    if (msg.type === "ping") {
      sendJson(ws, { type: "pong" });
    }
  });

  ws.on("close", () => leaveRoom(ws));
  ws.on("error", () => leaveRoom(ws));
});

const heartbeat = setInterval(() => {
  wss.clients.forEach((ws) => {
    if (!ws.isAlive) {
      leaveRoom(ws);
      return ws.terminate();
    }
    ws.isAlive = false;
    ws.ping();
  });
}, HEARTBEAT_MS);

wss.on("close", () => clearInterval(heartbeat));

server.listen(PORT, "0.0.0.0", () => {
  console.log(`Kampung Caretakers Relay listening on port ${PORT}`);
});
