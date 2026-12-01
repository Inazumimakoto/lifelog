#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fontStack, localeAssetDirectory, toDataUri } from './render-assets.mjs';

const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const WIDTH = 1320;
const HEIGHT = 2868;
const TRIPTYCH_WIDTH = WIDTH * 3; // 3960px seamless 3-panel hero

const args = process.argv.slice(2);
const locale = args[0] || 'ja';
const capturesDir = args[1] || localeAssetDirectory('captures', locale);
const outDir = args[2] || path.resolve(process.cwd(), `docs/app-store-screenshots/${locale}`);
const partsDir = args[3] || localeAssetDirectory('ui_parts', locale);
const slidesPath = path.resolve(process.cwd(), `tools/aso-screenshots/slides.${locale}.json`);
const photosDir = '/tmp/lifelify_aso/diary_photos';
const cjk = { heroTitleSize: 110, panelTitleSize: 88, kwFontSize: 38, kwGap: 22 };
const latin = { heroTitleSize: 96, panelTitleSize: 78, kwFontSize: 30, kwGap: 12 };
const typography = {
  ja: cjk,
  ko: cjk,
  'zh-Hans': { ...cjk, heroTitleSize: 98 },
  'zh-Hant': { ...cjk, heroTitleSize: 94 },
  'en-US': latin,
  'de-DE': latin,
  'fr-FR': latin,
  'es-ES': latin,
  'pt-BR': latin,
  it: latin,
  vi: { ...latin, heroTitleSize: 90, panelTitleSize: 76 },
  id: { ...latin, kwFontSize: 28, kwGap: 10 },
  th: { heroTitleSize: 88, panelTitleSize: 78, kwFontSize: 34, kwGap: 16 },
};
const { heroTitleSize, panelTitleSize, kwFontSize, kwGap } = typography[locale];

const config = JSON.parse(fs.readFileSync(slidesPath, 'utf8'));
const captures = [
  config.triptych.slide2.capture,
  config.triptych.slide3.lockscreenCapture,
  config.triptych.slide3.todayCapture,
  ...config.singles.flatMap(slide => [slide.capture, slide.secondaryCapture]),
].filter(Boolean);
const missing = captures
  .map(name => path.join(capturesDir, name))
  .filter(file => !fs.statSync(file, { throwIfNoEntry: false })?.isFile());
if (missing.length) {
  throw new Error(`Missing capture PNGs for ${locale}:\n${missing.join('\n')}`);
}
for (const slide of config.singles) {
  if (slide.widget && !fs.statSync(path.join(partsDir, slide.widget), { throwIfNoEntry: false })?.isFile()) {
    throw new Error(`Missing widget crop for ${locale}: ${path.join(partsDir, slide.widget)}`);
  }
}

fs.mkdirSync(outDir, { recursive: true });
const tmpHtmlDir = path.join('/tmp/lifelify_aso/html', locale);
fs.mkdirSync(tmpHtmlDir, { recursive: true });

const iconDataUri = toDataUri(path.resolve(process.cwd(), 'lifelog/Assets.xcassets/AppIcon.appiconset/lifelify_final_icon.png'));
const photoUri = (n) => toDataUri(path.join(photosDir, `photo_${String(n).padStart(2, '0')}.jpg`));
const partUri = (name) => toDataUri(path.join(partsDir, name));

