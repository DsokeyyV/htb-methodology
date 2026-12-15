#!/usr/bin/env bash
# htb-recon.sh — First-pass HTB recon: workspace + full TCP scan + service scan + searchsploit.
# Usage: ./htb-recon.sh <TARGET_IP> [MACHINE_NAME] [DOMAIN]
# Example: ./htb-recon.sh 10.10.10.10 example example.htb
# Run from your HTB workspace; requires sudo for Nmap SYN/OS detection.

set -uo pipefail

if [ $# -lt 1 ]; then
  echo "Usage: $0 <TARGET_IP> [MACHINE_NAME] [DOMAIN]"
  exit 1
fi

TARGET="$1"
MACHINE="${2:-$1}"
DOMAIN="${3:-${MACHINE}.htb}"
DIR="$HOME/htb/$MACHINE"

mkdir -p "$DIR"/{nmap,web,loot,exploits,notes}
cd "$DIR" || exit 1

echo "[*] Target : $TARGET"
echo "[*] Machine: $MACHINE"
echo "[*] Domain : $DOMAIN"
echo "[*] Output : $DIR"
echo

echo "[*] Step 1/3 — Full TCP port scan (fast)..."
sudo nmap -p- --min-rate 5000 -T4 -Pn -n -oN nmap/allports.nmap "$TARGET"

PORTS=$(grep -oP '^\d+(?=/tcp)' nmap/allports.nmap | sort -n | paste -sd, || true)

if [ -z "$PORTS" ]; then
  echo "[!] No open TCP ports found."
  echo "    - Is the VPN connected (tun0)? Does the target respond to ping?"
  echo "    - Try a slower scan: sudo nmap -p- -T3 -Pn -n $TARGET"
  exit 1
fi

echo "$PORTS" | tr ',' '\n' > nmap/ports.txt
echo "[+] Open ports: $PORTS"
echo

echo "[*] Step 2/3 — Deep service scan on open ports..."
sudo nmap -sC -sV -O -Pn -p "$PORTS" \
  -oN nmap/services.nmap -oX nmap/services.xml "$TARGET" || true
echo

echo "[*] Step 3/3 — Searchsploit matches for detected services..."
if command -v searchsploit >/dev/null 2>&1 && [ -s nmap/services.xml ]; then
  searchsploit --nmap nmap/services.xml 2>/dev/null | head -n 60 || true
else
  echo "[!] searchsploit not available or services.xml missing — run searchsploit manually."
fi

echo
echo "[*] Recon done. Files:"
echo "    nmap/allports.nmap"
echo "    nmap/ports.txt"
echo "    nmap/services.nmap"
echo "    nmap/services.xml"
echo
echo "[*] Next steps:"
echo "    export TARGET=$TARGET MACHINE=$MACHINE DOMAIN=$DOMAIN"
echo "    export LHOST=\$(ip -4 addr show tun0 | grep -oP '(?<=inet\\s)\\d+(\\.\\d+){3}')"
echo "    echo \"$TARGET $MACHINE $DOMAIN\" | sudo tee -a /etc/hosts"
echo "    - Web ports?   -> docs/02-web.md"
echo "    - Other ports? -> docs/03-services.md"
echo "    - AD ports?    -> docs/07-active-directory.md"
echo "    - UDP scan: sudo nmap -Pn -sU --top-ports 100 --open -T4 --max-retries 1 --host-timeout 10m -oN nmap/udp-top100.nmap $TARGET"
