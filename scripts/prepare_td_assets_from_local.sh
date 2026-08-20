#!/usr/bin/env bash
# Prepare local freeware C&C Gold disc trees for VanillaTD (desktop or iOS).
# Output lands under assets/vanillatd/ which is gitignored. Never commit MIX/ISO/VQA/AUD.
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ASSET_DIR="$ROOT_DIR/assets/vanillatd"
GDI_SRC=""
NOD_SRC=""

usage() {
  cat <<'USAGE'
Usage: scripts/prepare_td_assets_from_local.sh --gdi DIR --nod DIR

Copy locally provided Command & Conquer Gold disc contents into the ignored
assets tree used by VanillaTD (including the iOS debug bundle copy step).

Required:
  --gdi DIR         Mounted or extracted GDI disc directory
  --nod DIR         Mounted or extracted Nod disc directory

Options:
  -h, --help        Show this help

Notes:
  - Only copies from paths you provide on this machine.
  - Does not download game data.
  - Output under assets/vanillatd/ must never be committed.
USAGE
}

absolute_dir() {
  local path="$1"
  [[ -d "$path" ]] || { echo "Not a directory: $path" >&2; exit 2; }
  (cd "$path" && pwd -P)
}

validate_disc_root() {
  local name="$1"
  local source_dir="$2"

  if ! find "$source_dir" -maxdepth 3 -type f \( -iname '*.mix' -o -iname 'CONQUER.INI' -o -iname 'CONQUER.MIX' \) -print -quit | grep -q .; then
    echo "$name source does not contain expected Tiberian Dawn data (*.mix / CONQUER.INI)" >&2
    exit 2
  fi
}

copy_disc() {
  local name="$1"
  local source_dir="$2"
  local target_dir="$ASSET_DIR/$name"

  validate_disc_root "$name" "$source_dir"
  mkdir -p "$target_dir"
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete "$source_dir/" "$target_dir/"
  else
    rm -rf "$target_dir"
    mkdir -p "$target_dir"
    cp -a "$source_dir"/. "$target_dir/"
  fi
  echo "Prepared $name assets in $target_dir"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --gdi)
      [[ $# -ge 2 ]] || { echo "--gdi requires a directory" >&2; exit 2; }
      GDI_SRC="$(absolute_dir "$2")"
      shift 2
      ;;
    --nod)
      [[ $# -ge 2 ]] || { echo "--nod requires a directory" >&2; exit 2; }
      NOD_SRC="$(absolute_dir "$2")"
      shift 2
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if [[ -z "$GDI_SRC" || -z "$NOD_SRC" ]]; then
  usage >&2
  exit 2
fi

copy_disc gdi "$GDI_SRC"
copy_disc nod "$NOD_SRC"

# Convenience: also stage a flat "play" tree when CONQUER.MIX sits at disc root or under INSTALL.
mkdir -p "$ASSET_DIR/play"
if [[ -f "$ASSET_DIR/gdi/CONQUER.MIX" ]]; then
  # Prefer loose files at disc root into play/ without deleting sibling disc trees.
  cp -n "$ASSET_DIR/gdi/"*.MIX "$ASSET_DIR/play/" 2>/dev/null || true
  cp -n "$ASSET_DIR/gdi/"*.mix "$ASSET_DIR/play/" 2>/dev/null || true
elif [[ -f "$ASSET_DIR/gdi/INSTALL/CONQUER.MIX" ]]; then
  cp -n "$ASSET_DIR/gdi/INSTALL/"*.MIX "$ASSET_DIR/play/" 2>/dev/null || true
  cp -n "$ASSET_DIR/gdi/INSTALL/"*.mix "$ASSET_DIR/play/" 2>/dev/null || true
fi

echo "Assets are ready under $ASSET_DIR"
echo "Point VanillaTD data path at assets/vanillatd/play or a prepared install directory."
