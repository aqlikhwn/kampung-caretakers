# Kampung Caretakers — Online Split-Screen Co-op Guide (Ready-Made Room Codes)

Play **Kampung Caretakers** online right out of the box using a random **6-letter Room Code** (e.g. `H X Q M P R`, no confusing `I / L / O` letters) — **zero links to paste, zero server deployment, zero accounts, zero VPNs** — while **both Host and Client keep the full 2-Player Split-Screen view** (`Left = P1`, `Right = P2`).

![Online Split-Screen Co-op Architecture](images/online_coop_architecture.svg)

---

## Dual-Transport Architecture (Zero Setup Required)

`res://systems/network_manager.gd` (`NetworkManager`) runs a unified **21-op packet layer** over two built-in transports:

| Mode | Transport | Works Across | Setup Needed |
|---|---|---|---|
| **Online Internet — Anywhere (Ready-Made)** *(Default)* | Pure-GDScript **MQTT 3.1.1 over Secure WebSocket (`wss://`)** with automatic 3-broker cloud failover (`EMQX` → `HiveMQ` → `Mosquitto`) | **Different Wi-Fi, houses, campuses, mobile hotspots, or 1 PC** | **Zero setup — works immediately!** |
| **Local / Same Wi-Fi Only (No Internet)** | Godot **`ENetMultiplayerPeer`** (UDP `7777`) + **`PacketPeerUDP`** discovery (UDP `7778`) | Same PC (2 Godot windows) or Same Wi-Fi / LAN offline | **Zero setup — no internet needed!** |

- **Authority Model:** Host-authoritative (Player 1 runs timers, harmony drain, task spawning with monotonic `net_id`s, Jolt physics, and villager AI).
- **Bandwidth & Latency Polish:**
  - **Host → Client:** `~15 Hz` (`0.066 s`) Cloud / `20 Hz` (`0.05 s`) LAN world & HUD snapshots, task spawns/states, auto-re-request for missed spawns, and mirrored SFX, feedback popups, parcel toss arcs, NPC celebrations, emotes, and shift epilogues.
  - **Client → Host:** Delta-compressed movement streaming (sends immediately on change; `15 Hz` Cloud / `30 Hz` LAN while moving, `~3 Hz` idle) + reliable tap input ops.
  - **Zero-Latency Client Mini-Games:** Player 2's *Among Us*-style mini-games and Moral Advice Choices run immediately on the right half of the Client's screen, syncing progress and results back to Host.
- **Disconnect Safety:** MQTT **Last Will & Testament (LWT)** + explicit leave notifications let both players detect unexpected closes cleanly.

---

## How to Play Online (Same Steps Everywhere!)

### Across Different Wi-Fi / Houses / Hotspots (or 1 PC Test)
1. Both players open **Kampung Caretakers** (Godot 4.8 or exported `.exe`).
   *(For 1-PC testing in Godot 4.8: **`Debug` → `Customize Run Instances…` → Multiple Instances → `2` → `F5`**.)*
2. Both click **`ONLINE CO-OP  (2P)`** — **`Online Internet — Anywhere (Ready-Made)`** is already selected!
3. **Host (P1):** Enter your name → click **`Create Room`** → click **`Copy Code`** and send the 6-letter code (e.g. `H X Q M P R`) to Player 2 via WhatsApp/Discord.
4. **Client (P2):** Enter your name → paste/type the 6-letter code (`HXQMPR`, spaces optional) → click **`Join Room`**.
5. **Host (P1):** Pick any level (1–10) and click **`▶  START ONLINE SHIFT`**.

### Playing Offline on Same Wi-Fi / LAN (No Internet)
1. Switch **Mode** to **`Local / Same Wi-Fi Only (No Internet)`** on both PCs.
2. Host clicks **`Create Room`**, shares the 6-letter code, and Client clicks **`Join Room`**.
   *(Tip: raw IPv4 like `192.168.1.12` or `127.0.0.1` is also accepted in the Room Code field as a LAN fallback if a router blocks UDP broadcasts.)*

---

## Online Controls & HUD Differences

- **Client (P2) Dual Controls:** On the Client's own keyboard, **both** control layouts work for Player 2 (movement, interact, mini-games, moral choices, toss, dash, emote):
  - **Left-hand comfortable layout:** `WASD` + `E` / `Space` + `F` + `Q` + `Shift` / `C` + `R`
  - **Standard P2 layout:** `Arrows` + `Enter` + `/` / `R-Shift` + `.` / `;` + `,` / `R-Ctrl` / `Numpad 0` + `'` / `Backspace` / `Numpad 1`
- **Clear HUD Badges:**
  - Host screen labels: `YOU (HOST)` (left) & `ONLINE PARTNER` (right)
  - Client screen labels: `ONLINE HOST` (left) & `YOU (CLIENT)` (right)
- **Overlay & Pause Behavior:**
  - **`[M]`** (Full Map) and **`[T]`** (Task Reference) stay **local** in Online mode so checking the map never freezes your partner.
  - **`[ESC]`** pauses and resumes **both** players together.
- **Camera Independence:** Each player can press **`[V]`** to switch between `TPP Cam`, `High Cam`, and `Top Cam` independently (synced cleanly for TPP directional movement).

---

## Troubleshooting

| Issue | Likely Cause | Fix |
|---|---|---|
| Cloud mode takes a few seconds to join | Broker failover (`EMQX` → `HiveMQ` → `Mosquitto`) | Wait ~3–8 seconds — Client automatically searches all 3 brokers to find Host |
| "Could not reach Online Cloud servers" | No internet or strict campus firewall blocking WSS ports `8084/8884/8081` | Use a mobile hotspot, or switch **Mode** to **`Local / Same Wi-Fi Only (No Internet)`** |
| Local code not found on Same Wi-Fi | Windows Firewall blocking UDP `7777` / `7778` | Allow Godot / `KampungCaretakers.exe` on **Private networks** in Windows Defender Firewall |
| Partner disconnects mid-shift | Network drop or closed window | Both sides return safely to the Online Lobby; Host can share the same Room Code for quick rejoin |

> **Privacy Note:** Because the ready-made Online Internet mode uses public community MQTT brokers (`broker.emqx.io`, `broker.hivemq.com`, `test.mosquitto.org`), it is ideal for student projects, demos, and co-op gameplay without sending personal passwords or sensitive data. An optional private self-hostable Node.js relay is also kept in [`relay_server/DEPLOY_GUIDE.md`](../relay_server/DEPLOY_GUIDE.md) if you ever want your own dedicated server.

---

*Related Docs:* [README](../README.md) · [Task List Reference](TASK_LIST_REFERENCE.md) · [Map Reference](KAMPUNG_MAP_REFERENCE.md) · [Optional Private Relay](../relay_server/DEPLOY_GUIDE.md)
