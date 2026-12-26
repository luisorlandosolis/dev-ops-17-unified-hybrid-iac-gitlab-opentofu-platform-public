
## Verified Node B Baseline (2026-12-24)
- **Endpoint:** `https://<PRIVATE_IP>:8006/` (`<PROXMOX_NODE_B>`, Proxmox VE 9.3.1)
- **Status:** Online (12 CPU cores, ~16 GB RAM / `16372248576` bytes, ~100.86 GB disk / `100861726720` bytes)
- **SSL Fingerprint:** `<REDACTED_SSL_FINGERPRINT>`
- **API Connectivity:** `curl -k -I https://<PRIVATE_IP>:8006/` returned `HTTP/1.1 501 method 'HEAD' not available` (`Server: pve-api-daemon/3.0`) — normal for HEAD on Proxmox.
- **API Token Auth:** `root@pam!gitlab-tofu` (Expire: `never`, Privilege Separation: `No`) verified via `GET /api2/json/nodes` returning `HTTP/1.1 200 OK` (`"status":"online"`).
- **Existing Untouched Tokens:** `aegis@pve!failover`, `orlando@pve!monitoring`.
