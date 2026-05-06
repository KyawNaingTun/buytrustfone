#!/usr/bin/env bash
#
# Copies the per-flavor GoogleService-Info.plist into Runner/ at build time
# so the right Firebase project ships with each flavor.
#
# Reads $FLAVOR_NAME from the active xcconfig (Prod.xcconfig / Uat.xcconfig)
# and copies ios/firebase/<flavor>/GoogleService-Info.plist over the file at
# Runner/GoogleService-Info.plist.
#
# Wired in Xcode as a Run Script Build Phase on the Runner target. The phase
# must run BEFORE the "Compile Sources" phase so Firebase has the file when
# resources are bundled. See FLAVORS.md for the manual setup step.

set -euo pipefail

if [[ -z "${FLAVOR_NAME:-}" ]]; then
  echo "error: FLAVOR_NAME is empty. Make sure the active build configuration "\
       "uses Prod.xcconfig or Uat.xcconfig (which set FLAVOR_NAME)." >&2
  exit 1
fi

PROJECT_DIR="${PROJECT_DIR:-$(pwd)}"
SOURCE="${PROJECT_DIR}/firebase/${FLAVOR_NAME}/GoogleService-Info.plist"
DEST="${PROJECT_DIR}/Runner/GoogleService-Info.plist"

if [[ ! -f "${SOURCE}" ]]; then
  echo "error: ${SOURCE} not found. Drop the per-flavor plist there — see "\
       "FLAVORS.md → 'Per-flavor Firebase setup'." >&2
  exit 1
fi

echo "info: copying ${SOURCE#${PROJECT_DIR}/} → Runner/GoogleService-Info.plist"
cp -f "${SOURCE}" "${DEST}"
