#!/bin/sh
# Puts AutOmap, Python and the libraries together as plain files, for a page that makes maps in the browser (run.mjs).
#   sh browser/build.sh <out folder> [--models | --models=<folder with trees.json, trees.bin, unet.json and unet.onnx>]
# --models takes the trained models of this repository along. Without it the page uses the built-in rules only.
# Needs Node.js, Python 3 and curl. Pyodide (about 300 MB unpacked) is downloaded once, to PYODIDE_CACHE if that is set.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
[ $# -ge 1 ] || { sed -n '2,5s/^# //p' "$0"; exit 2; }
out=$1
case "${2-}" in
  '') models= ;;
  --models) models="$here/../automap/data/models" ;;
  --models=*) models=${2#--models=} ;;
  *) echo "unknown option: $2" >&2; exit 2 ;;
esac
version=314.0.8
sum=ce4ac9b450c22b1cee278ddda7c12ee5b83acb1f967d0675fff189be6739e574
cache="${PYODIDE_CACHE:-$here/node_modules/.cache}/pyodide-$version"
(cd "$here" && npm ci --no-audit --no-fund --silent)
if [ ! -f "$cache/pyodide/pyodide-lock.json" ]; then
  mkdir -p "$cache"
  curl -fL --retry 3 -o "$cache/release.tar.bz2" "https://github.com/pyodide/pyodide/releases/download/$version/pyodide-$version.tar.bz2"
  echo "$sum  $cache/release.tar.bz2" | sha256sum -c -
  tar -xjf "$cache/release.tar.bz2" -C "$cache"
fi
python3 "$here/pack_generator.py" "$cache/pyodide" "$out" ${models:+"$models"}
