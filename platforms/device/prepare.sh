#!/usr/bin/env bash
# Run from an FPGA checkout after initializing thirdparty/buckyball.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
source_dir="$root/thirdparty/buckyball"
dest=$(realpath -m "${1:?expected a new directory under HOME}")
revision=$(git -C "$root" rev-parse :thirdparty/buckyball)
if [[ ! -e "$source_dir/.git" || $(git -C "$source_dir" rev-parse HEAD) != "$revision" ]]; then
  echo "run git submodule update --init -- thirdparty/buckyball first" >&2
  exit 1
fi
if [[ -e "$dest" || -L "$dest" || "$dest" != "$(realpath "$HOME")/"* ]]; then
  echo "bbdev needs a fresh working directory under HOME" >&2
  exit 1
fi
git -C "$source_dir" apply --check "$here/console.patch"
git clone --no-checkout --no-local --no-recurse-submodules "$source_dir" "$dest"
cd "$dest"
git remote set-url origin "$(git -C "$source_dir" remote get-url origin)"
git -c core.autocrlf=false checkout --detach "$revision"
git apply --check "$here/console.patch"
git apply "$here/console.patch"
cp -R "$here/mcp/bbdev/." bbdev/
mkdir .fpga
cp "$here"/{check.sh,tb_console.sv,synth.tcl,run.py,compare.py} .fpga/

# Only dependencies of the two default devices. The full upstream setup is optional.
git submodule update --init --depth 1 -- \
  arch/thirdparty/{berkeley-hardfloat,common_cells,cvfpu,hci,hwpe-ctrl,hwpe-stream,redmule,tech_cells_generic} \
  thirdparty/{firesim,soc-framework} \
  examples/prefab/harts/{gemmini/thirdparty/gemmini,rocket/thirdparty/rocket-chip}
git -C examples/prefab/harts/rocket/thirdparty/rocket-chip submodule update \
  --init --depth 1 -- dependencies/cde
printf 'FpgaTop source %s in %s\n' "$revision" "$dest"
