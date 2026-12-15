# 01 — Enumeration

> Enumeration is the whole game. Your job is to reduce the unknown attack surface to a short list of concrete, testable hypotheses.

---

## 1. First-Pass Recon (Every Box)

Assume `TARGET`, `MACHINE`, `LHOST`, `DOMAIN` are exported and you are in `~/htb/$MACHINE`.

```bash
# Quick sanity check
ping -c 2 $TARGET

# Full TCP port scan — fast, no DNS, no ping
sudo nmap -p- --min-rate 5000 -T4 -Pn -n -oN nmap/allports.nmap $TARGET

# Extract open ports
grep -oP '^\d+(?=/tcp)' nmap/allports.nmap | sort -n | tee nmap/ports.txt | paste -sd,

# Deep service scan on the discovered ports
sudo nmap -sC -sV -O -Pn -p "$(paste -sd, nmap/ports.txt)" \
  -oN nmap/services.nmap -oX nmap/services.xml $TARGET

cat nmap/services.nmap
```

If the target rate-limits or drops packets, slow down: `-T3 --max-retries 2` and scan in chunks.

### Alternative: RustScan (fast port discovery + Nmap)

```bash
rustscan -a $TARGET --ulimit 5000 --range 1-65535 -- \
  -Pn -sV -sC -oN nmap/rustscan.nmap
```

### UDP Scan (run in the background while you work on TCP)

```bash
# Nmap's top 100 UDP ports
sudo nmap -Pn -sU --top-ports 100 --open -T4 --max-retries 1 \
  --host-timeout 10m -oN nmap/udp-top100.nmap $TARGET

# High-value UDP ports directly
sudo nmap -Pn -sU -sV -p 53,67,68,69,88,111,123,137,138,161,162,500,514,623,1900,4500,5353 \
  -oN nmap/udp-common.nmap $TARGET
```

UDP findings to care about: **SNMP (161)**, **DNS (53)**, **TFTP (69)**, **NFS/RPC (111)**, **NetBIOS (137)**, **NTP (123)**, **IPsec (500/4500)**, **Kerberos (88)**.

### NSE Scripts — Targeted, Not Blind

```bash
# Safe vulnerability scripts on discovered ports
sudo nmap -Pn -p "$(paste -sd, nmap/ports.txt)" --script "vuln and safe" \
  -oN nmap/vuln.nmap $TARGET

# SMB
sudo nmap -Pn -p 139,445 --script smb-os-discovery,smb-security-mode,smb2-security-mode,smb-enum-shares,smb-enum-users,smb-vuln-ms17-010 $TARGET

# FTP
sudo nmap -Pn -p 21 --script ftp-anon,ftp-syst,ftp-vsftpd-backdoor $TARGET

# HTTP / HTTPS
sudo nmap -Pn -p 80,443,8000,8080,8443 --script http-title,http-headers,http-methods,http-enum,http-git,http-robots.txt,ssl-cert $TARGET

# LDAP / Kerberos
sudo nmap -Pn -p 88,389,636 --script ldap-rootdse,ldap-search,krb5-enum-users $TARGET

# SNMP
sudo nmap -Pn -sU -p 161 --script snmp-info,snmp-brute $TARGET

# MSSQL / MySQL / RDP / NFS
sudo nmap -Pn -p 1433 --script ms-sql-info,ms-sql-empty-password $TARGET
sudo nmap -Pn -p 3306 --script mysql-info,mysql-empty-password $TARGET
sudo nmap -Pn -p 3389 --script rdp-ntlm-info $TARGET
sudo nmap -Pn -p 111 --script nfs-ls,nfs-showmount,nfs-statfs $TARGET
```

Searchsploit directly against the Nmap XML:

```bash
searchsploit --nmap nmap/services.xml
```

---

## 2. Build the Target Map

Create a table in your notes from `nmap/services.nmap`:

| Port | Proto | Service | Version | Quick notes / hypothesis |
|---|---|---|---|---|
| 22 | tcp | SSH | OpenSSH 8.2p1 Ubuntu | Key-only? usernames? |
| 80 | tcp | HTTP | Apache 2.4.41 | Redirect to `example.htb`, vhost fuzzing |
| 445 | tcp | SMB | Samba 4.10 | Guest share? signing? |
| 161 | udp | SNMP | net-snmp | public community? |

Then open the two main playbooks depending on what you see:

