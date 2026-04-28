#!/bin/bash
# spotDL One-Click Setup
# Run this script to install everything automatically.
# Usage: bash setup.sh

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'
CHECK="${GREEN}[OK]${NC}"
FAIL="${RED}[!!]${NC}"
INFO="${BLUE}[..]${NC}"

echo ""
echo -e "${GREEN}============================${NC}"
echo -e "${GREEN}   spotDL Setup Installer   ${NC}"
echo -e "${GREEN}============================${NC}"
echo ""

INSTALL_DIR="$HOME/Music/spotdl"
CONFIG_DIR="$HOME/.spotdl"

# ── Step 1: Homebrew ──
echo -e "${INFO} Checking for Homebrew..."
if ! command -v brew &>/dev/null; then
  echo -e "${YELLOW}Homebrew not found. Installing...${NC}"
  echo "You may be asked for your Mac password."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
  echo -e "${CHECK} Homebrew installed"
else
  echo -e "${CHECK} Homebrew found"
fi

# ── Step 2: Python ──
echo -e "${INFO} Checking for Python 3.12..."
if ! command -v python3.12 &>/dev/null; then
  echo -e "${YELLOW}Installing Python 3.12...${NC}"
  brew install python@3.12
  echo -e "${CHECK} Python 3.12 installed"
else
  echo -e "${CHECK} Python 3.12 found"
fi

# ── Step 3: FFmpeg ──
echo -e "${INFO} Checking for FFmpeg..."
if ! command -v ffmpeg &>/dev/null; then
  echo -e "${YELLOW}Installing FFmpeg (needed for audio conversion)...${NC}"
  brew install ffmpeg
  echo -e "${CHECK} FFmpeg installed"
else
  echo -e "${CHECK} FFmpeg found"
fi

# ── Step 4: Create folders ──
echo -e "${INFO} Setting up folders..."
mkdir -p "$INSTALL_DIR"
mkdir -p "$CONFIG_DIR"
echo -e "${CHECK} Folders ready"

# ── Step 5: Python virtual environment ──
echo -e "${INFO} Setting up Python environment..."
if [ ! -d "$INSTALL_DIR/.venv" ]; then
  python3.12 -m venv "$INSTALL_DIR/.venv"
  echo -e "${CHECK} Python environment created"
else
  echo -e "${CHECK} Python environment exists"
fi

# ── Step 6: Install spotdl ──
echo -e "${INFO} Installing spotDL..."
source "$INSTALL_DIR/.venv/bin/activate"
pip install --upgrade spotdl pip >/dev/null 2>&1
SPOTDL_VER=$(spotdl --version 2>/dev/null || echo "unknown")
echo -e "${CHECK} spotDL v${SPOTDL_VER} installed"

# ── Step 7: Spotify credentials ──
echo ""
if [ -f "$CONFIG_DIR/config.json" ] && grep -q '"client_id"' "$CONFIG_DIR/config.json" 2>/dev/null; then
  EXISTING_ID=$(python3 -c "import json;print(json.load(open('$CONFIG_DIR/config.json'))['client_id'])" 2>/dev/null)
  # Check if it's the default shared key
  if [ "$EXISTING_ID" = "5f573c9620494bae87890c0f08a60293" ]; then
    echo -e "${YELLOW}You're using the shared default Spotify credentials.${NC}"
    echo -e "${YELLOW}These get rate-limited. You need your own (free, 2 min).${NC}"
    NEED_CREDS=true
  else
    echo -e "${CHECK} Spotify credentials configured (ID: ${EXISTING_ID:0:8}...)"
    NEED_CREDS=false
  fi
else
  NEED_CREDS=true
fi

if [ "$NEED_CREDS" = true ]; then
  echo ""
  echo -e "${GREEN}You need free Spotify API credentials:${NC}"
  echo ""
  echo "  1. Go to: https://developer.spotify.com/dashboard"
  echo "  2. Log in with your Spotify account (or create one free)"
  echo "  3. Click 'Create App'"
  echo "  4. Name: anything (e.g. 'mydownloader')"
  echo "     Description: anything"
  echo "     Redirect URI: http://localhost:8888/callback"
  echo "  5. Check the Web API checkbox, click Save"
  echo "  6. Click 'Settings', copy Client ID and Client Secret"
  echo ""
  read -p "Paste your Client ID: " CLIENT_ID
  read -p "Paste your Client Secret: " CLIENT_SECRET

  if [ -z "$CLIENT_ID" ] || [ -z "$CLIENT_SECRET" ]; then
    echo -e "${FAIL} Credentials can't be empty. Re-run setup when you have them."
    exit 1
  fi

  # Write or update config
  if [ -f "$CONFIG_DIR/config.json" ]; then
    python3 -c "
