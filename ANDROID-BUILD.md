# OpenChat Android build pipeline

This repository contains a reproducible **debug-build pipeline** for the Android client source.

## What it does

1. Checks out the public OwpenGram Android client and its submodules at the current `main` branch.
2. Changes the Android application ID to `com.openchat.messenger` so OpenChat can be installed separately from OwpenGram.
3. Changes visible app-name strings to OpenChat.
4. Builds the universal Android debug APK with Android SDK 36 / NDK 27.2.12479018.
5. Uploads the APK as a GitHub Actions artifact named `OpenChat-Android-debug`.

The source is fetched at build time rather than copied into this repository because the upstream repository is very large. The build preserves the upstream GPL notices and license.

## API credentials

If repository Actions secrets `OPENCHAT_API_ID` and `OPENCHAT_API_HASH` are configured, the workflow uses them. If both are absent, it preserves the API ID/hash already present in the upstream client source; it does not replace them with guessed or test credentials. Register OpenChat's own API credentials through Telegram's developer portal before public distribution.

Never put API hashes, signing keys, passwords, or server secrets in source control.

## Important backend status

This pipeline does **not** create or deploy an OpenChat MTProto server. The app still contains the upstream server-selection implementation. Until a real OpenChat server is deployed and its address/configuration is integrated, do not present this APK as connected to OpenChat-owned infrastructure.

The generated APK is debug-signed with a temporary key. It is not a production release and cannot be used for seamless upgrades to a later build signed with a different key.

## Run

Push a change to the build script/workflow or manually run **OpenChat Android debug build** from the repository's Actions tab. Download the `OpenChat-Android-debug` artifact from the completed workflow run.
