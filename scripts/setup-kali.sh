#!/usr/bin/env bash
# setup-kali.sh — Install the HTB methodology toolchain on Kali / Parrot (Debian-based).
# Usage: chmod +x scripts/setup-kali.sh && ./scripts/setup-kali.sh
# Safe to re-run: missing packages/tools are installed, existing ones are skipped.

set -uo pipefail

if ! command -v apt-get >/dev/null 2>&1; then
  echo "[!] This script targets Kali/Parrot (apt-get not found). Stopping."
  exit 1
fi

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  SUDO="sudo"
fi

echo "[*] Updating package lists..."
$SUDO apt-get update

APT_PKGS=(
  nmap rustscan masscan netcat-traditional ncat socat rlwrap tcpdump tshark
  ffuf feroxbuster gobuster dirb nikto whatweb wafw00f wpscan nuclei sqlmap
  smbclient smbmap enum4linux-ng ldap-utils ldapdomaindump rpcbind nfs-common
  snmp onesixtyone nbtscan dnsutils dnsrecon dnsenum fierce
  seclists wordlists crunch cewl john hashcat hydra medusa
  python3-pip pipx golang-go build-essential
  krb5-user freerdp2-x11 freerdp3-x11 openssl net-tools tmux jq ripgrep tree
  proxychains4 sshuttle sshpass cifs-utils ntpdate chisel
  impacket-scripts netexec evil-winrm bloodhound.py certipy-ad
)

echo "[*] Installing apt packages (unavailable ones are skipped)..."
for pkg in "${APT_PKGS[@]}"; do
  if dpkg -s "$pkg" >/dev/null 2>&1; then
    continue
  fi
  if $SUDO DEBIAN_FRONTEND=noninteractive apt-get install -y "$pkg" >/dev/null 2>&1; then
    echo "  [+] $pkg"
  else
    echo "  [-] $pkg (not available in repos — install manually if needed)"
  fi
done

# --- Python tools via pipx ---------------------------------------------------
if command -v pipx >/dev/null 2>&1; then
  pipx ensurepath >/dev/null 2>&1 || true
  export PATH="$HOME/.local/bin:$PATH"

  pipx_try() {
    local label="$1"; shift
    if pipx install "$@" >/dev/null 2>&1; then
      echo "  [+] $label"
    else
      echo "  [-] $label (already installed or failed)"
    fi
  }

  echo "[*] Installing Python tools via pipx..."
  pipx_try impacket impacket
  if ! command -v nxc >/dev/null 2>&1; then
    pipx_try netexec git+https://github.com/Pennyw0rth/NetExec
  fi
  pipx_try certipy-ad certipy-ad
  pipx_try bloodyAD bloodyAD
  pipx_try pwncat-cs pwncat-cs
  pipx_try bloodhound bloodhound
  pipx_try ldapdomaindump ldapdomaindump
  pipx_try uploadserver uploadserver
  pipx_try git-dumper git-dumper
fi

# --- Tools directory ---------------------------------------------------------
TOOLS="$HOME/tools"
mkdir -p "$TOOLS"/{linux,windows,web,ad}

echo "[*] Downloading PEASS-ng enumeration binaries..."
curl -fsSL https://github.com/peass-ng/PEASS-ng/releases/latest/download/linpeas.sh \
  -o "$TOOLS/linux/linpeas.sh" && chmod +x "$TOOLS/linux/linpeas.sh" \
  || echo "  [-] linpeas.sh download failed (download manually)"

for f in winPEASx64.exe winPEASany.exe winPEASx86.exe winPEAS.bat; do
  curl -fsSL "https://github.com/peass-ng/PEASS-ng/releases/latest/download/$f" \
    -o "$TOOLS/windows/$f" || echo "  [-] $f download failed"
done

echo "[*] Cloning helper repositories..."
if [ ! -d "$TOOLS/linux/linux-exploit-suggester" ]; then
  git clone --depth 1 https://github.com/The-Z-Labs/linux-exploit-suggester \
    "$TOOLS/linux/linux-exploit-suggester" >/dev/null 2>&1 || echo "  [-] linux-exploit-suggester clone failed"
fi
if [ ! -d "$TOOLS/windows/wesng" ]; then
  git clone --depth 1 https://github.com/bitsadmin/wesng \
    "$TOOLS/windows/wesng" >/dev/null 2>&1 || echo "  [-] wesng clone failed"
fi
if [ ! -d "$TOOLS/web/phpggc" ]; then
  git clone --depth 1 https://github.com/ambionics/phpggc \
    "$TOOLS/web/phpggc" >/dev/null 2>&1 || echo "  [-] phpggc clone failed"
fi

echo
echo "[*] Setup complete. Run: source ~/.bashrc  (or open a new terminal)."
echo "[*] Manual downloads still recommended:"
echo "    - ligolo-ng proxy/agent : https://github.com/nicocha30/ligolo-ng/releases/latest"
echo "    - pspy64                : https://github.com/DominicBreard/pspy/releases/latest"
echo "    - Windows tools (SharpHound, Rubeus, Seatbelt, PrintSpoofer, GodPotato, JuicyPotato, mimikatz):"
echo "      see docs/00-setup.md and docs/06-windows-privesc.md for links."