import json
with open('$CONFIG_DIR/config.json') as f: cfg=json.load(f)
cfg['client_id']='$CLIENT_ID'
cfg['client_secret']='$CLIENT_SECRET'
with open('$CONFIG_DIR/config.json','w') as f: json.dump(cfg,f,indent=4)
"
  else
    cat > "$CONFIG_DIR/config.json" << JSONEOF
{
    "client_id": "$CLIENT_ID",
    "client_secret": "$CLIENT_SECRET",
    "auth_token": null,
    "user_auth": false,
    "headless": false,
    "cache_path": "$CONFIG_DIR/.spotipy",
    "no_cache": false,
    "max_retries": 3,
    "use_cache_file": false,
    "audio_providers": ["youtube-music"],
    "lyrics_providers": ["genius", "azlyrics", "musixmatch"],
    "format": "mp3",
    "output": "$INSTALL_DIR/{artists} - {title}.{output-ext}",
    "overwrite": "skip",
    "threads": 4,
    "bitrate": null,
    "web_use_output_dir": true,
    "port": 8800,
    "host": "localhost"
}
JSONEOF
  fi
  echo -e "${CHECK} Spotify credentials saved"
fi

# ── Step 8: Set output directory ──
if [ -f "$CONFIG_DIR/config.json" ]; then
  python3 -c "
import json
with open('$CONFIG_DIR/config.json') as f: cfg=json.load(f)
if not cfg.get('output','').startswith('/'):
    cfg['output']='$INSTALL_DIR/{artists} - {title}.{output-ext}'
cfg['web_use_output_dir']=True
with open('$CONFIG_DIR/config.json','w') as f: json.dump(cfg,f,indent=4)
"
fi
echo -e "${CHECK} Downloads will save to: $INSTALL_DIR/"

# ── Step 9: Create launcher script ──
cat > "$INSTALL_DIR/start.sh" << 'LAUNCHER'
#!/bin/bash
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/.venv/bin/activate"
cd "$SCRIPT_DIR"

if [ $# -eq 0 ]; then
    echo ""
    echo "  spotDL is starting..."
    echo "  Opening http://localhost:8800 in your browser."
    echo "  Press Ctrl+C to stop."
    echo ""
    open "http://localhost:8800"
    spotdl web
else
    spotdl "$@"
fi
LAUNCHER
chmod +x "$INSTALL_DIR/start.sh"
echo -e "${CHECK} Launcher script ready"

# ── Step 10: Shell aliases ──
SHELL_RC="$HOME/.zshrc"
if [ -f "$HOME/.bashrc" ] && [ ! -f "$HOME/.zshrc" ]; then
  SHELL_RC="$HOME/.bashrc"
fi

if ! grep -q 'alias spotdl-web' "$SHELL_RC" 2>/dev/null; then
  echo "" >> "$SHELL_RC"
  echo "# spotDL (Spotify downloader)" >> "$SHELL_RC"
  echo "alias spotdl-web='$INSTALL_DIR/start.sh'" >> "$SHELL_RC"
  echo -e "${CHECK} Added 'spotdl-web' shortcut to your terminal"
else
  echo -e "${CHECK} Terminal shortcut already set up"
fi

# ── Done ──
echo ""
echo -e "${GREEN}============================${NC}"
echo -e "${GREEN}      Setup Complete!       ${NC}"
echo -e "${GREEN}============================${NC}"
echo ""
echo "  To start spotDL, do ONE of these:"
echo ""
echo "    Option A:  Double-click start.sh in Finder"
echo "               (${INSTALL_DIR}/start.sh)"
echo ""
echo "    Option B:  Open Terminal and type:"
echo "               ${INSTALL_DIR}/start.sh"
echo ""
echo "    Option C:  Open a NEW Terminal window and type:"
echo "               spotdl-web"
echo ""
echo "  Your browser will open to http://localhost:8800"
echo "  Paste any Spotify link and click Download."
echo ""
echo "  Songs are saved to: ${INSTALL_DIR}/"
echo ""
