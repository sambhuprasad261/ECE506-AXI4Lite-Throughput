#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)
exec bash "$root/Tools/Questa/run_case.sh" "Directed_Comparison" "$@"
