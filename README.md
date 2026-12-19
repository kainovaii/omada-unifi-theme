# Omada SDN — UniFi Dark Theme

A clean CSS theme that brings the **UniFi Network Dark UI** look (`#0b111e` background, `#151c2c` cards, `#006fff` accents) to **TP-Link Omada SDN Controller v6.x**.

## Prerequisites
* **Omada SDN Controller v6.x** (Linux / Proxmox LXC) with **Dark Mode enabled** in the UI.
* `zip` and `unzip` installed (`apt install -y zip unzip`).

## Quick Install (Script)

1. Clone the repo and create `apply-theme.sh`:
   ```bash
   git clone https://github.com<your-username>/<your-repo>.git /opt/omada-unifi-theme
   ```
   ```bash
   #!/bin/bash
   set -e
   JAR=\$(ls /opt/tplink/EAPController/lib/omada-web-*-local.jar | head -n 1)
   cp -n "JAR" "{JAR}.bak"
   mkdir -p /tmp/omada_patch/static
   cp /opt/omada-unifi-theme/unifi.css /tmp/omada_patch/static/
   unzip -p "\$JAR" "static/index.html" > /tmp/omada_patch/static/index.html
   grep -q "unifi.css" /tmp/omada_patch/static/index.html || sed -i 's|</head>|<link rel="stylesheet" href="./unifi.css" /></head>|' /tmp/omada_patch/static/index.html
   (cd /tmp/omada_patch && zip -u "\$JAR" static/unifi.css static/index.html)
   rm -rf /tmp/omada_patch
   tpeap stop && tpeap start
   ```

2. Run it (and re-run after each Omada update):
   ```bash
   chmod +x /opt/omada-unifi-theme/apply-theme.sh && /opt/omada-unifi-theme/apply-theme.sh
   ```

## Browser-Only Alternative (No Server Edit)
1. Enable **Dark Mode** in Omada.
2. Install the **Stylus** browser extension, click **Write style for this URL**, paste `unifi.css`, and save.

## Revert
```bash
cp /opt/tplink/EAPController/lib/omada-web-*-local.jar.bak /opt/tplink/EAPController/lib/omada-web-*-local.jar && tpeap stop && tpeap start
```
