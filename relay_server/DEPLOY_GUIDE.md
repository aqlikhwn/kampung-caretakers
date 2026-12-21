# Free Cloud Relay Server — Deploy Guide (4 Clicks)

This tiny Node.js WebSocket relay lets **Kampung Caretakers** work **just like *Among Us***: Host clicks **Create Room**, gets a random **6-letter Room Code** (e.g. `H X Q M P R`), and Player 2 joins from **any different Wi-Fi, house, or mobile hotspot** with zero IP addresses or VPNs!

---

## Option A — Deploy Free on Render.com (Recommended)

1. Push your latest `kampung-caretakers` repo (including this `relay_server/` folder) to GitHub (`@aqlikhwn/kampung-caretakers`).
2. Go to **[https://render.com](https://render.com)** → Sign in with GitHub → click **`New +`** → **`Web Service`** → choose **`kampung-caretakers`**.
3. Fill in these **exact 4 fields** and pick the **Free** plan:
   - **Root Directory:** `relay_server`
   - **Runtime:** `Node`
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
4. Click **`Create Web Service`**. Wait ~1 minute for `Live`, then copy your URL (e.g. `https://kampung-relay.onrender.com`).

> **Note:** Free Render services sleep after 15 minutes idle and wake up in ~20–30 seconds on the first connection — `NetworkManager` automatically waits up to **40 s** for it!

---

## Connect the Game to Your Relay URL

- **Per-PC (quickest):** Open **Online Co-op (2P)** → set **Mode** to **`Online Internet (Among Us Relay)`** → paste `wss://kampung-relay.onrender.com` into the **Relay URL** box (`https://` is auto-converted to `wss://` and saved automatically!).
- **Built-in for all teammates & `.exe` exports (optional):** Open [`systems/network_manager.gd`](../systems/network_manager.gd) and set:
  ```gdscript
  const DEFAULT_RELAY_URL := "wss://kampung-relay.onrender.com"
  ```
  Push to GitHub — now nobody has to paste the URL again!

---

## Option B — Run Locally (Testing Relay on 1 PC)

```bash
cd relay_server
npm install
npm start
```

Then set **Relay URL** in the game to `ws://127.0.0.1:8080`.