- Web ports (80/443/8000/8080/8443/custom with `http` in version) → [02-web.md](02-web.md)
- Everything else → [03-services.md](03-services.md)
- AD ports (88, 389, 445, 636, 3268, 3269) → [07-active-directory.md](07-active-directory.md) as well

---

## 3. Port → Service Quick Map

| Port(s) | Service | First things to try | Details |
|---|---|---|---|
| 21 | FTP | `ftp -nv $TARGET`, anonymous login, writable dirs | [03 §1](03-services.md) |
| 22 | SSH | Banner, found keys, creds from other services | [03 §2](03-services.md) |
| 23 | Telnet | Banner, default creds | [03 §3](03-services.md) |
| 25/465/587 | SMTP | User enumeration (VRFY/RCPT), open relay | [03 §4](03-services.md) |
| 53 | DNS | Zone transfer `AXFR`, subdomain brute force | [03 §5](03-services.md) |
| 88 | Kerberos | User enumeration, AS-REPRoast, Kerberoast | [07](07-active-directory.md) |
| 110/143/993/995 | POP3/IMAP | Default creds, read mail for tokens | [03 §4](03-services.md) |
| 111 / 2049 | RPC / NFS | `rpcinfo -p`, `showmount -e`, `no_root_squash` | [03 §7](03-services.md) |
| 135 / 139 / 445 | RPC / SMB | Null/guest session, shares, RID brute, Relay | [03 §8](03-services.md) |
| 161/udp | SNMP | `public` community, process args with creds | [03 §18](03-services.md) |
| 389/636/3268 | LDAP | Anonymous bind, base DN, user dump | [03 §9](03-services.md) |
| 1433 | MSSQL | `sa` empty/default, `xp_cmdshell`, NetNTLM capture | [03 §13](03-services.md) |
| 2375/2376 | Docker API | Unauthenticated API → host mount RCE | [03 §21](03-services.md) |
| 3306 | MySQL | `root` empty password, `INTO OUTFILE` webshell | [03 §14](03-services.md) |
| 3389 | RDP | Valid creds, NLA info, Pass-the-Hash | [03 §12](03-services.md) |
| 5432 | PostgreSQL | `postgres` weak/empty password, `COPY TO PROGRAM` | [03 §15](03-services.md) |
| 5985/5986 | WinRM | Valid creds / hash → `evil-winrm` | [03 §11](03-services.md) |
| 6379 | Redis | No auth, `CONFIG SET` webshell / SSH key | [03 §16](03-services.md) |
| 8000–9090 | HTTP alt | Web playbook, panels (Tomcat, Jenkins) | [02](02-web.md) |
| 9200 | Elasticsearch | Unauth indices, leak creds/logs | [03 §22](03-services.md) |
| 11211 | Memcached | `stats items`, cachedump, sessions | [03 §17](03-services.md) |
| 27017 | MongoDB | No auth, dump databases | [03 §25](03-services.md) |

Every other port: `nmap -Pn -sV --version-all -p PORT`, then banner-grab with `nc`, `curl`, `openssl s_client`, or `searchsploit "service version"`.

---

## 4. Reading the Output Like an Attacker

For every service ask four questions:

1. **What is it?** Exact product + version + OS hint.
   - Verify Nmap's guess with the real banner:
     ```bash
     nc -nv $TARGET 22
     curl -sI http://$TARGET
     openssl s_client -connect $TARGET:443 -servername $TARGET </dev/null 2>/dev/null | openssl x509 -noout -subject -issuer -dates -ext subjectAltName
     ```
2. **What does it expose?** Shares, files, users, vhosts, databases, hidden panels, APIs, source code.
3. **What does it trust?** Anonymous/guest access, default creds, client-supplied usernames, XML input, URL fetches, template input.
4. **What is old or misconfigured?** Version CVEs, weak settings, missing auth, verbose errors, exposed configs.

### Hostname Discovery (Do This Early)

Hostnames appear in TLS certificates, redirects, SMB domains, LDAP base DNs, email headers, and error pages. Collect them and add them to `/etc/hosts`:

```bash
echo "$TARGET $MACHINE.htb www.$MACHINE.htb app.$MACHINE.htb dev.$MACHINE.htb" | sudo tee -a /etc/hosts
```

Then re-run web fuzzing using the hostname — virtual hosts usually serve different content than the raw IP.

### Nmap Version Detection Is a Hint, Not Proof