const THEMES = {
  lavender: {
    bg: 'radial-gradient(circle at 80% 10%, rgba(139,92,246,0.16), transparent 48%), radial-gradient(circle at 18% 28%, rgba(59,130,246,0.12), transparent 48%), linear-gradient(180deg, #F9F8FF 0%, #F1F0FF 55%, #E7E8FF 100%)',
    title: '#0F1124',
  },
  aqua: {
    bg: 'radial-gradient(circle at 20% 12%, rgba(14,165,233,0.17), transparent 48%), radial-gradient(circle at 84% 28%, rgba(16,185,129,0.13), transparent 48%), linear-gradient(180deg, #F4FCFF 0%, #E8F8FE 55%, #DAF2FC 100%)',
    title: '#081726',
  },
  mint: {
    bg: 'radial-gradient(circle at 78% 12%, rgba(34,197,94,0.17), transparent 48%), radial-gradient(circle at 18% 30%, rgba(16,185,129,0.12), transparent 46%), linear-gradient(180deg, #F5FEF8 0%, #E8FAEF 55%, #DBF6E6 100%)',
    title: '#071F13',
  },
  warm: {
    bg: 'radial-gradient(circle at 22% 14%, rgba(251,146,60,0.18), transparent 48%), radial-gradient(circle at 82% 28%, rgba(244,114,182,0.12), transparent 46%), linear-gradient(180deg, #FFFBF7 0%, #FFF4EA 55%, #FDE9D8 100%)',
    title: '#1F130B',
  },
  amber: {
    bg: 'radial-gradient(circle at 50% 14%, rgba(245,158,11,0.19), transparent 48%), radial-gradient(circle at 18% 72%, rgba(251,191,36,0.14), transparent 50%), linear-gradient(180deg, #FFFDF6 0%, #FEF7E3 55%, #FDEEC7 100%)',
    title: '#1F1607',
  },
  teal: {
    bg: 'radial-gradient(circle at 80% 14%, rgba(20,184,166,0.17), transparent 48%), radial-gradient(circle at 18% 32%, rgba(14,165,233,0.13), transparent 46%), linear-gradient(180deg, #F3FEFC 0%, #E6FAF7 55%, #D6F4EF 100%)',
    title: '#072220',
  },
  rose: {
    bg: 'radial-gradient(circle at 22% 14%, rgba(244,63,94,0.15), transparent 48%), radial-gradient(circle at 82% 30%, rgba(251,146,60,0.16), transparent 48%), linear-gradient(180deg, #FFF7F8 0%, #FFEFF2 55%, #FDE4EA 100%)',
    title: '#240B12',
  },
};

