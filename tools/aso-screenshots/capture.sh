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

capture_is_ready() {
  python3 - "$1" "$2" <<'READY'
import sys
from PIL import Image

path, screen = sys.argv[1:]
with Image.open(path) as image:
    if image.size != (1320, 2868):
        sys.exit(1)
    pixels = image.convert("RGB").load()
    # The startup storyboard shows a centered black and blue logo on white.
    r, g, b = pixels[800, 1500]
    logo_is_visible = r < 20 and 110 <= g <= 145 and b >= 240 and max(pixels[600, 1450]) < 60
    white_backdrop = all(min(pixels[x, y]) >= 250 for x in (100, 1200) for y in (500, 1500, 2200, 2600))
    if logo_is_visible and white_backdrop:
        sys.exit(1)
    # The Today view can briefly appear before a full-screen cover opens.
    if screen == "wallpaper-lockscreen":
        r, g, b = pixels[100, 500]
        if b - r < 40:
            sys.exit(1)
    cover_backgrounds = {
        "diary-detail": (242, 242, 247),
        "letters": (242, 242, 247),
        "widget-gallery": (240, 245, 253),
    }
    if screen in cover_backgrounds:
        expected = cover_backgrounds[screen]
        if any(abs(actual - target) > 5 for actual, target in zip(pixels[16, 500], expected)):
            sys.exit(1)
READY
}

