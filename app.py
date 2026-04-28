"""
spotDL Desktop App Wrapper
Handles first-run setup and launches the web UI.
"""

import sys
import os
import json
import shutil
import subprocess
import platform
from pathlib import Path


def get_config_dir():
    return Path.home() / ".spotdl"


def get_music_dir():
    return Path.home() / "Music" / "spotdl"


def get_bundled_webui():
    """Get path to bundled web UI files inside the PyInstaller package."""
    if getattr(sys, "frozen", False):
        return Path(sys._MEIPASS) / "web-ui"
    return Path(__file__).parent / "web-ui"


def has_valid_credentials():
    cfg_file = get_config_dir() / "config.json"
    if not cfg_file.exists():
        return False
    try:
        cfg = json.loads(cfg_file.read_text())
        cid = cfg.get("client_id", "")
        return bool(cid) and cid != "5f573c9620494bae87890c0f08a60293"
    except Exception:
        return False


def show_dialog_mac(title, message, default=""):
    """Show an input dialog on macOS using osascript."""
    script = f'''
    tell application "System Events"
        activate
        set userInput to text returned of (display dialog "{message}" default answer "{default}" with title "{title}" buttons {{"Cancel", "OK"}} default button "OK")
    end tell
    return userInput
    '''
    try:
        result = subprocess.run(
            ["osascript", "-e", script],
            capture_output=True, text=True, timeout=120
        )
        if result.returncode == 0:
            return result.stdout.strip()
    except Exception:
        pass
    return None


def show_info_mac(title, message):
    """Show an info dialog on macOS."""
    script = f'''
    tell application "System Events"
        activate
        display dialog "{message}" with title "{title}" buttons {{"OK"}} default button "OK"
    end tell
    '''
    try:
        subprocess.run(["osascript", "-e", script], timeout=30)
    except Exception:
        pass


def show_dialog_windows(title, message, default=""):
    """Show an input dialog on Windows using PowerShell."""
    ps = f'''
    Add-Type -AssemblyName Microsoft.VisualBasic
    [Microsoft.VisualBasic.Interaction]::InputBox("{message}", "{title}", "{default}")
    '''
    try:
        result = subprocess.run(
            ["powershell", "-Command", ps],
            capture_output=True, text=True, timeout=120
        )
        if result.returncode == 0:
            return result.stdout.strip()
    except Exception:
        pass
    return None


def show_info_windows(title, message):
    """Show an info dialog on Windows."""
    ps = f'''
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show("{message}", "{title}")
    '''
    try:
        subprocess.run(["powershell", "-Command", ps], timeout=30)
    except Exception:
        pass


def show_dialog(title, message, default=""):
    if sys.platform == "darwin":
        return show_dialog_mac(title, message, default)
    else:
        return show_dialog_windows(title, message, default)


def show_info(title, message):
    if sys.platform == "darwin":
        show_info_mac(title, message)
    else:
        show_info_windows(title, message)


def run_setup():
    """First-run setup: collect Spotify credentials via OS-native dialogs."""
    show_info(
        "spotDL Setup",
        "Welcome to spotDL!\\n\\n"
        "You need free Spotify API credentials to use this app.\\n\\n"
        "1. Go to developer.spotify.com/dashboard\\n"
        "2. Log in and click Create App\\n"
        "3. Set Redirect URI to http://localhost:8888/callback\\n"
        "4. Check Web API, click Save\\n"
        "5. Click Settings and copy your Client ID and Secret\\n\\n"
        "Click OK when you have them ready."
    )

    client_id = show_dialog(
        "spotDL Setup",
        "Paste your Spotify Client ID:"
    )
    if not client_id:
        show_info("spotDL", "Setup cancelled. You can run the app again to try.")
        sys.exit(0)

    client_secret = show_dialog(
        "spotDL Setup",
        "Paste your Spotify Client Secret:"
    )
    if not client_secret:
        show_info("spotDL", "Setup cancelled. You can run the app again to try.")
        sys.exit(0)

    write_config(client_id.strip(), client_secret.strip())


def write_config(client_id, client_secret):
    """Write spotdl config with user credentials."""
    config_dir = get_config_dir()
    config_dir.mkdir(parents=True, exist_ok=True)
    config_file = config_dir / "config.json"

    music_dir = get_music_dir()
    music_dir.mkdir(parents=True, exist_ok=True)

    # Load existing config or start fresh
    if config_file.exists():
        try:
            cfg = json.loads(config_file.read_text())
        except Exception:
            cfg = {}
    else:
        cfg = {}

    # Set/update credentials and defaults
    cfg["client_id"] = client_id
    cfg["client_secret"] = client_secret
    cfg.setdefault("auth_token", None)
    cfg.setdefault("user_auth", False)
    cfg.setdefault("headless", False)
    cfg.setdefault("no_cache", False)
    cfg.setdefault("max_retries", 3)
    cfg.setdefault("use_cache_file", False)
    cfg.setdefault("audio_providers", ["youtube-music"])
    cfg.setdefault("lyrics_providers", ["genius", "azlyrics", "musixmatch"])
    cfg.setdefault("format", "mp3")
    cfg.setdefault("overwrite", "skip")
    cfg.setdefault("threads", 4)
    cfg.setdefault("port", 8800)
    cfg.setdefault("host", "localhost")
    cfg["web_use_output_dir"] = True

    # Set output to Music/spotdl/ for the current platform
    output_dir = str(music_dir).replace("\\", "/")
    cfg.setdefault("output", f"{output_dir}/{{artists}} - {{title}}.{{output-ext}}")

    config_file.write_text(json.dumps(cfg, indent=4))


def install_web_ui():
    """Copy bundled custom web UI to ~/.spotdl/web-ui/dist/."""
    src = get_bundled_webui()
    if not src.exists():
        return

    dest = get_config_dir() / "web-ui" / "dist"
    dest.mkdir(parents=True, exist_ok=True)

    for f in src.iterdir():
        if f.is_file():
            shutil.copy2(f, dest / f.name)


def main():
    # Ensure music directory exists
    get_music_dir().mkdir(parents=True, exist_ok=True)

    # First-run credential setup
    if not has_valid_credentials():
        run_setup()

    # Install our custom web UI
    install_web_ui()

    # Launch spotdl web
    sys.argv = ["spotdl", "web"]
    from spotdl.console.entry_point import entry_point
    entry_point()


if __name__ == "__main__":
    main()