function buildTriptychHtml(triptych) {
  const reviewUri = toDataUri(path.join(capturesDir, triptych.slide2.capture));
  const lockUri = toDataUri(path.join(capturesDir, triptych.slide3.lockscreenCapture));

  const title1 = triptych.slide1.title.replace(/\n/g, '<br/>');
  const title2 = triptych.slide2.title.replace(/\n/g, '<br/>');
  const title3 = triptych.slide3.title.replace(/\n/g, '<br/>');
  const kwHtml = triptych.slide1.keywords.map((k) => `<span>${k}</span>`).join('<i class="sep">·</i>');

  return `<!DOCTYPE html>
<html lang="${locale}">
<head>
<meta charset="utf-8" />
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    width: ${TRIPTYCH_WIDTH}px;
    height: ${HEIGHT}px;
    overflow: hidden;
    font-family: ${fontStack(locale)};
    -webkit-font-smoothing: antialiased;
  }
  .canvas {
    position: relative;
    width: ${TRIPTYCH_WIDTH}px;
    height: ${HEIGHT}px;
    background:
      radial-gradient(circle at 12% 14%, rgba(59,130,246,0.16), transparent 34%),
      radial-gradient(circle at 46% 18%, rgba(14,165,233,0.15), transparent 34%),
      radial-gradient(circle at 84% 22%, rgba(99,102,241,0.16), transparent 34%),
      radial-gradient(circle at 28% 82%, rgba(16,185,129,0.13), transparent 32%),
      radial-gradient(circle at 72% 84%, rgba(245,158,11,0.11), transparent 32%),
      linear-gradient(125deg, #F8FBFF 0%, #EEF5FF 36%, #F3F6FF 68%, #ECF3FF 100%);
    overflow: hidden;
  }

  .orb {
    position: absolute;
    border-radius: 50%;
    filter: blur(110px);
    pointer-events: none;
    z-index: 1;
  }

  .photo-card {
    position: absolute;
    background: #FFFFFF;
    padding: 14px;
    border-radius: 40px;
    box-shadow: 0 34px 80px rgba(15, 23, 42, 0.14), 0 8px 22px rgba(15, 23, 42, 0.06);
    z-index: 6;
    overflow: hidden;
  }
  .photo-card img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    border-radius: 28px;
    display: block;
  }
  .photo-pill {
    position: absolute;
    top: 26px;
    left: 26px;
    right: 26px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    pointer-events: none;
  }
  .day-num {
    background: rgba(15, 23, 42, 0.56);
    backdrop-filter: blur(10px);
    color: #fff;
    font-size: 24px;
    font-weight: 700;
    padding: 4px 14px;
    border-radius: 14px;
  }
  .mood-dot {
    font-size: 32px;
    filter: drop-shadow(0 4px 8px rgba(0,0,0,0.25));
  }

  .ui-card {
    position: absolute;
    background: #FFFFFF;
    border-radius: 40px;
    box-shadow: 0 34px 84px rgba(15, 23, 42, 0.15), 0 8px 22px rgba(15, 23, 42, 0.06);
    border: 2px solid rgba(255, 255, 255, 0.95);
    overflow: hidden;
    z-index: 8;
  }
  .ui-card img {
    width: 100%;
    height: auto;
    display: block;
  }

  .panel1-copy {
    position: absolute;
    left: 72px;
    top: 795px;
    width: 1176px;
    text-align: center;
    z-index: 15;
    display: flex;
    flex-direction: column;
    align-items: center;
  }
  .brand-mark {
    display: flex;
    align-items: center;
    gap: 22px;
    margin-bottom: 44px;
    background: rgba(255, 255, 255, 0.85);
    backdrop-filter: blur(20px);
    padding: 16px 34px 16px 18px;
    border-radius: 36px;
    box-shadow: 0 18px 46px rgba(15, 23, 42, 0.08);
    border: 1.5px solid rgba(255,255,255,0.95);
  }
  .brand-mark img {
    width: 78px;
    height: 78px;
    border-radius: 20px;
    box-shadow: 0 6px 16px rgba(15,23,42,0.12);
  }
  .brand-mark span {
    font-size: 46px;
    font-weight: 800;
    letter-spacing: -0.03em;
    color: #0B1220;
  }
  .hero-h1 {
    font-size: ${heroTitleSize}px;
    font-weight: 800;
    line-height: ${locale === 'th' || locale === 'vi' ? 1.35 : 1.18};
    letter-spacing: ${locale === 'th' ? 'normal' : '-0.04em'};
    color: #0B1220;
    margin-bottom: 36px;
  }
  .kw-line {
    display: inline-flex;
    align-items: center;
    gap: ${kwGap}px;
    font-size: ${kwFontSize}px;
    font-weight: 700;
    color: #334155;
    letter-spacing: ${locale === 'th' ? 'normal' : '0.01em'};
    background: rgba(255, 255, 255, 0.72);
    backdrop-filter: blur(14px);
    padding: 18px 36px;
    border-radius: 999px;
    border: 1.5px solid rgba(255,255,255,0.9);
    box-shadow: 0 14px 36px rgba(15,23,42,0.06);
    white-space: nowrap;
  }
  .kw-line .sep {
    font-style: normal;
    color: #94A3B8;
  }

  .panel-title {
    position: absolute;
    top: 170px;
    width: ${WIDTH}px;
    padding: 0 72px;
    text-align: center;
    z-index: 15;
  }
  .panel-title h1 {
    font-size: ${panelTitleSize}px;
    font-weight: 800;
    line-height: ${locale === 'th' || locale === 'vi' ? 1.35 : 1.2};
    letter-spacing: ${locale === 'th' ? 'normal' : '-0.035em'};
    color: #0B1220;
  }

  .iphone {
    position: absolute;
    background: #141821;
    box-shadow: 0 60px 140px rgba(15, 23, 42, 0.22), 0 16px 40px rgba(15, 23, 42, 0.10), 0 0 0 3px rgba(255,255,255,0.72);
    z-index: 10;
  }
  .iphone-screen {
    width: 100%;
    height: 100%;
    overflow: hidden;
    background: #fff;
  }
  .iphone-screen img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    object-position: top center;
    display: block;
  }
</style>
</head>
<body>
  <div class="canvas">
    <div class="orb" style="width:900px;height:900px;left:980px;top:360px;background:rgba(59,130,246,0.16);"></div>
    <div class="orb" style="width:900px;height:900px;left:2260px;top:1580px;background:rgba(99,102,241,0.15);"></div>

    <!-- PANEL 1 (x: 0 .. 1320) : ALL-IN-ONE CONCEPT HERO -->
    <div class="ui-card" style="left: 44px; top: 82px; width: 635px; border-radius: 36px; transform: rotate(-3deg); z-index: 9;">
      <img src="${partUri('card-today-events.png')}" />
    </div>
    <div class="ui-card" style="left: 710px; top: 96px; width: 565px; border-radius: 34px; padding: 14px 10px 8px; background: #fff; transform: rotate(3.2deg); z-index: 10;">
      <img src="${partUri('card-cal-strip.png')}" />
    </div>
    <div class="ui-card" style="left: 84px; top: 538px; width: 565px; border-radius: 32px; padding: 16px 24px; background: rgba(255,255,255,0.95); transform: rotate(-1.8deg); z-index: 11;">
      <img src="${partUri('card-today-header.png')}" />
    </div>
    <div class="photo-card" style="left: 955px; top: 432px; width: 290px; height: 355px; transform: rotate(5.5deg); z-index: 11;">
      <img src="${photoUri(1)}" />
      <div class="photo-pill"><span class="day-num">1</span><span class="mood-dot">😄</span></div>
    </div>

    <div class="panel1-copy">
      <div class="brand-mark">
        <img src="${iconDataUri}" />
        <span>lifelify</span>
      </div>
      <h1 class="hero-h1">${title1}</h1>
      <div class="kw-line">${kwHtml}</div>
    </div>

    <div class="ui-card" style="left: 52px; top: 1485px; width: 690px; border-radius: 32px; transform: rotate(-2.5deg); z-index: 12;">
      <img src="${partUri('card-letter-banner.png')}" />
    </div>
    <div class="ui-card" style="left: 785px; top: 1445px; width: 480px; border-radius: 36px; transform: rotate(3deg); z-index: 11;">
      <img src="${partUri('card-map.png')}" />
    </div>
    <div class="ui-card" style="left: 44px; top: 1710px; width: 695px; border-radius: 38px; transform: rotate(-2deg); z-index: 11;">
      <img src="${partUri('card-grass.png')}" />
    </div>
    <div class="ui-card" style="left: 765px; top: 1900px; width: 515px; border-radius: 36px; padding: 10px 8px; background: #fff; transform: rotate(2.5deg); z-index: 12;">
      <img src="${partUri('card-sleep-chart.png')}" />
    </div>
    <div class="photo-card" style="left: 54px; top: 2305px; width: 325px; height: 400px; transform: rotate(-5.5deg); z-index: 10;">
      <img src="${photoUri(11)}" />
      <div class="photo-pill"><span class="day-num">6</span><span class="mood-dot">😄</span></div>
    </div>
    <div class="ui-card" style="left: 412px; top: 2315px; width: 325px; border-radius: 32px; transform: rotate(2.5deg); z-index: 13;">
      <img src="${partUri('card-steps.png')}" />
    </div>
    <div class="ui-card" style="left: 422px; top: 2565px; width: 325px; border-radius: 32px; transform: rotate(-2deg); z-index: 14;">
      <img src="${partUri('card-sleep.png')}" />
    </div>
    <div class="ui-card" style="left: 780px; top: 2515px; width: 495px; border-radius: 34px; transform: rotate(2.5deg); z-index: 14;">
      <img src="${partUri('card-habit-walk.png')}" />
    </div>

    <!-- PANEL 2 (x: 1320 .. 2640) : HERO REVIEW CALENDAR -->
    <div class="panel-title" style="left: 1320px;">
      <h1>${title2}</h1>
    </div>
    <div class="photo-card" style="left: 1195px; top: 585px; width: 245px; height: 310px; transform: rotate(-7deg); z-index: 7;">
      <img src="${photoUri(2)}" />
    </div>
    <div class="iphone" style="left: 1465px; top: 530px; width: 1030px; height: 2232px; border-radius: 138px; padding: 26px;">
      <div class="iphone-screen" style="border-radius: 114px;">
        <img src="${reviewUri}" />
      </div>
    </div>

    <!-- PANEL 3 (x: 2640 .. 3960) : ACTUAL LOCK SCREEN CALENDAR -->
    <div class="panel-title" style="left: 2640px;">
      <h1>${title3}</h1>
    </div>
    <div class="iphone" style="left: 2785px; top: 530px; width: 1030px; height: 2232px; border-radius: 138px; padding: 26px; z-index: 12; box-shadow: 0 60px 140px rgba(7, 12, 24, 0.30), 0 0 0 3px rgba(255,255,255,0.62);">
      <div class="iphone-screen" style="border-radius: 114px; background: #0B1220;">
        <img src="${lockUri}" />
      </div>
    </div>
  </div>
</body>
</html>`;
}

