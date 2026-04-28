#!/bin/bash
# Launch spotdl web UI
# Usage: ./start.sh           (starts web UI on http://localhost:8800)
#        ./start.sh download <spotify-url>  (download from CLI)

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
source "$SCRIPT_DIR/.venv/bin/activate"
cd "$SCRIPT_DIR"

if [ $# -eq 0 ]; then
    echo "Starting spotdl web UI at http://localhost:8800 ..."
    echo "Press Ctrl+C to stop."
    open "http://localhost:8800"
    spotdl web
else
    spotdl "$@"
fi
