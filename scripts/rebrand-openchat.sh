#!/usr/bin/env bash
set -euo pipefail

ROOT="${1:-android-source}"
PROPS="$ROOT/gradle.properties"
STRINGS="$ROOT/TMessagesProj/src/main/res"

if [[ ! -f "$PROPS" || ! -d "$STRINGS" ]]; then
  echo "Expected OwpenGram Android source tree at: $ROOT" >&2
  exit 2
fi

# Give OpenChat its own Android application identity; do not reuse the
# upstream package, so it can be installed alongside the original app.
python3 - "$PROPS" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
s = p.read_text(encoding="utf-8")
s, n = re.subn(r"(?m)^APP_PACKAGE=.*$", "APP_PACKAGE=com.openchat.messenger", s)
if n != 1:
    raise SystemExit("Could not uniquely update APP_PACKAGE")
s, n = re.subn(r"(?m)^APP_VERSION_NAME=.*$", "APP_VERSION_NAME=1.0.0", s)
if n != 1:
    raise SystemExit("Could not uniquely update APP_VERSION_NAME")
s, n = re.subn(r"(?m)^APP_VERSION_CODE=.*$", "APP_VERSION_CODE=1", s)
if n != 1:
    raise SystemExit("Could not uniquely update APP_VERSION_CODE")
p.write_text(s, encoding="utf-8")
PY

# Rebrand user-visible English and translated resource strings without
# changing package names, protocol identifiers, or upstream copyright notices.
python3 - "$STRINGS" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
files = list(root.glob("values*/strings.xml"))
if not files:
    raise SystemExit("No Android strings.xml resources found")
changed = 0
for p in files:
    s = p.read_text(encoding="utf-8")
    n = s.count("OwpenGram")
    if n:
        p.write_text(s.replace("OwpenGram", "OpenChat"), encoding="utf-8")
        changed += n
print(f"Rebranded {changed} visible string occurrences in {len(files)} resource files")
PY

BUILD_VARS="$ROOT/TMessagesProj/src/main/java/org/telegram/messenger/BuildVars.java"
if [[ ! -f "$BUILD_VARS" ]]; then
  echo "BuildVars.java not found; source layout changed." >&2
  exit 3
fi

python3 - "$BUILD_VARS" "${OPENCHAT_API_ID:-}" "${OPENCHAT_API_HASH:-}" <<'PY'
from pathlib import Path
import re, sys
p = Path(sys.argv[1])
api_id, api_hash = sys.argv[2], sys.argv[3]
s = p.read_text(encoding="utf-8")

# A fork must not claim Telegram's app-only passkey entitlement or fetch
# upstream-branded app updates. Keep the upstream public API credentials
# already present in BuildVars unless the owner supplies their own pair.
s, a = re.subn(r"public static boolean SUPPORTS_PASSKEYS = true;", "public static boolean SUPPORTS_PASSKEYS = false;", s)
s, b = re.subn(r"public static boolean CHECK_UPDATES = true;", "public static boolean CHECK_UPDATES = false;", s)
if a != 1 or b != 1:
    raise SystemExit(f"Could not safely disable fork-only features (passkeys={a}, updates={b})")

if bool(api_id) != bool(api_hash):
    raise SystemExit("Set both OPENCHAT_API_ID and OPENCHAT_API_HASH, or leave both unset")
if api_id:
    if not api_id.isdigit() or not re.fullmatch(r"[0-9a-fA-F]{32}", api_hash):
        raise SystemExit("Invalid Telegram API credentials")
    s, a = re.subn(r"public static int APP_ID = \\d+;", f"public static int APP_ID = {api_id};", s)
    s, b = re.subn(r'public static String APP_HASH = "[^"]*";', f'public static String APP_HASH = "{api_hash}";', s)
    if a != 1 or b != 1:
        raise SystemExit(f"Could not patch API credentials uniquely (id={a}, hash={b})")
else:
    print("Using the upstream client's existing API credentials; no API secrets supplied.")

p.write_text(s, encoding="utf-8")
PY

echo "OpenChat source branding applied. Package: com.openchat.messenger"