function buildSingleHtml(slide) {
  const theme = THEMES[slide.theme] || THEMES.lavender;
  const mainUri = toDataUri(path.join(capturesDir, slide.capture));
  const secondaryUri = slide.secondaryCapture ? toDataUri(path.join(capturesDir, slide.secondaryCapture)) : '';
  const titleHtml = slide.title.replace(/\n/g, '<br/>');

  let visualSection = '';
  if (slide.layout === 'dual-overlap') {
    visualSection = `
      <div class="device-stage" style="top: 530px; left: -110px;">
        <div class="iphone-frame" style="width: 930px; height: 2016px; border-radius: 126px; padding: 24px;">
          <div class="iphone-screen" style="border-radius: 104px;">
            <img src="${secondaryUri}" />
          </div>
        </div>
      </div>
      <div class="device-stage" style="top: 1160px; right: -40px; left: auto;">
        <div class="iphone-frame" style="width: 670px; height: 1452px; border-radius: 96px; padding: 20px; box-shadow: 0 54px 120px rgba(15,23,42,0.28), 0 0 0 2.5px rgba(255,255,255,0.75);">
          <div class="iphone-screen" style="border-radius: 78px;">
            <img src="${mainUri}" />
          </div>
        </div>
      </div>
    `;
  } else if (slide.layout === 'hero-with-widget') {
    const widgetUri = slide.widget ? partUri(slide.widget) : '';
    visualSection = `
      <div class="device-stage" style="top: 495px;">
        <div class="iphone-frame" style="width: 980px; height: 2124px; border-radius: 132px; padding: 24px;">
          <div class="iphone-screen" style="border-radius: 110px;">
            <img src="${mainUri}" />
          </div>
        </div>
      </div>
      ${widgetUri ? `
      <div class="widget-showcase">
        <img src="${widgetUri}" />
      </div>
      ` : ''}
    `;
  } else {
    visualSection = `
      <div class="device-stage" style="top: 525px;">
        <div class="iphone-frame" style="width: 1040px; height: 2254px; border-radius: 138px; padding: 26px;">
          <div class="iphone-screen" style="border-radius: 114px;">
            <img src="${mainUri}" />
          </div>
        </div>
      </div>
    `;
  }

  return `<!DOCTYPE html>
<html lang="${locale}">
<head>
<meta charset="utf-8" />
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    width: ${WIDTH}px;
    height: ${HEIGHT}px;
    overflow: hidden;
    font-family: ${fontStack(locale)};
    -webkit-font-smoothing: antialiased;
  }
  .canvas {
    position: relative;
    width: ${WIDTH}px;
    height: ${HEIGHT}px;
    background: ${theme.bg};
    overflow: hidden;
  }
  .header {
    position: relative;
    z-index: 10;
    padding: 168px 72px 0;
    text-align: center;
  }
  h1 {
    font-size: ${panelTitleSize}px;
    font-weight: 800;
    line-height: ${locale === 'th' || locale === 'vi' ? 1.35 : 1.2};
    letter-spacing: ${locale === 'th' ? 'normal' : '-0.035em'};
    color: ${theme.title};
  }
  .device-stage {
    position: absolute;
    left: 0;
    right: 0;
    display: flex;
    justify-content: center;
    z-index: 5;
  }
  .iphone-frame {
    position: relative;
    background: #141821;
    box-shadow: 0 64px 140px rgba(15,23,42,0.22), 0 18px 42px rgba(15,23,42,0.10), 0 0 0 2.5px rgba(255,255,255,0.72);
  }
  .iphone-screen {
    width: 100%;
    height: 100%;
    overflow: hidden;
    background: #fff;
  }
  .iphone-screen img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    object-position: top center;
    display: block;
  }
  .widget-showcase {
    position: absolute;
    z-index: 25;
    left: 50%;
    bottom: 84px;
    transform: translateX(-50%);
    width: 920px;
    border-radius: 56px;
    overflow: hidden;
    background: #FFFFFF;
    box-shadow: 0 38px 96px rgba(15, 23, 42, 0.28), 0 10px 28px rgba(15, 23, 42, 0.12), 0 0 0 2px rgba(255,255,255,0.95);
  }
  .widget-showcase img {
    width: 100%;
    height: auto;
    display: block;
  }
</style>
</head>
<body>
  <div class="canvas">
    <div class="header">
      <h1>${titleHtml}</h1>
    </div>
    ${visualSection}
  </div>
</body>
</html>`;
}

