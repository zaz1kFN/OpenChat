# OpenChat server deployment notes

The compatible backend is the public OwpenGram MTProto server, which currently documents API layers 225–233 and the `/owpengram/server-info` discovery endpoint. This repository does not yet contain a production server deployment.

## Server build

The GitHub Actions workflow `.github/workflows/server-build.yml` checks out the upstream server and compiles its `owpengram-ctl` launcher binary for Linux amd64. The artifact is a build result, not a running server.

## Production deployment checklist

Before making a server public:

1. Provision a Linux VPS with persistent disk and a stable public IP or domain.
2. Install Go 1.25+ and run the upstream `owpengram-server.sh` launcher, or use the compiled `owpengram-ctl` binary.
3. Complete the first-run browser wizard. Set the public address to the real client-reachable host and port.
4. Configure persistent PostgreSQL and media storage. Back up both database and media files.
5. Disable the fixed development login code. Configure real OTP delivery (SMS webhook) or email delivery (SMTP/webhook); never expose a server that accepts a shared fixed code.
6. Generate unique admin credentials and session secrets. Keep the admin UI behind localhost, VPN, or an authenticated HTTPS reverse proxy; do not expose an unauthenticated admin port to the public internet.
7. Open only required client-facing ports (MTProto/WebSocket, normally TCP 2398) and HTTPS through a reverse proxy if used.
8. Test registration, sign-in, two-user messaging, media upload/download, restart recovery, backups, and admin access before inviting users.

The upstream setup wizard currently provides a development login-code mode for local testing. Its documented default code must be changed before production use.

## Client connection

**No client patch is required to add a custom server.** The OpenChat APK already includes the upstream OwpenGram server-selection screen. On the login/server-selection screen choose **Add server**, enter `host:port`, and the client discovers the server RSA key, data-center ID and display identity through `/owpengram/server-info` on the same port. Full step-by-step instructions are in [OPENCHAT-SERVER-SETUP.md](OPENCHAT-SERVER-SETUP.md).

## Current blocker

No VPS, domain, DNS, storage account, OTP provider, or production secrets are connected to this ChatGPT session. Therefore no public OpenChat server address can be truthfully published yet. Do not treat the public upstream OwpenGram server as an OpenChat-owned deployment.
