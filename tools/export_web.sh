#!/usr/bin/env bash
# Export NIO: Cyber Combat for Web with Godot 4.8.
# Prerequisites: Godot 4.8 editor binary + 4.8 export templates installed.
#   Templates: Editor > Manage Export Templates > Install from file
#   (Godot_v4.8-stable_export_templates.tpz from the 4.8-stable release)
set -euo pipefail
GODOT="${GODOT_BIN:-godot}"
cd "$(dirname "$0")/.."
mkdir -p build/web
echo "Importing project..."
"$GODOT" --headless --path . --import
echo "Exporting Web preset..."
"$GODOT" --headless --path . --export-release "Web" "build/web/index.html"
echo "Done. Serve build/web with any static server, e.g.:"
echo "  python3 -m http.server 8000 --directory build/web"
echo "Then open http://localhost:8000"