const triptychHtml = path.join(tmpHtmlDir, 'triptych.html');
const triptychPng = path.join(tmpHtmlDir, 'triptych_full.png');
fs.writeFileSync(triptychHtml, buildTriptychHtml(config.triptych), 'utf8');
execFileSync(CHROME, [
  '--headless=new',
  '--disable-gpu',
  '--hide-scrollbars',
  '--force-device-scale-factor=1',
  `--window-size=${TRIPTYCH_WIDTH},${HEIGHT}`,
  `--screenshot=${triptychPng}`,
  `file://${triptychHtml}`,
], { stdio: 'pipe' });

const s1 = path.join(outDir, `${config.triptych.slide1.id}.png`);
const s2 = path.join(outDir, `${config.triptych.slide2.id}.png`);
const s3 = path.join(outDir, `${config.triptych.slide3.id}.png`);
execFileSync('python3', ['-c', `
from PIL import Image
im = Image.open(${JSON.stringify(triptychPng)})
im.crop((0, 0, ${WIDTH}, ${HEIGHT})).save(${JSON.stringify(s1)})
im.crop((${WIDTH}, 0, ${WIDTH * 2}, ${HEIGHT})).save(${JSON.stringify(s2)})
im.crop((${WIDTH * 2}, 0, ${WIDTH * 3}, ${HEIGHT})).save(${JSON.stringify(s3)})
im.resize((1980, 1434), Image.LANCZOS).save('/tmp/lifelify_aso/triptych_preview_${locale}.png')
`]);
console.log(`Rendered ${s1}`);
console.log(`Rendered ${s2}`);
console.log(`Rendered ${s3}`);

for (const oldName of ['01-review-calendar.png', '02-today-all-in-one.png', '03-lockscreen-calendar.png', '03-today-and-lockscreen.png', '08-future-letter.png']) {
  const p = path.join(outDir, oldName);
  if (fs.existsSync(p)) fs.unlinkSync(p);
}

for (const slide of config.singles) {
  const htmlPath = path.join(tmpHtmlDir, `${slide.id}.html`);
  const outPath = path.join(outDir, `${slide.id}.png`);
  fs.writeFileSync(htmlPath, buildSingleHtml(slide), 'utf8');
  execFileSync(CHROME, [
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--force-device-scale-factor=1',
    `--window-size=${WIDTH},${HEIGHT}`,
    `--screenshot=${outPath}`,
    `file://${htmlPath}`,
  ], { stdio: 'pipe' });
  console.log(`Rendered ${outPath}`);
}
