#!/bin/bash
# macOS: double-click to start Image Optimizer.
# Works from any location. First run (or after moving the folder) sets up Python + Pillow once.
cd "$(dirname "$0")" || exit 1

pause_and_exit() { echo; read -r -p "Press Enter to close" _; exit 1; }

# macOS privacy check: Terminal needs permission to read this folder (e.g. Documents, Desktop, Downloads).
if ! head -c1 app.py >/dev/null 2>&1; then
  echo "macOS is blocking Terminal from reading this folder:"
  echo "  $(pwd)"
  echo
  echo "Fix: System Settings → Privacy & Security → Files and Folders → Terminal"
  echo "     turn on access for this folder (e.g. \"Documents Folder\"),"
  echo "     or allow the macOS pop-up if it appears. Then double-click start.command again."
  pause_and_exit
fi

# Create the Python environment only if it doesn't exist or is broken. Never delete a working one.
if ! .venv/bin/python -c "import sys" >/dev/null 2>&1; then
  echo "Setting up Python environment (one time only)…"
  rm -rf .venv 2>/dev/null
  python3 -m venv .venv || {
    echo "Could not create the Python environment. Make sure Python 3.9+ is installed:"
    echo "  https://www.python.org/downloads/"
    pause_and_exit; }
fi

# Install Pillow if it's missing (needs internet once).
if ! .venv/bin/python -c "import PIL" >/dev/null 2>&1; then
  echo "Installing Pillow (one time only, needs internet)…"
  .venv/bin/python -m pip install --upgrade pip -q && .venv/bin/python -m pip install -r requirements.txt -q || {
    echo "Installing Pillow failed. Check your internet connection and try again."
    pause_and_exit; }
fi

.venv/bin/python app.py || pause_and_exit
