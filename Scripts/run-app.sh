#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

"$ROOT/Scripts/build-app.sh"
/usr/bin/open -n "$ROOT/.build/wedie.app"
