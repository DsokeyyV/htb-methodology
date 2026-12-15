# 00 — Setup & Workstation

Goal: a repeatable environment so that every box starts the same way and no time is wasted.

---

## 1. Connect to HTB VPN

Download your `.ovpn` file from the HTB **Access** page (Machines / Starting Point / Pro Labs / Academy each have their own VPN pack).

```bash
mkdir -p ~/htb
mv ~/Downloads/lab_*.ovpn ~/htb/lab.ovpn

# Foreground (recommended in a tmux window)
sudo openvpn --config ~/htb/lab.ovpn

# Or background with a log
sudo openvpn --config ~/htb/lab.ovpn --daemon --log ~/htb/openvpn.log
```

Verify connectivity:

```bash
ip -4 addr show tun0
ping -c 2 <TARGET_IP>
```

Get your attacking IP (use this everywhere as `$LHOST`):

```bash
export LHOST=$(ip -4 addr show tun0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
echo $LHOST
```

**VPN troubleshooting**

| Symptom | Fix |
|---|---|
| All ports filtered / target unreachable | Check `tun0` exists; reconnect VPN; reset the machine from the HTB panel |
| `LHOST` empty | VPN is not connected; choose the correct `.ovpn` (Machines vs Starting Point vs Academy) |
| Changed networks / sleep | Reconnect OpenVPN; repeat `export LHOST=...` — the IP may change |
| Kerberos clock skew errors | Sync time with the DC — see section 6 |
| AD machine names do not resolve | Add DC IP + hostnames to `/etc/hosts`, or use `$DC` IP directly |

---

## 2. Box Workspace

Run this every time you start a new box (or add `newbox` to `~/.bashrc`):

```bash
export MACHINE=example
export TARGET=10.10.10.10
export DOMAIN=example.htb          # AD boxes only
export DC=$TARGET                  # IP of the Domain Controller
export LHOST=$(ip -4 addr show tun0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
export LPORT=4444

mkdir -p ~/htb/$MACHINE/{nmap,web,loot,exploits,notes}
cd ~/htb/$MACHINE

# Add hostnames
echo "$TARGET $MACHINE $MACHINE.htb $DOMAIN" | sudo tee -a /etc/hosts
```

Recommended `~/.bashrc` helpers:

```bash
lhost() { ip -4 addr show tun0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}'; }

newbox() {
  local name="$1" ip="$2" domain="${3:-$1.htb}"
  export MACHINE="$name" TARGET="$ip" DOMAIN="$domain"
  export LHOST="$(lhost)" LPORT=4444
  mkdir -p ~/htb/"$name"/{nmap,web,loot,exploits,notes}
  cd ~/htb/"$name" || return 1
  echo "$ip $name $domain" | sudo tee -a /etc/hosts >/dev/null
  echo "Box=$name TARGET=$ip DOMAIN=$domain LHOST=$LHOST"
}

serve()    { python3 -m http.server "${1:-8000}" --bind 0.0.0.0; }
listen()   { rlwrap -cAr nc -lvnp "${1:-4444}"; }
smbserve() { impacket-smbserver share "$(pwd)" -smb2support "${@}"; }
```

Usage: `newbox example 10.10.10.10 example.htb`.

Keep multiple terminals (or tmux windows):

```bash
tmux new -s $MACHINE
# Ctrl-b c  new window      Ctrl-b n/p  next/previous
# Ctrl-b ,  rename window  Ctrl-b d    detach
# tmux attach -t $MACHINE
```

Suggested tmux windows: `scan`, `shell`, `listen`, `web`, `notes`.

---

## 3. Toolchain (Kali / Parrot)

Use the installer script or install manually:

```bash
chmod +x scripts/setup-kali.sh
./scripts/setup-kali.sh
```

Manual core packages:

```bash
sudo apt update
sudo apt install -y \
  nmap rustscan masscan netcat-traditional ncat socat rlwrap tcpdump tshark \
  ffuf feroxbuster gobuster dirb nikto whatweb wafw00f wpscan nuclei sqlmap \
  smbclient smbmap enum4linux-ng ldap-utils ldapdomaindump rpcbind nfs-common \
  snmp onesixtyone nbtscan dnsutils dnsrecon dnsenum fierce \
  seclists wordlists crunch cewl john hashcat hydra medusa \
  python3-pip pipx golang-go build-essential \
  krb5-user freerdp2-x11 openssl net-tools iproute2 tmux jq ripgrep tree \
  proxychains4 sshuttle sshpass cifs-utils ntpdate \
  impacket-scripts netexec evil-winrm bloodhound.py certipy-ad
```

Python tools via pipx (keep them isolated and on PATH):

```bash
pipx ensurepath && exec "$SHELL"
pipx install impacket
pipx install netexec
pipx install certipy-ad
pipx install bloodyAD
pipx install pwncat-cs
pipx install bloodhound
pipx install ldapdomaindump
pipx install uploadserver
pipx install git-dumper
```

Additional tools to fetch manually or via `scripts/setup-kali.sh`:

