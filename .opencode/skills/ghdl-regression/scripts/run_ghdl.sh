#!/usr/bin/env bash
# usage: run_ghdl.sh <tb_entity> <stop_time> <vhdl files in compile order...>
set -euo pipefail
TB="$1"; STOP="$2"; shift 2
mkdir -p build
ghdl -a --std=93c --workdir=build "$@"
ghdl -e --std=93c --workdir=build "$TB"
ghdl -r --std=93c --workdir=build "$TB" --stop-time="$STOP" --vcd="build/${TB}.vcd" --assert-level=error
echo "GHDL_RESULT: finished with no assertion errors (exit code 0)"
