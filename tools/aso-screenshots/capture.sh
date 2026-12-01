#!/usr/bin/env bash
set -euo pipefail

APP_PATH="/tmp/lifelify_aso/dd/Build/Products/Debug-iphonesimulator/lifelify.app"
BUNDLE_ID="com.inazumimakoto.lifelog"

# Run from any directory. With no arguments, capture every App Store locale.
cd "$(dirname "$0")/../.."
all_locales=(ja en-US ko zh-Hans zh-Hant de-DE fr-FR es-ES pt-BR th it vi id)
if (( $# == 0 )); then
  set -- "${all_locales[@]}"
fi

apple_locale() {
  case "$1" in
    ja) echo ja_JP ;;
    en-US) echo en_US ;;
    ko) echo ko_KR ;;
    zh-Hans) echo zh_Hans_CN ;;
    zh-Hant) echo zh_Hant_TW ;;
    de-DE) echo de_DE ;;
    fr-FR) echo fr_FR ;;
    es-ES) echo es_ES ;;
    pt-BR) echo pt_BR ;;
    th) echo th_TH ;;
    it) echo it_IT ;;
    vi) echo vi_VN ;;
    id) echo id_ID ;;
    *) echo "Unknown locale '$1'. Choose from: ${all_locales[*]}" >&2; return 1 ;;
  esac
}

for locale in "$@"; do
  apple_locale "$locale" >/dev/null
done
if [[ ! -x "$APP_PATH/lifelify" ]]; then
  echo "Missing simulator app: $APP_PATH" >&2
  exit 1
fi
for ((n = 1; n <= 27; n++)); do
  printf -v photo '/tmp/lifelify_aso/diary_photos/photo_%02d.jpg' "$n"
  if [[ ! -s "$photo" ]]; then
    echo "Missing showcase photo: $photo" >&2
    exit 1
  fi
done
python3 -c 'from PIL import Image'
UDID=$(xcrun simctl create "lifelify ASO" com.apple.CoreSimulator.SimDeviceType.iPhone-17-Pro-Max)
cleanup() {
  xcrun simctl shutdown "$UDID" >/dev/null 2>&1 || true
  xcrun simctl delete "$UDID" >/dev/null 2>&1 || true
}
trap cleanup EXIT

xcrun simctl boot "$UDID"
xcrun simctl bootstatus "$UDID" -b
xcrun simctl ui "$UDID" appearance light
xcrun simctl status_bar "$UDID" override --time "9:41" --dataNetwork 5g --wifiMode active --wifiBars 3 --cellularMode active --cellularBars 4 --batteryState charged --batteryLevel 100
xcrun simctl install "$UDID" "$APP_PATH"

SCREENS=(
  "01-review-calendar.png:review-calendar:4.5"
  "02-today.png:today:3.5"
  "03-wallpaper-lockscreen.png:wallpaper-lockscreen:3.5"
  "04-schedule-month.png:schedule-month:3.5"
  "05-review-map.png:review-map:5.5"
  "06-habits.png:habits:3.5"
  "07-diary-detail.png:diary-detail:3.5"
  "07b-health.png:health:3.5"
  "08-letters.png:letters:3.5"
  "09-shopping.png:shopping:3.5"
  "10-countdown.png:countdown:3.5"
  "widgets-sheet.png:widget-gallery:3.5"
)

for LOC in "$@"; do
  APPLE_LOC=$(apple_locale "$LOC")
  echo "Capturing $LOC ($APPLE_LOC)"
  CAP_DIR="/tmp/lifelify_aso/captures/$LOC"
  PART_DIR="/tmp/lifelify_aso/ui_parts/$LOC"
  mkdir -p "$CAP_DIR" "$PART_DIR"

  for item in "${SCREENS[@]}"; do
    IFS=: read -r FNAME SCREEN WAIT_SEC <<< "$item"
    xcrun simctl terminate "$UDID" "$BUNDLE_ID" >/dev/null 2>&1 || true
    xcrun simctl launch "$UDID" "$BUNDLE_ID" \
      -AppleLanguages "(\"$LOC\")" \
      -AppleLocale "$APPLE_LOC" \
      -aso-showcase \
      -aso-lang "$LOC" \
      -aso-screen "$SCREEN" >/dev/null
    sleep "$WAIT_SEC"
    xcrun simctl io "$UDID" screenshot "$CAP_DIR/$FNAME" >/dev/null
  done

  # Crop authentic localized UI parts & 3 SwiftUI widgets
  python3 - "$CAP_DIR" "$PART_DIR" <<'PY'
import sys, os
from PIL import Image

cap_dir, part_dir = sys.argv[1], sys.argv[2]
crops = [
    ("02-today.png", "card-today-header.png", (42, 378, 1277, 613)),
    ("02-today.png", "card-letter-banner.png", (55, 665, 1254, 846)),
    ("02-today.png", "card-today-events.png", (52, 960, 1267, 1594)),
    ("02-today.png", "card-today-task.png", (52, 2265, 1267, 2558)),
    ("04-schedule-month.png", "card-cal-strip.png", (39, 894, 1280, 1411)),
    ("05-review-map.png", "card-map.png", (59, 1038, 1260, 2050)),
    ("06-habits.png", "card-grass.png", (55, 539, 1264, 1376)),
    ("06-habits.png", "card-habit-walk.png", (55, 1772, 1264, 2214)),
    ("07b-health.png", "card-steps.png", (89, 676, 641, 1038)),
    ("07b-health.png", "card-sleep.png", (678, 676, 1230, 1038)),
    ("07b-health.png", "card-sleep-chart.png", (52, 1210, 1267, 2202)),
    ("09-shopping.png", "card-shopping.png", (42, 516, 1277, 1210)),
    ("widgets-sheet.png", "widget-schedule.png", (114, 627, 1206, 1137)),
    ("widgets-sheet.png", "widget-habit.png", (114, 1221, 1206, 1731)),
    ("widgets-sheet.png", "widget-anniversary.png", (114, 1815, 1206, 2325)),
]
for src, dst, box in crops:
    im = Image.open(os.path.join(cap_dir, src))
    im.crop(box).save(os.path.join(part_dir, dst))
print(f"Cropped 15 UI parts for {os.path.basename(cap_dir)}")
PY

  node tools/aso-screenshots/render.mjs "$LOC" "$CAP_DIR" "docs/app-store-screenshots/$LOC" "$PART_DIR"
  node tools/aso-screenshots/render-header.mjs "$LOC" "docs/app-store-screenshots/$LOC" "$PART_DIR"
done
echo "Finished capture and rendering for $*."