- Use `curl -sI`, `/server-status`, error pages, and app footers for web servers.
- Use `nc` for raw banners on SSH/FTP/SMTP/MySQL.
- Use `nxc smb $TARGET` or `smbclient` for SMB dialects and signing.
- Use `searchsploit <product> <version>` and, if needed, the vendor's changelog.

### Default / Low-Hanging Credentials

Before brute forcing anything, try a small curated set manually:

```
admin:admin        admin:password     admin:admin123
guest:guest        guest:(blank)      user:user
root:root          root:(blank)       test:test
tomcat:tomcat      tomcat:s3cret      manager:manager
postgres:postgres  sa:(blank)         elastic:changeme
```

And product-specific defaults you notice from the version/banner (e.g., Tomcat Manager, Jenkins, Grafana `admin:admin`, phpMyAdmin, Webmin, routers).

---

## 5. Re-Enumeration Triggers

Whenever one of these happens, go back and enumerate again:

- Found a new **hostname/domain**: vhost fuzz, `/etc/hosts`, browse by name, re-scan TLS names.
- Found **credentials**: try on SSH, SMB, WinRM, RDP, FTP, web logins, databases; re-check SMB shares as that user; collect BloodHound data.
- Found an **SSH key**: `chmod 600`, try all discovered usernames.
- Found a **hash**: crack it or Pass-the-Hash directly.
- Found **source code**: grep for secrets, API keys, DB creds, hidden routes, TODO comments.
- Found a **new share/directory**: download everything, inspect configs, backups, notes.
- Gained **local access**: run full local enumeration (see [05](05-linux-privesc.md) / [06](06-windows-privesc.md)); the box always has more credentials lying around.

---

## 6. "I'm Stuck" Protocol

Work through this list in order instead of staring at the same page:

1. **Re-read `nmap/services.nmap`.** Did you skip a port, a UDP result, or an odd service name?
2. **Check the obvious things again.** Anonymous login, guest share, `.git`, `robots.txt`, backup files, default creds.
3. **Fuzz harder / differently.**
   - Try 2–3 wordlists: `quickhits.txt`, `raft-medium-directories.txt`, `directory-list-2.3-medium.txt`.
   - Add extensions: `-x php,html,txt,bak,old,zip,tar.gz,js,json,config,env`.
   - Fuzz with the real `Host:` header and with cookies/headers you discovered.
   - Fuzz **parameters** inside a working endpoint, not only paths.
4. **Read the client side.** HTML comments, JS bundles, source maps, API endpoints, hardcoded keys, hidden form fields, cookies.
5. **Search exact strings from the app.** Page titles, error messages, custom headers, product names + version → `searchsploit` and the web.
6. **Re-check content you downloaded.** Config files, PDFs, images (`exiftool`, `strings`), zip archives, git history, database dumps.
7. **Use discovered usernames.** Try username-as-password, build a custom wordlist with `cewl`, try AS-REPRoast / spraying on AD (check lockout policy first).
8. **Reconsider the service's purpose.** Why is Redis open on a web box? Why is that share readable? Who is the app talking to internally?
9. **Look for a chain.** The entry point may be the second step: e.g., LFI → read config → DB creds → write webshell; guest SMB → script with creds → WinRM.
10. **Reset only if the box is actually broken.** If a kernel exploit panicked the target or a service is down after your actions, reset from the HTB panel; otherwise resets waste time.
11. **Step away.** Explain the box out loud to someone (or to yourself), then come back to your notes with fresh eyes.

---

## 7. Useful Nmap Scripts Reference

```bash
# SMB
smb-os-discovery, smb-enum-shares, smb-enum-users, smb-enum-domains,
smb-security-mode, smb2-security-mode, smb-vuln-ms17-010, smb-vuln-cve2009-3103
# Web
http-title, http-headers, http-methods, http-enum, http-git, http-robots.txt,
http-vhosts, http-shellshock, http-wordpress-users, ssl-cert, ssl-enum-ciphers
# Remote access
rdp-ntlm-info, rdp-enum-encryption, vnc-info, ssh-hostkey, ssh-auth-methods
# Databases
ms-sql-info, ms-sql-empty-password, mysql-info, mysql-empty-password
# Infra
dns-zone-transfer, dns-recursion, nfs-ls, nfs-showmount, nfs-statfs, snmp-info,
snmp-processes, snmp-win32-users, krb5-enum-users, ldap-rootdse, ldap-search
```

Run a script with: `sudo nmap -Pn -p <PORT> --script <script-name> $TARGET`.

---

Next: [02-web.md](02-web.md) · [03-services.md](03-services.md)
