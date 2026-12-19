# OpenChat Android client plan

## Selected client base

The uploaded `OwpenGram.apk` is a Telegram-derived Android application. The matching public source candidate is:

- https://github.com/owpengram/owpengram-android-client
- Android client license: GNU GPL v2 or later (see upstream `LICENSE`).
- Upstream README identifies MTProto API layer 233 and Telegram for Android 13.2.1.

The APK manifest contains the application namespace `com.owpengram.messenger`, which matches the upstream Android project configuration. The APK also embeds VCS revision `4c310113f80f4ee96678638f33f5760f7d2a81d5`; that exact hash has not yet been verified against the current upstream history. Do not patch the APK binary as a substitute for source.

## Backend compatibility decision

There are two different projects with similar names:

1. `opengram-server/opengram` — the previously considered C#/.NET server.
2. `owpengram/owpengram-server` — the server paired with the OwpenGram Android client.

The OwpenGram server documents MTProto API layers 225–233 and the Android client documents layer 233. It also exposes the server discovery endpoint used by the client (`/owpengram/server-info`). This makes the OwpenGram client/server pair the coherent candidate for this Android app. Compatibility with the separate C# project must not be assumed.

Backend source: https://github.com/owpengram/owpengram-server

## Implementation sequence

1. Fork/import the Android source into an OpenChat-owned repository while preserving upstream copyright and GPL notices.
2. Verify the uploaded APK against the source revision before changing it.
3. Rebrand the Android application as OpenChat (application label, launcher icons, splash/branding, in-app server name) while preserving required upstream notices.
4. Configure the client to use the OpenChat server by default; keep server selection available for development.
5. Deploy the compatible MTProto server on a controlled host, configure persistent database/media storage, replace development login codes, and secure the admin account.
6. Build and test a signed APK: install, sign-up/login, private messages, groups, media upload/download, notifications, and reconnect after restart.
7. Publish source and corresponding build artifacts in compliance with GPL.

## Current limitations

- The OpenChat web repository currently contains a web prototype; it is not an Android application.
- No OpenChat-owned Android source fork or signed APK has been produced yet.
- No production server host/domain, persistent storage, or real login-code delivery provider has been configured.
- The APK's embedded revision has not been confirmed to be the exact source revision of the public candidate.

Never publish private signing keys, API hashes, passwords, or server secrets in the repository.
