![HTB Machine — The Complete Practical Playbook](assets/social-preview.png)

# HTB Machine — The Complete Practical Playbook

A complete, command-ready methodology for solving **Hack The Box** machines: Linux, Windows, and Active Directory — from the first Nmap scan to `root` / `Administrator` and the final write-up.

> Use only against HTB lab targets or systems you are explicitly authorized to test.

---

## The HTB Mindset

1. **Enumeration is 80% of the box.** When stuck, you almost never need a trick — you need more enumeration.
2. **Every service tells a story.** Version, configuration, content, credentials. Read banners, headers, certificates, error messages, comments, and changelogs.
3. **Document everything.** If it is not written down, it did not happen. Keep a credentials table and a findings log.
4. **Re-enumerate after every win.** Every new credential, hostname, share, or permission opens a new layer.
5. **Understand before you exploit.** Read the exploit code, verify the version, test the vulnerability, then fire.
6. **Try the boring things first.** Default creds, anonymous access, guest shares, exposed `.git`, backup files, reused passwords.
7. **Think like the box author.** HTB machines are usually built around a realistic misconfiguration or a known CVE. Ask: "What is this service here for?"

---

## Workflow

```
 [0] Setup        VPN, workspace, /etc/hosts, LHOST, tools
      │
 [1] Recon        Full TCP + UDP scan, service versions, Nmap scripts
      │
 [2] Enumeration  Web, SMB, LDAP, FTP, NFS, SNMP, Redis, AD, ...
      │
 [3] Foothold     CVE / misconfiguration / leaked creds → shell
      │
 [4] Local Enum   whoami, sudo -l / whoami /priv, linPEAS / winPEAS
      │
 [5] Privesc      Linux misconfigs, Windows tokens/services, AD ACLs & ADCS
      │
 [6] Loot         user.txt → root.txt / Administrator, document proof
      │
 [7] Report       Clean write-up, timeline, root cause, remediation
```

The loop is not linear. You will go back to enumeration after every single step.

---

## Repository Map

| File | What is inside |
|---|---|
| [docs/00-setup.md](docs/00-setup.md) | HTB VPN, workspace, `newbox` helper, Kali toolchain, time sync, troubleshooting |
| [docs/01-enumeration.md](docs/01-enumeration.md) | Nmap / RustScan workflow, UDP, NSE scripts, port → service map, "stuck" protocol |
| [docs/02-web.md](docs/02-web.md) | VHosts, fuzzing, LFI, SQLi, command injection, uploads, SSTI, SSRF, XXE, deserialization, JWT, APIs |
| [docs/03-services.md](docs/03-services.md) | Ready commands for FTP, SSH, SMB, LDAP, Kerberos, WinRM, RDP, MSSQL, MySQL, Redis, SNMP, NFS, Docker, and more |
| [docs/04-foothold-and-shells.md](docs/04-foothold-and-shells.md) | Exploit research, listeners, reverse shells, TTY upgrade, webshells, msfvenom, first 60 seconds on a shell |
| [docs/05-linux-privesc.md](docs/05-linux-privesc.md) | Sudo/GTFOBins, SUID/SGID, capabilities, cron, PATH, NFS, Docker/LXD, kernel exploits, credential hunting |
| [docs/06-windows-privesc.md](docs/06-windows-privesc.md) | Token privileges, potatoes, services, unquoted paths, AlwaysInstallElevated, credential hunting, AV notes |
| [docs/07-active-directory.md](docs/07-active-directory.md) | BloodHound, Kerberoast/AS-REPRoast, ACL abuse, RBCD, ADCS, delegation, DCSync, Golden/Silver tickets |
| [docs/08-pivoting.md](docs/08-pivoting.md) | ligolo-ng, Chisel, SSH tunnels, sshuttle, socat, Proxychains, Windows portproxy |
| [docs/09-password-cracking.md](docs/09-password-cracking.md) | Hashcat modes, John, Hydra, NetExec spraying, wordlist generation, lockout policy |
| [docs/10-reporting-and-writeups.md](docs/10-reporting-and-writeups.md) | Note-taking and write-up structure |
| [cheatsheets/reverse-shells.md](cheatsheets/reverse-shells.md) | One-page reverse shell payloads |
| [cheatsheets/file-transfer.md](cheatsheets/file-transfer.md) | One-page upload / download / exfil commands |
| [checklists/linux-box.md](checklists/linux-box.md) | Tick-box checklist for Linux boxes |
| [checklists/windows-box.md](checklists/windows-box.md) | Tick-box checklist for Windows boxes |
| [checklists/ad-box.md](checklists/ad-box.md) | Tick-box checklist for Active Directory boxes |
| [templates/machine-notes.md](templates/machine-notes.md) | Ready notes template for every new machine |
| [templates/writeup.md](templates/writeup.md) | Clean write-up template |
| [scripts/setup-kali.sh](scripts/setup-kali.sh) | Idempotent Kali/Parrot toolchain installer |
| [scripts/htb-recon.sh](scripts/htb-recon.sh) | First-pass recon automation helper |
| [assets/social-preview.png](assets/social-preview.png) | Repository banner / social preview image (1280×640) |

