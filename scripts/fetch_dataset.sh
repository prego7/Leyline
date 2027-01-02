#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# Downloads the official Shiori dataset (wwwroot from server.zip) and prepares
# it for Leyline's offline mode (folder ./dataset).
#
# Why: the app originally receives game data (characters, weapons, etc.) from
# the upstream resource server (the method is described in the upstream README).
# For the offline fork, this script unpacks the same data into a local folder.
#
# Usage:
#   bash scripts/fetch_dataset.sh
# Using the folder from the app (Linux):
#   LEYLINE_DATASET_DIR=$PWD/dataset ./build/linux/x64/debug/bundle/leyline
#
# NOTE: the dataset is intended for TESTING/VERIFICATION only and is not meant
# for distribution. The ./dataset folder is not part of the repository — you
# can delete it after checking and recreate it with this script.
# -----------------------------------------------------------------------------
set -euo pipefail

# Warn about the dataset purpose
echo "NOTE: the dataset is intended for testing/verification of the offline mode only."

URL="https://github.com/Wolfteam/Shiori/releases/download/1.6.7%2B113/server.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading dataset: $URL"
curl -L --retry 3 -o "$TMP/server.zip" "$URL"

python3 - "$TMP/server.zip" <<'PY'
import glob, json, os, shutil, sys, zipfile

zf = zipfile.ZipFile(sys.argv[1])
base = "dataset"
os.makedirs(base, exist_ok=True)

for name in zf.namelist():
    if not name.startswith("wwwroot/") or "__MACOSX" in name or ".DS_Store" in name:
        continue
    rel = os.path.relpath(name, "wwwroot")
    dest = os.path.join(base, rel)
    if name.endswith("/"):
        os.makedirs(dest, exist_ok=True)
        continue
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    with zf.open(name) as src, open(dest, "wb") as out:
        out.write(src.read())

# --- Schema patches ---------------------------------------------------------
# Release 1.6.7+113 data is older than the code schema (1.8.18): add the fields
# required by the current models but missing from the old dataset.

# banner history: the model requires imageFilename
p = "dataset/db/banners_history.json"
d = json.load(open(p, encoding="utf-8-sig"))
for b in d.get("banners", []):
    if "imageFilename" not in b:
        b["imageFilename"] = ((b.get("itemKeys") or ["unknown"])[0]) + ".webp"
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False)

# characters: the model requires iconImage
p = "dataset/db/characters.json"
d = json.load(open(p, encoding="utf-8-sig"))
for ch in d.get("characters", []):
    if "iconImage" not in ch:
        ch["iconImage"] = ch.get("image", "")
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False)

# characters_icon: populated with character icons from characters/
shutil.rmtree("dataset/characters_icon", ignore_errors=True)
os.makedirs("dataset/characters_icon", exist_ok=True)
for f in glob.glob("dataset/characters/*.webp"):
    shutil.copy(f, "dataset/characters_icon/")

print("Dataset ready. Files: %d, size: %.1f MB"
      % (len([f for f in glob.glob('dataset/**/*', recursive=True) if os.path.isfile(f)]),
         sum(os.path.getsize(f) for f in glob.glob('dataset/**/*', recursive=True) if os.path.isfile(f)) / 1e6))
PY

echo
echo
echo "Running the app in offline mode:"
echo "  LEYLINE_DATASET_DIR=$PWD/dataset ./build/linux/x64/debug/bundle/leyline"
