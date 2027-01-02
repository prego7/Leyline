#!/usr/bin/env bash
# -----------------------------------------------------------------------------
# Скачивает официальный датасет Shiori (wwwroot из server.zip) и подготавливает
# его для оффлайн-режима Leyline (папка ./dataset).
#
# Зачем: приложение изначально получает игровые данные (персонажи, оружие и т.д.)
# с ресурс-сервера оригинала (метод описан в README авторского проекта). Для
# оффлайн-работы форка этот скрипт раскладывает те же данные в отдельную папку.
#
# Запуск:
#   bash scripts/fetch_dataset.sh
# Использование папки приложением (Linux):
#   LEYLINE_DATASET_DIR=$PWD/dataset ./build/linux/x64/debug/bundle/leyline
#
# ⚠️ ВАЖНО: датасет предназначен ТОЛЬКО для проверки (тестирования
# оффлайн-режима) и не предназначен для распространения. Папка ./dataset
# не входит в репозиторий форка — после проверки её можно удалить и
# воссоздать заново этим скриптом.
# -----------------------------------------------------------------------------
set -euo pipefail

# Печатаем предупреждение о назначении датасета
echo "⚠️  ВНИМАНИЕ: датасет предназначен ТОЛЬКО для проверки оффлайн-режима."

URL="https://github.com/Wolfteam/Shiori/releases/download/1.6.7%2B113/server.zip"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Скачиваю датасет: $URL"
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

# --- Патчи схемы -----------------------------------------------------------
# Данные релиза 1.6.7+113 старше схемы кода (1.8.18): добавляем поля,
# обязательные в текущих моделях, которых в старом датасете нет.

# banner history: модель требует imageFilename
p = "dataset/db/banners_history.json"
d = json.load(open(p, encoding="utf-8-sig"))
for b in d.get("banners", []):
    if "imageFilename" not in b:
        b["imageFilename"] = ((b.get("itemKeys") or ["unknown"])[0]) + ".webp"
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False)

# characters: модель требует iconImage
p = "dataset/db/characters.json"
d = json.load(open(p, encoding="utf-8-sig"))
for ch in d.get("characters", []):
    if "iconImage" not in ch:
        ch["iconImage"] = ch.get("image", "")
json.dump(d, open(p, "w", encoding="utf-8"), ensure_ascii=False)

# characters_icon: заполняем иконками персонажей из characters/
shutil.rmtree("dataset/characters_icon", ignore_errors=True)
os.makedirs("dataset/characters_icon", exist_ok=True)
for f in glob.glob("dataset/characters/*.webp"):
    shutil.copy(f, "dataset/characters_icon/")

print("Датасет готов. Файлов: %d, размер: %.1f MB"
      % (len([f for f in glob.glob('dataset/**/*', recursive=True) if os.path.isfile(f)]),
         sum(os.path.getsize(f) for f in glob.glob('dataset/**/*', recursive=True) if os.path.isfile(f)) / 1e6))
PY

echo
echo "Запуск приложения в оффлайн-режиме:"
echo "  LEYLINE_DATASET_DIR=$PWD/dataset ./build/linux/x64/debug/bundle/leyline"