| Tool | Purpose | Source |
|---|---|---|
| `linpeas.sh` / `winPEAS*.exe` | Automated local privesc enumeration | https://github.com/peass-ng/PEASS-ng/releases/latest |
| `pspy64` | Watch processes/cron on Linux without root | https://github.com/DominicBreard/pspy/releases |
| `linux-exploit-suggester` | Kernel exploit suggestions | https://github.com/The-Z-Labs/linux-exploit-suggester |
| `chisel` | TCP/SOCKS pivot (also `apt install chisel`) | https://github.com/jpillora/chisel |
| `ligolo-ng` (proxy + agent) | TUN-based pivoting (best for HTB) | https://github.com/nicocha30/ligolo-ng/releases/latest |
| `ysoserial` / `ysoserial.net` | Java / .NET deserialization | https://github.com/frohoff/ysoserial · https://github.com/pwntester/ysoserial.net |
| `phpggc` | PHP deserialization gadget chains | https://github.com/ambionics/phpggc |
| `PowerSploit` (PowerView, PowerUp) | Windows/AD PowerShell enumeration | https://github.com/PowerShellMafia/PowerSploit |
| `SharpHound.exe`, `Rubeus.exe`, `Seatbelt.exe`, `SharpUp.exe` | AD collection & Windows enum | https://github.com/BloodHoundAD/SharpHound · https://github.com/r3motecontrol/Ghostpack-CompiledBinaries |
| `PrintSpoofer.exe`, `GodPotato.exe`, `JuicyPotato.exe` | Windows token privesc | Respective GitHub releases |
| `nc.exe` | Windows netcat | `/usr/share/windows-binaries/nc.exe` or `apt install windows-binaries` |
| `mimikatz.exe`, `procdump.exe`, `accesschk.exe`, `PsExec64.exe` | Windows credential access / checks | Sysinternals + Mimikatz releases (AV-flagged; lab use) |

Useful tool locations on Kali:

```
/usr/share/seclists/                 SecLists (wordlists)
/usr/share/wordlists/rockyou.txt     RockYou (gunzip if .gz)
/usr/share/wordlists/dirb/           dirb lists
/usr/share/wordlists/dirbuster/      dirbuster lists
/usr/share/windows-binaries/         nc.exe and friends
/usr/share/webshells/                php/jsp/aspx/asp/perl webshells
/usr/share/hashcat/rules/            hashcat rule files
```

Wordlists you will use constantly:

| Purpose | Path |
|---|---|
| Web directories | `/usr/share/seclists/Discovery/Web-Content/raft-medium-directories.txt` |
| Web dirs (large) | `/usr/share/seclists/Discovery/Web-Content/raft-large-directories.txt` |
| Quick web hits | `/usr/share/seclists/Discovery/Web-Content/quickhits.txt` |
| Web files | `/usr/share/seclists/Discovery/Web-Content/raft-medium-files.txt` |
| VHosts / DNS | `/usr/share/seclists/Discovery/DNS/subdomains-top1million-5000.txt` |
| LFI payloads | `/usr/share/seclists/Fuzzing/LFI/LFI-Jhaddix.txt` |
| Usernames | `/usr/share/seclists/Usernames/top-usernames-shortlist.txt` |
| Passwords | `/usr/share/wordlists/rockyou.txt` |
| SNMP communities | `/usr/share/seclists/Discovery/SNMP/common-snmp-community-strings.txt` |

Check readiness:

```bash
for t in nmap ffuf feroxbuster nuclei nxc impacket-smbserver certipy \
         bloodhound-python evil-winrm proxychains4 xfreerdp rlwrap; do
  command -v "$t" >/dev/null && echo "OK   $t" || echo "MISS $t"
done
```

---

## 4. Time Sync (Active Directory)

Kerberos fails if the clock differs from the DC by more than ~5 minutes.

```bash
sudo apt install -y ntpdate
sudo ntpdate -u $DC
# or 
sudo rdate -n $DC
```

Check before every Kerberos attack: `date -u` and compare with the DC. If NTP is blocked, set the clock manually from the DC's HTTP Date header:

```bash
sudo date -u -s "$(curl -sI http://$DC | awk -F': ' 'tolower($1)=="date"{print $2}' | tr -d '\r')"
```

---

## 5. Notes Discipline

Start every box from [templates/machine-notes.md](../templates/machine-notes.md) and save it as `~/htb/$MACHINE/notes/notes.md`.

- Log every command that produced a useful result with `| tee`:

```bash
command | tee nmap/services.nmap
```

- Keep a credentials table (username, password/hash, source, valid on).
- Keep a timeline: `[HH:MM] found /admin on vhost dev.example.htb`.
- Save flags and proof immediately: `cat user.txt | tee ~/htb/$MACHINE/notes/user.txt`.
- Record dead ends too — it stops you repeating them.

---

## 6. Common Setup Mistakes

| Mistake | Consequence | Fix |
|---|---|---|
| Using `eth0` or `127.0.0.1` in reverse shell payloads | Target connects to a dead IP; no shell | Always use `$LHOST` = tun0 IP |
| Adding a vhost to `/etc/hosts` but not using it in requests | Wrong virtual host content | `curl -H "Host: x"` or add hostname + use `http://hostname/` |
| Not checking `$LHOST` after VPN reconnect | Listener exists but target cannot reach | Re-export `LHOST` |
| Forgetting to start a listener before triggering RCE | Payload fires into nothing | Start `listen` first |
| Not syncing time before Kerberos | `KRB_AP_ERR_SKEW` | `sudo ntpdate -u $DC` |
| Running `ffuf` without saving output | Losing the one hit among 5000 lines | Always `-o web/file.json -of json` or use `tee` |
| Ignoring UDP | Missing SNMP/DNS/TFTP entry point | Run the UDP scan from `01-enumeration.md` |
