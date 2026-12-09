# Deadlock Mod Shortcut

[English](README.md) | [Español](README.es.md)

Launch **Deadlock** with mods in a single double-click from a dedicated Windows shortcut. The tool doesn't touch your normal Steam / desktop Deadlock icon.

Create as many shortcuts as you like, each pointing to its own folder of `.vpk` mods (for example, one icon for Jump School, another for skins/HUD mods, and another for local practice). No `.exe` and nothing extra to install: it runs on Windows PowerShell 5.1 and WinForms.

## Focus & Design

- **Double-Click & Play:** Once a shortcut is created, just double-click it to launch Deadlock with that shortcut's mod folder active, with no launcher window to keep open.
- **Multiple Mod Shortcuts:** Create separate shortcuts with different names, icons, launch options, and source mod folders: one with all your mods, another with just a few. Each shortcut copies its own `.vpk` set into `game\citadel\addons\` on launch and removes it when Deadlock closes.
- **Normal Deadlock Left Untouched:** Your regular Steam or desktop Deadlock icon still opens the game unmodded (if you haven't modded it yourself): `gameinfo.gi` is only patched and managed VPKs are only placed in `addons\` while a modded shortcut session is running, and both are cleaned up automatically when Deadlock closes.

## Features

- **Instant EN / ES Language Switcher:** Built-in `EN` and `ES` buttons switch the entire interface and background launcher messages between English and Rioplatense Spanish and remember your choice.
- **Steam Auto-Detection:** Scans Steam's `libraryfolders.vdf` across all drives to find `game\citadel\gameinfo.gi`, or lets you browse manually.
- **VPK Sync for Multiple Mods and Duplicate Names:**
  - Scans your chosen source mods folder (including subfolders) for `.vpk` files.
  - Handles 0, 1, or multiple mods, multi-chunk VPKs (`*_dir.vpk` + `*_000.vpk`), and duplicate filenames (such as multiple mods named `pak01_dir.vpk`) by assigning sequential `pakNN_dir.vpk` slots in `game\citadel\addons\`.
  - **Protects Existing VPKs:** Never overwrites or deletes pre-existing `.vpk` files you already had in `addons\`, and asks before enabling `citadel/addons` if unmanaged VPKs are detected.
- **Optional Shortcut Customization:** Choose destination folder (defaults to Desktop), custom shortcut name, and custom `.ico`, `.exe`, or image icon (`.png`, `.jpg`, `.jpeg`, `.bmp` — automatically converted into a multi-size `.ico` without stretching).
- **Optional Launch Controls:**
  - **Direct Map Load:** Pass `+map <map_name>` on launch.
  - **Load Map Twice (F7 Console):** Waits for the first map load in `console.log`, focuses Deadlock, opens the console with `F7`, sends `map <map_name>`, and closes the console (useful for custom maps such as Jump School without writing permanent keybinds).
  - **`+sv_cheats 1`:** Toggle for local/practice sessions.
- **One-Click Cleanup & Repair:** The **Remove All Mods & Repair gameinfo.gi** button restores `gameinfo.gi`, removes any leftover managed VPKs and generated icons, deletes shortcuts created by this tool (shortcuts you moved or copied by hand must be deleted manually), and leaves any pre-existing user VPKs untouched.

## Requirements

- Windows 10 / 11 (Windows PowerShell 5.1, built into Windows)
- Steam + Deadlock installed

## How to Use

1. Download and extract the release folder anywhere permanent on your PC (keep the extracted folder intact, since created shortcuts invoke `scripts\Launch.ps1` inside it).
2. Double-click **`Deadlock Mod Shortcut.bat`**.
3. Verify the **Deadlock Installation** path (auto-detected via Steam libraries, or click **Browse...**).
4. Select the **Source Mods Folder** containing the `.vpk` file(s) you want for this shortcut.
5. *(Optional)* Choose a shortcut folder, custom name, custom icon, direct map, double-load toggle, or `+sv_cheats 1`.
6. Click **Create / Update Mod Shortcut**.
7. Repeat with a different shortcut name and mods folder whenever you want another separate modded icon.
8. Double-click any created shortcut to play with those mods; your regular Steam/Desktop Deadlock icon isn't touched by this tool.

## How It Works

- When you double-click a **modded shortcut**, the background script copies that profile's source `.vpk` files into `game\citadel\addons\` as `pakNN_dir.vpk`, inserts three tagged lines (`// deadlock-mod-shortcut`) into `game\citadel\gameinfo.gi`, and starts Deadlock via Steam (`steam.exe -applaunch 1422450 ...`).
- Deadlock locks `gameinfo.gi` and active `.vpk` files while running. The background script waits until Deadlock closes, then removes the tagged lines to restore `gameinfo.gi` byte-for-byte and removes the `.vpk` files it copied from `addons\` (never touching pre-existing user VPKs).
- If a power outage or a killed background script leaves `gameinfo.gi` patched or managed VPKs in `addons\`, the next modded shortcut launch or **Remove All Mods & Repair gameinfo.gi** cleans up those leftovers automatically.

## Important Disclaimer

Modifying game files (`gameinfo.gi` and loading custom `.vpk` addons) is done entirely at your own risk. Restoring `gameinfo.gi` on exit only keeps normal launches clean and is **not** a guarantee against anti-cheat, VAC, or game bans. Always check Valve's and Deadlock's current modding rules before using mods, especially in online matchmaking. If you already enabled mods by hand or with another tool before, normal Deadlock will also load the `.vpk` files in `addons\` (the app notes it if detected).

## License

MIT License — Copyright (c) 2026 Plufito. See [LICENSE](LICENSE).
