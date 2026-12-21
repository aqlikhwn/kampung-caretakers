# Kampung Caretakers — Online Split-Screen Co-op Guide

Play **Kampung Caretakers** across two windows or two PCs using Godot 4.8's built-in **`ENetMultiplayerPeer`**, while **both Host and Client keep the full 2-Player Split-Screen view** (`Left = P1`, `Right = P2`).

![Online Split-Screen Co-op Architecture](images/online_coop_architecture.svg)

---

## How It Works

- **Networking Autoload:** `res://systems/network_manager.gd` (`NetworkManager`) registered in `project.godot`.
- **Protocol:** Native **`ENetMultiplayerPeer`** over **UDP Port `7777`**.
- **Authority Model:** Host-authoritative (Player 1 runs timers, harmony drain, task spawning with monotonic `net_id`s, Jolt physics, and villager AI).
- **Bandwidth & Latency Polish:**
  - **Host → Client:** `20 Hz` world & HUD snapshots, task spawns/states, auto-re-request for missed spawns, and mirrored SFX, feedback popups, parcel toss arcs, NPC celebrations, emotes, and shift epilogues.
  - **Client → Host:** `30 Hz` held movement streaming + reliable tap input RPCs (interact, tool, toss, dash, emote, camera mode sync).
  - **Zero-Latency Client Mini-Games:** Player 2's *Among Us*-style mini-games and Moral Advice Choices run immediately on the right half of the Client's screen, syncing progress/results back to Host.

---

## Quick Start Scenarios

### 1. Test on 1 PC (Two Godot Instances)
1. Open the project in **Godot 4.8**.
2. Go to **`Debug` → `Customize Run Instances…`**.
3. Enable **Multiple Instances**, set count to **`2`**, and press **`F5`**.
4. **Window 1 (Host / P1):** Click **`ONLINE CO-OP  (2P)`** → keep UDP Port **`7777`** → click **`Create Online Room`**.
5. **Window 2 (Client / P2):** Click **`ONLINE CO-OP  (2P)`** → leave IP as **`127.0.0.1`** and Port **`7777`** → click **`Join Online Room`**.
6. **Window 1:** Select any level (1–10) and click **`▶  START ONLINE SHIFT`**.

### 2. Same Wi-Fi / LAN (Two PCs)
1. Both players launch **Kampung Caretakers** (Godot 4.8 editor or exported `.exe`).
2. **Host (P1):** Open **`ONLINE CO-OP  (2P)`** → enter your name → click **`Create Online Room`** → click **`Copy IP`** next to your detected **LAN IP** and send it to Player 2.
3. **Client (P2):** Open **`ONLINE CO-OP  (2P)`** → enter your name → paste the Host's LAN IP (Port **`7777`**) → click **`Join Online Room`**.
4. **Host (P1):** Choose a level and click **`▶  START ONLINE SHIFT`**.

### 3. Different Wi-Fi / Over the Internet
Because direct ENet connects peer-to-peer over UDP port **`7777`**:
- **Option A — Virtual LAN (Recommended, no router setup):** Install **[Tailscale](https://tailscale.com/)** or **ZeroTier** on both PCs, join the same private network, and have Player 2 connect using Player 1's Tailscale/ZeroTier IPv4 address.
- **Option B — Router Port Forwarding:** Forward **UDP port `7777`** on the Host's router to the Host PC's local IP, then share the Host's public IP with Player 2.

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
| Client cannot connect on same Wi-Fi | Windows Firewall blocking UDP `7777` | Allow Godot / `KampungCaretakers.exe` on **Private networks** in Windows Defender Firewall |
| Cannot connect on university / campus Wi-Fi | AP / Client Isolation blocks peer-to-peer traffic | Use **Tailscale**, a phone hotspot, or test with **ZeroTier** |
| "Failed to create server" | Port `7777` already used by another instance | Close stray Godot windows or change UDP port on both Host & Client (e.g., `7778`) |
| Partner disconnects mid-shift | Network drop or closed window | Both sides return safely to the Online/Menu state with disconnect feedback; re-host and rejoin |

---

*Related Docs:* [README](../README.md) · [Task List Reference](TASK_LIST_REFERENCE.md) · [Map Reference](KAMPUNG_MAP_REFERENCE.md)
