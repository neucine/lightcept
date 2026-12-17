#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

if [[ -n "${CYNA:-}" && "${CYNA}" == */* ]]; then
  export PATH="$(dirname "$CYNA"):$PATH"
fi
export PATH="$HOME/.cyna/current/bin:/opt/homebrew/bin:$PATH"
cyna_bin="${CYNA:-cyna}"
expected_version="${CYNA_EXPECT_VERSION:-0.9.4}"
test "$("$cyna_bin" version 2>&1)" = "cyna $expected_version" || { echo "Cyna $expected_version required" >&2; exit 1; }

z3_lib=/opt/homebrew/opt/z3/lib/libz3.4.15.dylib
if [ ! -f "$z3_lib" ]; then
  archive="${TMPDIR:-/tmp}/z3-4.15.4-arm64-osx.zip"
  curl -fsSL \
    https://github.com/Z3Prover/z3/releases/download/z3-4.15.4/z3-4.15.4-arm64-osx-13.7.6.zip \
    -o "$archive"
  echo "8bb3439772cafd75240d61abf255e89122850bab93563d1283b048359ab4e88f  $archive" \
    | shasum -a 256 -c -
  unzip -q "$archive" -d "${TMPDIR:-/tmp}/cyna-z3"
  install -d /opt/homebrew/opt/z3/lib
  install -m 0555 \
    "${TMPDIR:-/tmp}/cyna-z3/z3-4.15.4-arm64-osx-13.7.6/bin/libz3.dylib" \
    "$z3_lib"
fi

neiv_commit=c6d453f0ea44105f6b162b75299664ae6ffb67de
if [ ! -d target/neiv/.git ]; then
  git clone --filter=blob:none --no-checkout https://github.com/neucine/neiv.git target/neiv
fi
git -C target/neiv fetch --depth 1 origin "$neiv_commit"
git -C target/neiv checkout -f FETCH_HEAD

npm ci --prefix target/neiv/packages/neiv --ignore-scripts --no-audit --no-fund
scripts/setup-installed-cyna.sh
scripts/check-boundaries.sh
cyna check .
python3 scripts/test-cyna-native.py
python3 scripts/test-compare-camera-chart.py
python3 scripts/test_analyze_camera_render.py
python3 scripts/test_compare_native_precision.py
LIGHTCEPT_NEIV_CLI="$PWD/target/neiv/packages/neiv/bin/neiv.mjs" ui/neiv/build.sh