---

## 5-Minute Quick Start

```bash
# 1) Connect to HTB VPN (once per session)
sudo openvpn --config ~/htb/lab.ovpn

# 2) In a second terminal: set up the box workspace
export TARGET=10.10.10.10
export MACHINE=example
export DOMAIN=example.htb
export DC=$TARGET
export LHOST=$(ip -4 addr show tun0 | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
export LPORT=4444
mkdir -p ~/htb/$MACHINE/{nmap,web,loot,exploits,notes}
cd ~/htb/$MACHINE
echo "$TARGET $MACHINE $MACHINE.htb $DOMAIN" | sudo tee -a /etc/hosts

# 3) Full TCP scan
sudo nmap -p- --min-rate 5000 -T4 -Pn -n -oN nmap/allports.nmap $TARGET

# 4) Deep scan on the open ports
PORTS=$(grep -oP '^\d+(?=/tcp)' nmap/allports.nmap | sort -n | paste -sd,)
sudo nmap -sC -sV -O -Pn -p "$PORTS" -oN nmap/services.nmap $TARGET
cat nmap/services.nmap
```

Then open [docs/01-enumeration.md](docs/01-enumeration.md) and work the port → service table.

---

## Golden Rules

| # | Rule |
|---|---|
| 1 | Save raw output of every scan and fuzz run to `~/htb/$MACHINE/`. |
| 2 | Use `$LHOST` (tun0 IP), never `eth0`, in every reverse shell and listener. |
| 3 | Add every discovered hostname to `/etc/hosts` before fuzzing vhosts. |
| 4 | Never trust Nmap's version guess alone — confirm with the real banner. |
| 5 | Check UDP (SNMP, DNS, TFTP, NTP) when TCP looks empty. |
| 6 | Try anonymous/guest access on **every** service before brute force. |
| 7 | Check credentials for reuse across SSH, SMB, WinRM, RDP, web logins, databases. |
| 8 | Read public exploit code before running it. Understand the target path. |
| 9 | Prefer configuration privesc over kernel exploits; kernel exploits can crash the box. |
| 10 | Keep an interactive listener open before triggering any exploit: `rlwrap -cAr nc -lvnp $LPORT`. |
| 11 | Upgrade dumb shells to full TTY before running complex tools. |
| 12 | On Windows, run `whoami /priv` before anything else. |
| 13 | In AD, collect BloodHound data as soon as you have any valid domain credentials. |
| 14 | Use tmux: one window for shell, one for listener, one for HTTP server, one for notes. |
| 15 | When stuck for 30 minutes: re-read notes, re-scan UDP, re-fuzz with a new wordlist, re-enumerate with any new credential, then take a break. |

---

## Useful Environment Snippet

```bash
# Put in ~/.bashrc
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

serve()   { python3 -m http.server "${1:-8000}" --bind 0.0.0.0; }
listen()  { rlwrap -cAr nc -lvnp "${1:-4444}"; }
smbserve(){ impacket-smbserver share "$(pwd)" -smb2support "${@}"; }
```

Full setup notes: [docs/00-setup.md](docs/00-setup.md).

---

## License

MIT — see [LICENSE](LICENSE). Built for personal HTB practice and authorized lab use.
