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

1. The repository now has a CI pipeline that checks out the public Android source at build time (the upstream source is not copied into OpenChat because it is very large). A separately maintained fork/import is still a later decision.
2. Verify the uploaded APK against the source revision before changing it.
3. Rebrand the Android application as OpenChat (application label, launcher icons, splash/branding, in-app server name) while preserving required upstream notices.
4. Configure the client to use the OpenChat server by default; keep server selection available for development.
5. Deploy the compatible MTProto server on a controlled host, configure persistent database/media storage, replace development login codes, and secure the admin account.
6. Build and test a signed APK: install, sign-up/login, private messages, groups, media upload/download, notifications, and reconnect after restart.
7. Publish source and corresponding build artifacts in compliance with GPL.

## Current limitations

- The OpenChat web repository currently contains a web prototype; it is not an Android application.
- The OpenChat repository now contains an Android rebranding script and GitHub Actions debug-build workflow. The workflow has successfully checked out the source, installed the Android toolchain, applied branding and prepared a debug signing key in an initial run; the Gradle compile/artifact upload is still pending verification. No signed APK artifact has been confirmed yet.
- A separate GitHub Actions workflow successfully compiled the compatible server control binary for Linux amd64. The artifact is available from the server-build workflow run and expires after 14 days. This is a binary build only, not a deployed server.
- No production server host/domain, persistent storage, or real login-code delivery provider has been configured.
- The APK's embedded revision has not been confirmed to be the exact source revision of the public candidate.

Never publish private signing keys, API hashes, passwords, or server secrets in the repository.

## Environment audit (2026-12-19)

- Confirmed the linked GitHub account has write/admin access to `zaz1kFN/OpenChat`, but only read access to both upstream OwpenGram repositories.
- The Android source repository reports a GitHub size of about 1,008,614 KB. It is not a small source bundle that can safely be copied through the available file-editing interface.
- The uploaded APK's embedded revision `4c310113f80f4ee96678638f33f5760f7d2a81d5` was checked against upstream commit search; no matching commit was returned. Exact source provenance therefore remains unverified.
- The interactive environment has Java 21 and Git, but no Android SDK, SDK manager, Gradle executable, or Android build-tools/NDK installation. The Android toolchain is therefore provisioned in GitHub Actions instead of locally.
- The upstream build requires JDK 17+, Android SDK API 36, build-tools 36.0.0, NDK 27.2.12479018, plus Telegram API ID/hash from `my.telegram.org/apps`. Those API credentials and a production signing keystore are not present in the project.
- No VPS/host, domain, DNS, persistent storage, or SMS/phone-code delivery provider has been connected. A production OpenChat server cannot be provisioned or made publicly reachable without those infrastructure resources.

These are verified blockers, not completed tasks. Do not mark the Android app or server as deployed until an actual build and end-to-end test have succeeded.