SCREENS=(
  # The first launch also waits out any system banner from a fresh simulator.
  "01-review-calendar.png:review-calendar:15"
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
    ready=false
    for ((attempt = 1; attempt <= 4; attempt++)); do
      if xcrun simctl io "$UDID" screenshot "$CAP_DIR/$FNAME" >/dev/null && capture_is_ready "$CAP_DIR/$FNAME" "$SCREEN"; then
        ready=true
        break
      fi
      if (( attempt < 4 )); then
        echo "Waiting for $SCREEN to finish loading ($LOC, attempt $attempt)" >&2
        sleep 3
      fi
    done
    if [[ "$ready" == false ]]; then
      echo "Could not capture a ready $SCREEN screen for $LOC" >&2
      exit 1
    fi
  done

  # Crop authentic localized UI parts & 3 SwiftUI widgets
  python3 - "$CAP_DIR" "$PART_DIR" <<'PY'
import os
import sys
from itertools import groupby
from PIL import Image

cap_dir, part_dir = sys.argv[1], sys.argv[2]

def matching_spans(pixels, start, end, columns, matches_color):
    def row_matches(y):
        return sum(matches_color(*pixels[x, y]) for x in columns) >= len(columns) * 0.8

    for matched, rows in groupby(range(start, end), key=row_matches):
        if matched:
            rows = list(rows)
            yield rows[0], rows[-1] + 1

def is_card_material(r, g, b):
    return min(r, g, b) >= 239 and max(r, g, b) <= 249

def calendar_strip_crop(image):
    # Keep the first two weeks together. The month grid can shift vertically
    # with localized controls and weekday labels.
    pixels = image.convert("RGB").load()
    def empty_row(y):
        return all(min(pixels[x, y]) >= 245 for x in range(50, 1270, 3))

    gaps = [list(rows) for empty, rows in groupby(range(1365, 1545), key=empty_row) if empty]
    gap = max(gaps, key=len, default=[])
    if len(gap) < 24:
        raise SystemExit("Could not find the gap after the second week in 04-schedule-month.png")
    return (39, 894, 1280, gap[12])

def today_crops(image):
    # Light-mode capture on the 1320px-wide simulator.
    pixels = image.convert("RGB").load()
    # Use the space inside the letter's left edge, clear of the icon and text.
    # The warm fill distinguishes the letter from the seasonal banner.
    letter = next(((top, bottom) for top, bottom in
                   matching_spans(pixels, 610, 2000, range(76, 96, 2),
                                  lambda r, g, b: r >= 250 and r - g >= 8 and g - b >= 7)
                   if bottom - top >= 90), None)
    if letter is None:
        raise SystemExit("Could not find the Today letter banner in 02-today.png")
    letter_top, letter_bottom = letter

    # Look below the letter and its help text for the thin-material Calendar
    # card. End at the second event divider so both rows fit without clipping.
    columns = range(450, 1030, 12)
    events_top = next((top for top, bottom in
                       matching_spans(pixels, letter_bottom, 2300, columns, is_card_material)
                       if bottom - top >= 24), None)
    if events_top is None:
        raise SystemExit("Could not find the Today Calendar card in 02-today.png")
    dividers = list(matching_spans(
        pixels, events_top + 100, 2340, columns,
        lambda r, g, b: 170 <= min(r, g, b) <= max(r, g, b) <= 204
        and max(r, g, b) - min(r, g, b) <= 5,
    ))
    if len(dividers) < 2:
        raise SystemExit("Could not find two complete Today Calendar rows in 02-today.png")
    return [
        ("card-today-header.png", (42, 378, 1277, 613)),
        ("card-letter-banner.png", (42, letter_top - 24, 1296, letter_bottom + 3)),
        ("card-today-events.png", (48, events_top, 1272, dividers[1][0])),
    ]

with Image.open(os.path.join(cap_dir, "02-today.png")) as today:
    home_crops = today_crops(today)
    for dst, box in home_crops:
        today.crop(box).save(os.path.join(part_dir, dst))

with Image.open(os.path.join(cap_dir, "07b-health.png")) as health:
    # Follow the chart card's background beside its localized labels.
    chart = next(((top, bottom) for top, bottom in
                  matching_spans(health.convert("RGB").load(), 1050, 2550, range(76, 94, 2), is_card_material)
                  if bottom - top >= 700), None)
    if chart is None:
        raise SystemExit("Could not find the sleep chart card in 07b-health.png")
    top, bottom = chart
    health.crop((52, top - 4, 1267, bottom + 4)).save(os.path.join(part_dir, "card-sleep-chart.png"))

with Image.open(os.path.join(cap_dir, "04-schedule-month.png")) as schedule:
    schedule.crop(calendar_strip_crop(schedule)).save(os.path.join(part_dir, "card-cal-strip.png"))

def habit_walk_crop(image):
    # Follow the first habit row's blue mini-grid and weekday checkmarks so
    # multi-line localized helper text above the list never clips the card.
    pixels = image.convert("RGB").load()
    blue_rows = [
        y for y in range(1650, 2400)
        if sum(1 for x in range(760, 1020, 4) if pixels[x, y][2] > 200 and pixels[x, y][0] < 60) >= 10
    ]
    if not blue_rows:
        raise SystemExit("Could not find the first habit row in 06-habits.png")
    return (55, min(blue_rows) - 14, 1264, max(blue_rows) + 37)

with Image.open(os.path.join(cap_dir, "06-habits.png")) as habits:
    habits.crop(habit_walk_crop(habits)).save(os.path.join(part_dir, "card-habit-walk.png"))

crops = [
    ("05-review-map.png", "card-map.png", (59, 1038, 1260, 2050)),
    ("06-habits.png", "card-grass.png", (55, 539, 1264, 1376)),
    ("07b-health.png", "card-steps.png", (89, 676, 641, 1038)),
    ("07b-health.png", "card-sleep.png", (678, 676, 1230, 1038)),
    ("09-shopping.png", "card-shopping.png", (42, 516, 1277, 1210)),
    ("widgets-sheet.png", "widget-schedule.png", (114, 627, 1206, 1137)),
    ("widgets-sheet.png", "widget-habit.png", (114, 1221, 1206, 1731)),
    ("widgets-sheet.png", "widget-anniversary.png", (114, 1815, 1206, 2325)),
]
for src, dst, box in crops:
    with Image.open(os.path.join(cap_dir, src)) as im:
        im.crop(box).save(os.path.join(part_dir, dst))
print(f"Cropped {len(home_crops) + len(crops) + 3} UI parts for {os.path.basename(cap_dir)}")
PY

  node tools/aso-screenshots/render.mjs "$LOC" "$CAP_DIR" "docs/app-store-screenshots/$LOC" "$PART_DIR"
  node tools/aso-screenshots/render-header.mjs "$LOC" "docs/app-store-screenshots/$LOC" "$PART_DIR"
done
echo "Finished capture and rendering for $*."
