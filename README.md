# spotDL - Download Music from Spotify

Download songs, playlists, and albums from Spotify with a simple web interface.
Paste a Spotify link, click Download. That's it.

---

## Easiest Way: Download the App

No install needed. Just download, double-click, and go.

| Platform | Download |
|----------|----------|
| **Mac** | [spotDL-mac.dmg](https://github.com/joshlin2201/spotdl-ui/releases/latest/download/spotDL-mac.dmg) |
| **Windows** | [spotDL.exe](https://github.com/joshlin2201/spotdl-ui/releases/latest/download/spotDL.exe) |

**Mac**: Open the DMG, drag spotDL to Applications, double-click to run.
**Windows**: Download the .exe, double-click to run. If Windows warns you, click "More info" then "Run anyway".

On first launch, it will ask for your free Spotify credentials (see below).

---

## Before You Start (both Mac and Windows)

You need a free Spotify developer account. This takes about 60 seconds:

1. Open **https://developer.spotify.com/dashboard**
2. Log in with your Spotify account (or make a free one)
3. Click **Create App**
4. Fill in:
   - **App name**: anything (e.g. `mydownloader`)
   - **App description**: anything (e.g. `personal use`)
   - **Redirect URI**: `http://localhost:8888/callback`
5. Check the **Web API** box, click **Save**
6. On your app's page, click **Settings**
7. Copy the **Client ID** and **Client Secret** — you'll paste these during setup

---

## Setup - Windows

### Step 1: Install Python

1. Go to **https://www.python.org/downloads/**
2. Click the big yellow **Download Python** button
3. Run the installer
4. **IMPORTANT**: Check the box at the bottom that says **"Add Python to PATH"**
5. Click **Install Now**

### Step 2: Run Setup

1. Download `setup-windows.bat` to your computer
2. Double-click it
3. If Windows warns you, click **More info** then **Run anyway**
4. Paste your Spotify Client ID and Client Secret when asked
5. Done!

### Step 3: Start Downloading

Double-click the **spotDL** shortcut on your Desktop.

Your browser opens. Paste any Spotify link and click Download.

Songs are saved to `C:\Users\YourName\Music\spotdl\`

To stop, close the black command window.

---

## Setup - Mac

### Step 1: Run Setup

Open **Terminal** (press `Cmd + Space`, type `Terminal`, hit Enter) and paste:

```
bash ~/Music/spotdl/setup.sh
```

It installs everything automatically and asks for your Spotify credentials.

> **Don't have the setup file yet?** You need to copy the `setup.sh` file to
> `~/Music/spotdl/` first. Create the folder if it doesn't exist.

### Step 2: Start Downloading

Open Terminal and type:

```
spotdl-web
```

Your browser opens to **http://localhost:8800**. Paste any Spotify link and click Download.

Songs are saved to `~/Music/spotdl/`

To stop, press `Ctrl + C` in Terminal.

---

## How to Use

### Downloading Music

1. Open Spotify (the app or open.spotify.com)
2. Find a song, playlist, or album
3. Click the **three dots** (or right-click) and choose **Share > Copy link**
4. Go to spotDL in your browser
5. Paste the link and click **Fetch Tracks**
6. Click **Download All** — or pick individual tracks with the checkboxes
7. Watch the progress update in real time

### Choosing Quality

Right at the top of the page you'll see:

- **Format**: MP3 (small files), FLAC (best quality), OGG, M4A, WAV
- **Quality**: 128k (smallest) to 320k (best for MP3)
- **Source**: Where the audio comes from — YT Music works best

Just click the one you want. It saves automatically.

### Changing the Download Folder

There's a folder bar at the very top of the page showing where files are saved.
Click on it, type a new path, and click **Save**.

### Search (No Link Needed)

Click the **Search** tab. Type a song name, artist, or album. Click any result to download it.

---

## What You Can Download

| Type | What to paste |
|------|---------------|
| **One song** | `https://open.spotify.com/track/...` |
| **Whole playlist** | `https://open.spotify.com/playlist/...` |
| **Full album** | `https://open.spotify.com/album/...` |
| **Everything by an artist** | `https://open.spotify.com/artist/...` |

Or just use the **Search** tab — no link needed.

---

## Where Are My Files?

| Platform | Default folder |
|----------|---------------|
| **Mac** | `~/Music/spotdl/` (open Finder > Go > Home > Music > spotdl) |
| **Windows** | `C:\Users\YourName\Music\spotdl\` (open File Explorer > Music > spotdl) |

You can change this at the top of the page or in the Settings tab.

---

## Settings Explained

| Setting | What it does |
|---------|-------------|
| **Format** | MP3 = small files, FLAC = best quality, WAV = uncompressed |
| **Bitrate** | Higher = better sound, bigger files. 320k is the max for MP3 |
| **Source** | Where audio comes from. YT Music works best for most songs |
| **SponsorBlock** | Removes sponsor segments from audio |
| **Generate LRC** | Creates synced lyrics files next to your music |
| **Track Numbering** | Adds 01, 02, etc. to playlist downloads so they stay in order |
| **Create M3U** | Makes a playlist file your music player can read |
| **Threads** | How many songs download at once (4 is fine) |
| **Overwrite** | "Skip" means it won't re-download songs you already have |

---

## Troubleshooting

### Nothing happens when I paste a link
- Make sure the link starts with `https://open.spotify.com/`
- Try opening the link in your browser first to make sure it's valid

### "Fetch failed" or "Rate limited"
- Your Spotify credentials may be wrong or expired
- **Mac**: Re-run `bash ~/Music/spotdl/setup.sh`
- **Windows**: Re-run `setup-windows.bat`

### Downloads show "Error"
- Click the **Retry** button — sometimes it's a temporary issue
- Try switching the Source from "YT Music" to "YouTube" (some songs are only on one)
- Very new or very obscure songs might not be available

### "command not found" (Mac)
- Open a **new** Terminal window (the shortcut only works in new windows)
- Or type the full path: `~/Music/spotdl/start.sh`

### "Python is not recognized" (Windows)
- You need to reinstall Python
- Make sure to check **"Add Python to PATH"** during installation

### Port 8800 already in use
- Another spotDL is already running. Close its window first
- **Mac**: `kill $(lsof -t -i:8800)` in Terminal
- **Windows**: Open Task Manager, find Python, and End Task

### No sound / broken files
- FFmpeg might be missing
- **Mac**: Open Terminal, type `brew install ffmpeg`
- **Windows**: Re-run `setup-windows.bat` (it installs FFmpeg automatically)

---

## Updating spotDL

### Mac
```
source ~/Music/spotdl/.venv/bin/activate
pip install --upgrade spotdl
```

### Windows
Open Command Prompt and type:
```
pip install --upgrade spotdl
```

---

## Starting spotDL (quick reference)

### Mac

| Method | How |
|--------|-----|
| Terminal shortcut | Type `spotdl-web` in Terminal |
| Direct | `~/Music/spotdl/start.sh` |

### Windows

| Method | How |
|--------|-----|
| Desktop shortcut | Double-click **spotDL** on Desktop |
| Start menu | Open Command Prompt, type `spotdl web` |
| Direct | Double-click `Start spotDL.bat` in Music\spotdl |

The web interface is always at **http://localhost:8800**

---

## File Structure

### Mac
```
~/Music/spotdl/
  start.sh           <- Double-click or run to start
  setup.sh           <- Run to install or fix issues
  *.mp3              <- Your downloaded music

~/.spotdl/
  config.json        <- Your settings and credentials
  web-ui/            <- The web interface
```

### Windows
```
C:\Users\You\Music\spotdl\
  Start spotDL.bat   <- Double-click to start
  setup-windows.bat  <- Run to install or fix issues
  *.mp3              <- Your downloaded music

C:\Users\You\.spotdl\
  config.json        <- Your settings and credentials
  web-ui\            <- The web interface
```
