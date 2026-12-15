# 10 — Reporting, Notes & Write-Ups

A solved box is worth more when you can explain it clearly, reproduce it, and show the exact root cause.

> HTB platform rule: do not publish write-ups, flags, or solutions for **active** machines. Publish only for **retired** machines or after the machine's retirement, and follow HTB's content guidelines. Never share flags of active machines.

---

## 1. Capture While You Work

Do not wait until the end — you will forget the exact command or payload. During the box:

- Keep `~/htb/$MACHINE/notes/notes.md` open (start from [templates/machine-notes.md](../templates/machine-notes.md)).
- Append every useful command and its important output.
- Record timestamps, hostnames, ports, credentials, hashes, and file paths.
- Keep a credentials table: **username | secret | type | source | valid on | notes**.
- Keep a timeline: first scan → finding → foothold → privesc → flags.
- Save flags as text in notes and screenshot the flag files / `whoami` / `id` for proof.
- Record dead ends and why they failed (useful for learning and for the write-up).

Handy logging:

```bash
# Save command output
some_command | tee -a notes/commands.log

# Log the whole terminal session
script -q -a notes/session-$(date +%H%M).log
```

---

## 2. Write-Up Structure

Use [templates/writeup.md](../templates/writeup.md). A strong write-up follows this structure:

1. **Header**
   - Machine name, OS, difficulty, release/retirement date, points, tags (e.g., Linux, Web, LFI, Sudo, Kerberos).
   - Summary in 2–4 sentences: what the box is about and the overall chain.
2. **Reconnaissance**
   - Full port scan result table: port, service, version.
   - Web/content enumeration results (vhosts, directories, files, technologies).
3. **Foothold**
   - The vulnerability: what it is, where it is, why it exists.
   - Exact steps and requests/commands (with request/response snippets).
   - How the initial shell was obtained.
4. **Privilege Escalation**
   - Local enumeration findings (relevant lines only, not full tool output).
   - The misconfiguration/vulnerability, why it works, exact exploit steps.
   - Root/Administrator proof and flags.
5. **Flags**
   - `user.txt` and `root.txt` clearly marked (for retired machines; respect HTB sharing rules).
6. **Attack Chain Diagram**
   - A compact ASCII or bullet chain: e.g., `VHost fuzz → LFI → config creds → SSH → sudo tar → root`.
7. **Root Cause & Remediation**
   - For each vulnerability: root cause and concrete fix (patch, config change, least privilege, input validation, segmentation).
8. **Lessons Learned / Takeaways**
   - What you missed at first, what you would do faster next time, new tools/techniques learned.
9. **References**
   - CVE links, vendor advisories, documentation, tool repos.

---

## 3. Quality Checklist for a Write-Up

- [ ] Commands are copy-pasteable and include placeholders clearly explained (`$TARGET`, `$LHOST`, etc.)
- [ ] Every claim is backed by evidence (output snippet, screenshot, HTTP response)
- [ ] No unexplained magic: explain **why** a payload or flag works
- [ ] No giant dumps of linpeas/winpeas/nmap noise — only relevant excerpts
- [ ] Flags and sensitive machine data handled according to HTB rules
- [ ] Root cause and remediation included
- [ ] Another person could reproduce the box from your write-up alone
- [ ] Timeline and final attack chain diagram are present

---

## 4. Remediation Cheat Sheet (What to Write)

| Vulnerability | Root Cause | Fix |
|---|---|---|
| Web LFI / RFI | Unvalidated user input passed to include/file functions | Allow-list paths, never pass user input to filesystem APIs, `open_basedir`, disable remote includes |
| SQL Injection | Query built from string concatenation | Parameterized queries / prepared statements, least-privilege DB user, input validation |
| Command Injection | Shell invoked with user-controlled strings | Avoid shell invocation; use safe APIs; strict validation |
| File Upload RCE | Only client-side or weak validation | Validate extension/MIME/magic bytes server-side, store outside web root, rename files, disable execution in upload dirs |
| SSTI | User input rendered as template source | Do not concatenate user input into templates; use static templates + context variables |
| SSRF | Server fetches arbitrary user URLs | Allow-list destinations, block internal ranges/metadata IPs, enforce DNS and redirect checks |
| XXE | XML parser resolves external entities | Disable DTD/external entities in parser config |
| Deserialization | Untrusted serialized data accepted | Avoid native deserialization of user data; integrity checks/signing; allow-list types |
| Weak/Default Creds | Default or reused passwords | Strong unique passwords, MFA, disable defaults, password managers |
| Sudo / SUID / Capabilities misconfig | Excessive privileges | Least privilege, GTFOBins review, remove unnecessary SUID/caps |
| Cron / PATH / Wildcard | Root executes user-writable scripts/binaries | Restrict write permissions, absolute paths, safe wildcard usage |
| Unquoted service path / weak service ACL | Service runs from user-writable path | Quote paths, restrict folder/binary ACLs |
| Token privileges (SeImpersonate) | Service account has powerful token | Replace with least-privilege account (gMSA), remove unnecessary privileges, patch |
| AD ACL abuse | Excessive rights (GenericAll, WriteDACL, etc.) | Tiered admin model, least privilege, ACL auditing, remove broad ACEs |
| ADCS ESC misconfigs | Weak template/CA settings | Require manager approval, disable SAN enrollment, restrict enrollment rights, secure CA ACLs |
| Kerberoast / AS-REPRoast | Weak service account passwords / no preauth | Long random passwords (25+ chars) for service accounts, avoid preauth-disabled accounts |
| Unconstrained delegation | DC/admin credentials delegated broadly | Remove legacy delegation, use constrained/RBCD with protection, protect privileged accounts |

---

## 5. Publish Checklist

- [ ] Machine is retired (or HTB rules otherwise allow publication)
- [ ] No active-machine flags or spoilers
- [ ] Personal notes only — no copied write-up text or screenshots
- [ ] Markdown renders cleanly; code blocks have languages
- [ ] Links checked
- [ ] Tags added (OS, services, techniques)
