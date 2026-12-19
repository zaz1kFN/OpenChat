# OpenChat: connect the Android app to your own server

The Android client already includes OwpenGram's multi-server UI. No source patch is needed just to add a custom server.

## 1. Deploy the backend

Use the compatible server project: https://github.com/owpengram/owpengram-server

On a Linux VPS with a stable public IP/domain:

```bash
git clone https://github.com/owpengram/owpengram-server.git
cd owpengram-server
chmod +x owpengram-server.sh
./owpengram-server.sh
```

The launcher builds the server and admin components and starts the first-run admin panel. Complete its browser setup wizard:

- Choose the built-in PostgreSQL for a simple first deployment, or configure your own PostgreSQL.
- Choose local persistent disk for media, or configure S3-compatible storage.
- Set the public client address to the real VPS hostname/IP and TCP port (normally 2398).
- Set the server name, description and icon.
- Create the first named operator account.

Keep the process supervised by systemd or another process manager after validating the initial setup. Persist the database, media directory, and server configuration across restarts. Configure firewall rules so only required public ports are reachable; keep the admin panel private or behind authenticated HTTPS/VPN.

**Do not expose a public server with the development login code enabled.** Configure real OTP delivery (SMS webhook or SMTP/email as appropriate) and disable the fixed development code before inviting users. Never publish admin passwords, session keys, OTP webhook secrets, or database credentials.

## 2. Add it in OpenChat

1. Install and open OpenChat.
2. On the server-selection screen, tap **Add server**.
3. Enter only `your-domain.example:2398` (or `PUBLIC_IP:2398`).
4. The client requests `/owpengram/server-info` from that address and fills in the server name, RSA key and data-center settings automatically.
5. Save the server, select it, then register/sign in.

The app keeps Telegram and custom-server accounts separate. You can add multiple servers and accounts.

## 3. What the server controls

Messages, accounts, usernames and any custom economy/gifts must be implemented and stored by the self-hosted backend. A self-hosted server cannot mint or alter official Telegram Stars or official Telegram gifts on Telegram's network. Those remain controlled by Telegram.

## Current project status

- Android OpenChat debug APK: built successfully by GitHub Actions.
- Client-side custom server selection: already present in the compatible OwpenGram Android source and included in the APK.
- Server deployment: not performed from this repository; it requires a VPS/domain and persistent storage under the owner's control.
