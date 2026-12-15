# Linux Box Checklist

Box: `__________`  Target: `__________`  Difficulty: `__________`  Date: `__________`

## Setup
- [ ] VPN connected, `$LHOST` = tun0 IP, target pings
- [ ] Workspace created (`~/htb/$MACHINE/...`), notes started
- [ ] Hostnames added to `/etc/hosts`

## Recon
- [ ] Full TCP scan (`nmap -p- --min-rate 5000 -T4 -Pn -n`)
- [ ] Deep scan on open ports (`-sC -sV -O`)
- [ ] UDP scan started / checked (top 100 + common UDP ports)
- [ ] NSE vuln scripts run
- [ ] `searchsploit` checked for every product/version
- [ ] Ports table completed in notes

## Service Enumeration
- [ ] FTP: anonymous, files, writable dirs
- [ ] SSH: banner, keys, usernames, version
- [ ] Web: curl headers, vhosts, directories/files, source/JS, `.git`, backups, tech fingerprint
- [ ] Web: LFI/SQLi/command injection/SSTI/SSRF/XXE/upload tested where relevant
- [ ] SMB: shares, null/guest, RPC, users
- [ ] NFS: `showmount -e`, mounted exports, `no_root_squash`
- [ ] SNMP: community strings, process args
- [ ] Databases: default/empty creds, file read/write, RCE
- [ ] Redis/Memcached/Docker/other ports tested
- [ ] Credentials/usernames found saved to notes and reused across all services
- [ ] Downloaded files inspected (configs, source, archives, images)

## Foothold
- [ ] Exploit/CVE verified against exact version
- [ ] Exploit code read and adapted
- [ ] Listener running on `$LHOST:$LPORT`
- [ ] Shell obtained and TTY upgraded
- [ ] `user.txt` read and saved
- [ ] Backup access established if possible

## Linux Privesc
- [ ] `id`, `uname -a`, `os-release`, `env`, `sudo -l`
- [ ] linpeas / pspy / linux-exploit-suggester run
- [ ] Sudo entries checked on GTFOBins + sudo CVE version check
- [ ] SUID/SGID binaries checked (GTFOBins, strings, ltrace)
- [ ] `getcap -r /` checked
- [ ] Cron jobs / timers / writable scripts / wildcard injection
- [ ] Writable files & dirs; `/etc/passwd` writable?
- [ ] Groups: docker, lxd, disk, adm, shadow
- [ ] NFS `no_root_squash` (if applicable)
- [ ] Credentials in history, configs, source, backups, mail, env
- [ ] Running services, sockets, root processes, container environment
- [ ] Kernel version → CVE check (if config paths exhausted)
- [ ] `root.txt` read and saved

## Wrap-Up
- [ ] Timeline and attack chain diagram written
- [ ] Root cause + remediation notes
- [ ] Flags/screenshots saved
- [ ] Write-up written using template
