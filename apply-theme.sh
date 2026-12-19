#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OMADA_LIB="/opt/tplink/EAPController/lib"
CSS_SOURCE="$SCRIPT_DIR/unifi.css"
JAR_FILE=$(ls "$OMADA_LIB"/omada-web-*-local.jar | head -n 1)
TMP_DIR="/tmp/omada_unifi_patch"

if [ -z "$JAR_FILE" ]; then
  echo "Error: omada-web-*-local.jar not found in $OMADA_LIB"
  exit 1
fi

echo "Backing up $JAR_FILE..."
cp -n "$JAR_FILE" "${JAR_FILE}.bak"

rm -rf "$TMP_DIR" && mkdir -p "$TMP_DIR/static"
cp "$CSS_SOURCE" "$TMP_DIR/static/unifi.css"

echo "Extracting and patching static/index.html..."
unzip -p "$JAR_FILE" "static/index.html" > "$TMP_DIR/static/index.html"

if ! grep -q "unifi.css" "$TMP_DIR/static/index.html"; then
  sed -i 's|</head>|<link rel="stylesheet" type="text/css" href="./unifi.css" /></head>|g' "$TMP_DIR/static/index.html"
fi

echo "Updating JAR archive..."
(cd "$TMP_DIR" && zip -u "$JAR_FILE" static/unifi.css static/index.html)
rm -rf "$TMP_DIR"

echo "Restarting Omada Controller..."
tpeap stop && tpeap start

echo "Done! Hard-refresh your browser (Ctrl + F5)."
