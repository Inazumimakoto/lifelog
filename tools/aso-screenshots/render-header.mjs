#!/usr/bin/env node
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fontStack, localeAssetDirectory, toDataUri } from './render-assets.mjs';

const CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';
const args = process.argv.slice(2);
const locale = args[0] || 'ja';
const outDir = args[1] || path.resolve(process.cwd(), `docs/app-store-screenshots/${locale}`);
const partsDir = args[2] || localeAssetDirectory('ui_parts', locale);
const photosDir = '/tmp/lifelify_aso/diary_photos';
const tmpHtmlDir = path.join('/tmp/lifelify_aso/html', locale);

fs.mkdirSync(outDir, { recursive: true });
fs.mkdirSync(tmpHtmlDir, { recursive: true });

const iconDataUri = toDataUri(path.resolve(process.cwd(), 'lifelog/Assets.xcassets/AppIcon.appiconset/lifelify_final_icon.png'));
const photoUri = (n) => toDataUri(path.join(photosDir, `photo_${String(n).padStart(2, '0')}.jpg`));
const partUri = (name) => toDataUri(path.join(partsDir, name));

const COPY = {
  ja: {
    bubbles: ['日記どこだっけ？', '予定は別アプリ…', '買い物メモどこ？', 'ToDoどこだっけ？'],
    apps: { diary: '日記', calendar: '予定', todo: 'ToDo', habit: '習慣', shopping: '買い物', memo: 'メモ' },
    badge: 'これ1つに集約',
    bubbleFont: 35,
  },
  'en-US': {
    bubbles: ["Where's my diary?", 'Events elsewhere…', 'Shopping list app?', 'Forgot my ToDo'],
    apps: { diary: 'Diary', calendar: 'Events', todo: 'ToDo', habit: 'Habits', shopping: 'Shop', memo: 'Notes' },
    badge: 'All in one app',
    bubbleFont: 30,
  },
  ko: {
    bubbles: ['일기 앱 어디 있지?', '일정은 다른 앱에…', '장보기 메모 어디야?', '할 일 앱 깜빡했다'],
    apps: { diary: '일기', calendar: '일정', todo: '할일', habit: '습관', shopping: '장보기', memo: '메모' },
    badge: '하나로 통합',
    bubbleFont: 33,
  },
  'zh-Hans': {
    bubbles: ['日记放哪个应用了？', '日程在另一个软件…', '购物清单写哪了？', '忘了打开待办软件'],
    apps: { diary: '日记', calendar: '日程', todo: '待办', habit: '习惯', shopping: '购物', memo: '备忘' },
    badge: '合而为一',
    bubbleFont: 33,
  },
  'zh-Hant': {
    bubbles: ['日記放哪個 App 了？', '行程在別的軟體…', '購物清單寫哪裡了？', '忘了打開待辦 App'],
    apps: { diary: '日記', calendar: '行程', todo: '待辦', habit: '習慣', shopping: '購物', memo: '備忘' },
    badge: '合而為一',
    bubbleFont: 33,
  },
  'de-DE': {
    bubbles: ['Wo ist mein Tagebuch?', 'Wo steht der Termin?', 'Wo ist der Zettel?', 'Was war zu tun?'],
    apps: { diary: 'Tagebuch', calendar: 'Termine', todo: 'Aufgaben', habit: 'Routinen', shopping: 'Einkauf', memo: 'Notizen' },
    badge: 'Alles in einer App',
    bubbleFont: 29,
  },
  'fr-FR': {
    bubbles: ['Où est mon journal ?', 'Mon rendez-vous ?', 'Et ma liste ?', 'Que devais-je faire ?'],
    apps: { diary: 'Journal', calendar: 'Agenda', todo: 'Tâches', habit: 'Habitudes', shopping: 'Courses', memo: 'Notes' },
    badge: 'Une seule appli',
    bubbleFont: 30,
  },
  'es-ES': {
    bubbles: ['¿Dónde está mi diario?', '¿Cuándo era la cita?', '¿Y la lista?', '¿Qué tenía que hacer?'],
    apps: { diary: 'Diario', calendar: 'Agenda', todo: 'Tareas', habit: 'Hábitos', shopping: 'Compra', memo: 'Notas' },
    badge: 'En una sola app',
    bubbleFont: 29,
  },
  'pt-BR': {
    bubbles: ['Cadê meu diário?', 'Que dia é a consulta?', 'E a lista de compras?', 'O que falta fazer?'],
    apps: { diary: 'Diário', calendar: 'Agenda', todo: 'Tarefas', habit: 'Hábitos', shopping: 'Compras', memo: 'Notas' },
    badge: 'Tudo num só app',
    bubbleFont: 29,
  },
  th: {
    bubbles: ['ไดอารี่อยู่ไหนนะ', 'นัดไว้วันไหนนะ', 'จะซื้ออะไรบ้างนะ', 'ลืมทำอะไรหรือเปล่า'],
    apps: { diary: 'ไดอารี่', calendar: 'ปฏิทิน', todo: 'งาน', habit: 'นิสัย', shopping: 'ซื้อของ', memo: 'โน้ต' },
    badge: 'รวมในแอปเดียว',
    bubbleFont: 34,
  },
  it: {
    bubbles: ['Dov’è il diario?', 'Quando era la visita?', 'E la lista della spesa?', 'Cosa dovevo fare?'],
    apps: { diary: 'Diario', calendar: 'Agenda', todo: 'Attività', habit: 'Abitudini', shopping: 'Spesa', memo: 'Note' },
    badge: 'Tutto in un’app',
    bubbleFont: 29,
  },
  vi: {
    bubbles: ['Nhật ký ở đâu nhỉ?', 'Lịch hẹn ngày nào?', 'Cần mua gì nhỉ?', 'Còn việc gì nhỉ?'],
    apps: { diary: 'Nhật ký', calendar: 'Lịch', todo: 'Việc cần làm', habit: 'Thói quen', shopping: 'Mua sắm', memo: 'Ghi chú' },
    badge: 'Trong một ứng dụng',
    bubbleFont: 29,
  },
  id: {
    bubbles: ['Mana jurnalku?', 'Kapan janjinya?', 'Mau beli apa, ya?', 'Apa lagi tugasku?'],
    apps: { diary: 'Jurnal', calendar: 'Jadwal', todo: 'Tugas', habit: 'Kebiasaan', shopping: 'Belanja', memo: 'Catatan' },
    badge: 'Dalam satu aplikasi',
    bubbleFont: 30,
  },
};

const APP_ICONS = {
  diary: {
    cls: 't-diary',
    svg: '<svg viewBox="0 0 24 24" stroke="currentColor"><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>',
  },
  calendar: {
    cls: 't-cal',
    svg: '<svg viewBox="0 0 24 24" stroke="currentColor"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>',
  },
  todo: {
    cls: 't-todo',
    svg: '<svg viewBox="0 0 24 24" stroke="currentColor"><polyline points="9 11 12 14 22 4"/><path d="M21 12v7a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h11"/></svg>',
  },
  habit: {
    cls: 't-habit',
    svg: '<svg viewBox="0 0 24 24" stroke="currentColor"><rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/></svg>',
  },
  shopping: {
    cls: 't-shop',
    svg: '<svg viewBox="0 0 24 24" stroke="currentColor"><circle cx="9" cy="21" r="1"/><circle cx="20" cy="21" r="1"/><path d="M1 1h4l2.68 13.39a2 2 0 0 0 2 1.61h9.72a2 2 0 0 0 2-1.61L23 6H6"/></svg>',
  },
  memo: {
    cls: 't-memo',
    svg: '<svg viewBox="0 0 24 24" stroke="currentColor"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>',
  },
};

function buildHeaderHtml(width, height, safeW, safeH, scale) {
  const c = COPY[locale];
  if (!c) throw new Error(`No header copy for ${locale}`);
  const bubblesHtml = c.bubbles
    .map((b, i) => `<div class="bubble b-${i + 1}">${b}</div>`)
    .join('');
  const appsHtml = Object.entries(c.apps)
    .map(([key, label], i) => {
      const def = APP_ICONS[key];
      return `
        <div class="mini-app a-${i + 1}">
          <div class="mini-tile ${def.cls}">${def.svg}</div>
          <span class="mini-label">${label}</span>
        </div>`;
    })
    .join('');

  // Center coordinates for safe area
  const safeLeft = Math.round((width - safeW) / 2);
  const safeTop = Math.round((height - safeH) / 2);

  return `<!DOCTYPE html>
<html lang="${locale}">
<head>
<meta charset="utf-8" />
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    width: ${width}px;
    height: ${height}px;
    overflow: hidden;
    font-family: ${fontStack(locale)};
    -webkit-font-smoothing: antialiased;
  }
  .canvas {
    position: relative;
    width: ${width}px;
    height: ${height}px;
    background:
      radial-gradient(circle at 22% 24%, rgba(59, 130, 246, 0.18), transparent 42%),
      radial-gradient(circle at 78% 28%, rgba(99, 102, 241, 0.17), transparent 42%),
      radial-gradient(circle at 50% 82%, rgba(14, 165, 233, 0.14), transparent 45%),
      radial-gradient(circle at 12% 84%, rgba(16, 185, 129, 0.12), transparent 36%),
      linear-gradient(135deg, #F6FAFF 0%, #EAF3FF 48%, #F1F5FF 100%);
    overflow: hidden;
  }

  /* Auxiliary Art Area: soft real app UI elements & photos framing left/right wings */
  .aux-card {
    position: absolute;
    background: #FFFFFF;
    border-radius: 34px;
    box-shadow: 0 28px 72px rgba(15, 23, 42, 0.11), 0 6px 18px rgba(15, 23, 42, 0.05);
    border: 2px solid rgba(255, 255, 255, 0.94);
    overflow: hidden;
    opacity: 0.90;
    z-index: 2;
  }
  .aux-card img {
    width: 100%;
    height: auto;
    display: block;
  }
  .aux-photo {
    position: absolute;
    background: #FFFFFF;
    padding: 14px;
    border-radius: 36px;
    box-shadow: 0 28px 70px rgba(15, 23, 42, 0.12);
    overflow: hidden;
    opacity: 0.92;
    z-index: 3;
  }
  .aux-photo img {
    width: 100%;
    height: 100%;
    object-fit: cover;
    border-radius: 24px;
    display: block;
  }

  /* Seamless full-canvas radial glow around center (zero rectangular edge!) */
  .center-glow {
    position: absolute;
    inset: 0;
    background: radial-gradient(ellipse 38% 48% at 50% 50%, rgba(255, 255, 255, 0.78) 0%, rgba(248, 251, 255, 0.35) 55%, rgba(248, 251, 255, 0) 100%);
    z-index: 6;
    pointer-events: none;
  }

  /* Strict Apple Art Safe Area container */
  .safe-stage {
    position: absolute;
    left: ${safeLeft}px;
    top: ${safeTop}px;
    width: ${safeW}px;
    height: ${safeH}px;
    display: flex;
    align-items: center;
    justify-content: center;
    z-index: 10;
  }

  .hero-unit {
    display: flex;
    align-items: center;
    justify-content: center;
    gap: 48px;
    transform: scale(${scale});
    transform-origin: center center;
  }

  /* Left side: Option 3 bubbles stacked cleanly over Option 1 scattered 6 app tiles */
  .left-cluster {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 28px;
    width: 820px;
  }

  .bubble-cloud {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 14px 18px;
    width: 820px;
  }
  .bubble {
    background: #FFFFFF;
    border: 2.5px solid #D7E3F7;
    border-radius: 999px;
    padding: 13px 28px;
    font-size: ${c.bubbleFont || 35}px;
    font-weight: 800;
    color: #334155;
    letter-spacing: -0.015em;
    box-shadow: 0 10px 26px rgba(15, 23, 42, 0.07);
    white-space: nowrap;
  }
  .bubble.b-1 { transform: rotate(-1.8deg); }
  .bubble.b-2 { transform: rotate(1.5deg); }
  .bubble.b-3 { transform: rotate(1.3deg); }
  .bubble.b-4 { transform: rotate(-1.6deg); }

  .scatter-grid {
    display: grid;
    grid-template-columns: repeat(3, 1fr);
    gap: 24px 44px;
  }
  .mini-app {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 9px;
  }
  .mini-app.a-1 { transform: rotate(-5deg); }
  .mini-app.a-2 { transform: rotate(3deg) translateY(-6px); }
  .mini-app.a-3 { transform: rotate(-3deg); }
  .mini-app.a-4 { transform: rotate(3.5deg); }
  .mini-app.a-5 { transform: rotate(-3.5deg) translateY(6px); }
  .mini-app.a-6 { transform: rotate(4.5deg); }

  .mini-tile {
    width: 132px;
    height: 132px;
    border-radius: 34px;
    display: flex;
    align-items: center;
    justify-content: center;
    box-shadow: 0 14px 32px rgba(15, 23, 42, 0.11);
    border: 2.5px solid rgba(255, 255, 255, 0.9);
  }
  .mini-tile svg {
    width: 64px;
    height: 64px;
    stroke-width: 2.1;
    fill: none;
    stroke-linecap: round;
    stroke-linejoin: round;
  }
  .mini-label {
    font-size: 30px;
    font-weight: 800;
    color: #1E293B;
    white-space: nowrap;
  }
  .t-diary { background: #FFF1F2; color: #E11D48; }
  .t-cal { background: #EFF6FF; color: #2563EB; }
  .t-todo { background: #F0FDF4; color: #16A34A; }
  .t-habit { background: #ECFDF5; color: #059669; }
  .t-shop { background: #FFF7ED; color: #EA580C; }
  .t-memo { background: #FEFCE8; color: #CA8A04; }

  /* Center arrow */
  .arrow-flow {
    display: flex;
    align-items: center;
    justify-content: center;
    width: 124px;
    height: 124px;
    border-radius: 999px;
    background: linear-gradient(135deg, #2563EB 0%, #3B82F6 100%);
    color: #FFFFFF;
    box-shadow: 0 18px 42px rgba(37, 99, 235, 0.30);
    flex-shrink: 0;
  }
  .arrow-flow svg {
    width: 64px;
    height: 64px;
    stroke-width: 2.8;
    fill: none;
    stroke-linecap: round;
    stroke-linejoin: round;
  }

  /* Right target card: lifelify */
  .target-col {
    display: flex;
    flex-direction: column;
    align-items: center;
    justify-content: center;
    background: #FFFFFF;
    border: 4px solid rgba(37, 99, 235, 0.24);
    border-radius: 64px;
    padding: 46px 60px 40px;
    box-shadow: 0 34px 80px rgba(37, 99, 235, 0.18), 0 10px 26px rgba(15, 23, 42, 0.08);
    flex-shrink: 0;
  }
  .lifelify-icon {
    width: 256px;
    height: 256px;
    border-radius: 60px;
    box-shadow: 0 22px 54px rgba(37, 99, 235, 0.24), 0 0 0 2px rgba(15, 23, 42, 0.05);
    object-fit: cover;
    display: block;
    background: #FFFFFF;
  }
  .lifelify-name {
    font-size: 62px;
    font-weight: 800;
    color: #0B1220;
    margin-top: 22px;
    letter-spacing: -0.03em;
    line-height: 1.05;
  }
  .lifelify-pill {
    margin-top: 18px;
    background: #EFF6FF;
    color: #1D4ED8;
    font-size: 30px;
    font-weight: 800;
    padding: 10px 28px;
    border-radius: 999px;
    white-space: nowrap;
  }
</style>
</head>
<body>
  <div class="canvas">
    <!-- Left Auxiliary Wing (visible on wide iPad/Mac crops, softly framing iPhone center) -->
    <div class="aux-card" style="left: -40px; top: ${Math.round(height * 0.06)}px; width: ${Math.round(width * 0.17)}px; transform: rotate(-5deg);">
      <img src="${partUri('card-today-events.png')}" />
    </div>
    <div class="aux-photo" style="left: ${Math.round(width * 0.145)}px; top: ${Math.round(height * 0.09)}px; width: ${Math.round(width * 0.085)}px; height: ${Math.round(width * 0.102)}px; transform: rotate(6deg);">
      <img src="${photoUri(1)}" />
    </div>
    <div class="aux-card" style="left: 48px; top: ${Math.round(height * 0.42)}px; width: ${Math.round(width * 0.185)}px; transform: rotate(3.2deg);">
      <img src="${partUri('card-grass.png')}" />
    </div>
    <div class="aux-card" style="left: ${Math.round(width * 0.02)}px; bottom: ${Math.round(height * 0.04)}px; width: ${Math.round(width * 0.17)}px; transform: rotate(-3.5deg);">
      <img src="${partUri('card-shopping.png')}" />
    </div>
    <div class="aux-card" style="left: ${Math.round(width * 0.19)}px; bottom: ${Math.round(height * 0.05)}px; width: ${Math.round(width * 0.095)}px; transform: rotate(4deg);">
      <img src="${partUri('card-steps.png')}" />
    </div>

    <!-- Right Auxiliary Wing -->
    <div class="aux-card" style="right: -30px; top: ${Math.round(height * 0.06)}px; width: ${Math.round(width * 0.175)}px; transform: rotate(4.5deg);">
      <img src="${partUri('card-cal-strip.png')}" />
    </div>
    <div class="aux-card" style="right: ${Math.round(width * 0.07)}px; top: ${Math.round(height * 0.30)}px; width: ${Math.round(width * 0.165)}px; transform: rotate(-3.5deg);">
      <img src="${partUri('card-map.png')}" />
    </div>
    <div class="aux-photo" style="right: ${Math.round(width * 0.18)}px; top: ${Math.round(height * 0.09)}px; width: ${Math.round(width * 0.085)}px; height: ${Math.round(width * 0.102)}px; transform: rotate(-6deg);">
      <img src="${photoUri(11)}" />
    </div>
    <div class="aux-card" style="right: -20px; bottom: ${Math.round(height * 0.04)}px; width: ${Math.round(width * 0.17)}px; transform: rotate(3.2deg);">
      <img src="${partUri('card-sleep-chart.png')}" />
    </div>
    <div class="aux-card" style="right: ${Math.round(width * 0.165)}px; bottom: ${Math.round(height * 0.07)}px; width: ${Math.round(width * 0.135)}px; transform: rotate(-3deg);">
      <img src="${partUri('card-habit-walk.png')}" />
    </div>

    <!-- Clean glow behind central Art Safe Area -->
    <div class="center-glow"></div>

    <!-- Official Apple Art Safe Area -->
    <div class="safe-stage">
      <div class="hero-unit">
        <div class="left-cluster">
          <div class="bubble-cloud">
            ${bubblesHtml}
          </div>
          <div class="scatter-grid">
            ${appsHtml}
          </div>
        </div>
        <div class="arrow-flow">
          <svg viewBox="0 0 24 24" stroke="currentColor"><line x1="4" y1="12" x2="20" y2="12"/><polyline points="14 6 20 12 14 18"/></svg>
        </div>
        <div class="target-col">
          <img class="lifelify-icon" src="${iconDataUri}" />
          <div class="lifelify-name">lifelify</div>
          <div class="lifelify-pill">${c.badge}</div>
        </div>
      </div>
    </div>
  </div>
</body>
</html>`;
}

function renderVariant(name, width, height, safeW, safeH, scale) {
  const htmlPath = path.join(tmpHtmlDir, `${name}.html`);
  const rawPng = path.join(tmpHtmlDir, `${name}_raw.png`);
  const finalPng = path.join(outDir, `${name}.png`);
  fs.writeFileSync(htmlPath, buildHeaderHtml(width, height, safeW, safeH, scale), 'utf8');
  execFileSync(CHROME, [
    '--headless=new',
    '--disable-gpu',
    '--hide-scrollbars',
    '--force-device-scale-factor=1',
    `--window-size=${width},${height}`,
    `--screenshot=${rawPng}`,
    `file://${htmlPath}`,
  ], { stdio: 'pipe' });

  // Strip alpha channel (Apple App Store Connect strictly forbids alpha channels in Creative Assets)
  execFileSync('python3', ['-c', `
from PIL import Image
im = Image.open(${JSON.stringify(rawPng)}).convert('RGB')
assert im.size == (${width}, ${height}), f'Unexpected size: {im.size}'
im.save(${JSON.stringify(finalPng)}, 'PNG', optimize=True)
`]);
  console.log(`Rendered ${finalPng} (${width}x${height}, RGB no-alpha)`);
  return finalPng;
}

// 1. Dedicated Product Page Header (21:9, 3840x1646, Art Safe Area 1646x661)
const header21x9 = renderVariant('header-product-page-21x9', 3840, 1646, 1646, 661, 1.03);

// 2. Universal Creative Asset (16:9, 5244x2950, Art Safe Area 1402x962)
const universal16x9 = renderVariant('header-universal-16x9', 5244, 2950, 1402, 962, 0.94);

// 3. Build an iPhone App Store Product Page mockup + Safe Area overview preview sheet
const previewHtml = path.join(tmpHtmlDir, 'header-preview-sheet.html');
const header21x9Uri = toDataUri(header21x9);
fs.writeFileSync(previewHtml, `<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="utf-8" />
<style>
  * { box-sizing: border-box; margin: 0; padding: 0; }
  html, body {
    width: 1440px;
    height: 1120px;
    background: #0F172A;
    font-family: -apple-system, 'Hiragino Sans', sans-serif;
    color: #F8FAFC;
    padding: 36px 40px;
  }
  .label {
    font-size: 16px;
    font-weight: 700;
    color: #94A3B8;
    margin-bottom: 12px;
    letter-spacing: 0.02em;
  }
  .label strong { color: #F8FAFC; }
  .full-banner {
    position: relative;
    width: 1360px;
    height: 583px;
    border-radius: 20px;
    overflow: hidden;
    box-shadow: 0 24px 60px rgba(0,0,0,0.45);
    margin-bottom: 34px;
  }
  .full-banner img {
    width: 100%;
    height: 100%;
    display: block;
  }
  .safe-outline {
    position: absolute;
    left: ${Math.round(1360 * (1097 / 3840))}px;
    top: ${Math.round(583 * (493 / 1646))}px;
    width: ${Math.round(1360 * (1646 / 3840))}px;
    height: ${Math.round(583 * (661 / 1646))}px;
    border: 2.5px dashed rgba(37, 99, 235, 0.72);
    border-radius: 12px;
    pointer-events: none;
  }
  .safe-tag {
    position: absolute;
    top: -26px;
    left: 0;
    background: #2563EB;
    color: #fff;
    font-size: 12px;
    font-weight: 700;
    padding: 3px 10px;
    border-radius: 999px;
  }

  .bottom-row {
    display: flex;
    align-items: flex-start;
    gap: 44px;
  }
  /* Simulated iPhone App Store Product Page Header Crop */
  .phone-mock {
    width: 410px;
    height: 410px;
    border-radius: 44px;
    background: #FFFFFF;
    overflow: hidden;
    box-shadow: 0 28px 70px rgba(0,0,0,0.5);
    border: 6px solid #1E293B;
    position: relative;
    flex-shrink: 0;
  }
  .phone-header-crop {
    position: relative;
    width: 100%;
    height: 236px;
    overflow: hidden;
    background: #EEF5FF;
  }
  .phone-header-crop img {
    position: absolute;
    height: 365px;
    width: auto;
    left: 50%;
    top: 52%;
    transform: translate(-50%, -50%);
  }
  .ios-status {
    position: absolute;
    top: 10px;
    left: 24px;
    right: 24px;
    display: flex;
    justify-content: space-between;
    font-size: 13px;
    font-weight: 700;
    color: #0F172A;
    z-index: 4;
  }
  .ios-back {
    position: absolute;
    top: 38px;
    left: 16px;
    width: 30px;
    height: 30px;
    border-radius: 50%;
    background: rgba(255,255,255,0.85);
    display: flex;
    align-items: center;
    justify-content: center;
    color: #0F172A;
    font-weight: 800;
    font-size: 15px;
    z-index: 4;
    box-shadow: 0 2px 8px rgba(0,0,0,0.12);
  }
  .app-meta {
    display: flex;
    align-items: center;
    gap: 14px;
    padding: 16px 20px 14px;
    background: #FFFFFF;
  }
  .app-meta img {
    width: 72px;
    height: 72px;
    border-radius: 17px;
    box-shadow: 0 4px 12px rgba(0,0,0,0.12);
    flex-shrink: 0;
  }
  .app-info { flex: 1; min-width: 0; }
  .app-info h2 { font-size: 16px; font-weight: 800; color: #0F172A; line-height: 1.25; }
  .app-info p { font-size: 12px; color: #64748B; margin-top: 3px; }
  .get-btn {
    display: inline-block;
    margin-top: 8px;
    background: #007AFF;
    color: #FFFFFF;
    font-size: 13px;
    font-weight: 800;
    padding: 5px 18px;
    border-radius: 999px;
  }

  .notes {
    flex: 1;
    display: flex;
    flex-direction: column;
    gap: 14px;
    padding-top: 8px;
  }
  .note-card {
    background: #1E293B;
    border: 1px solid #334155;
    border-radius: 16px;
    padding: 18px 22px;
  }
  .note-card h3 { font-size: 15px; font-weight: 800; color: #F8FAFC; margin-bottom: 6px; }
  .note-card p { font-size: 13.5px; color: #CBD5E1; line-height: 1.55; }
</style>
</head>
<body>
  <div class="label"><strong>プロダクトページ ヘッダー（21:9 / 3840×1646px・透過なしPNG）</strong> — 点線内が Apple 公式セーフエリア（1646×661px）</div>
  <div class="full-banner">
    <img src="${header21x9Uri}" />
    <div class="safe-outline"><span class="safe-tag">Art Safe Area 1646×661</span></div>
  </div>

  <div class="bottom-row">
    <div>
      <div class="label"><strong>iPhone ダウンロードページ上部の表示イメージ</strong></div>
      <div class="phone-mock">
        <div class="phone-header-crop">
          <div class="ios-status"><span>9:41</span><span>5G 100%</span></div>
          <div class="ios-back">‹</div>
          <img src="${header21x9Uri}" />
        </div>
        <div class="app-meta">
          <img src="${iconDataUri}" />
          <div class="app-info">
            <h2>lifelify - 日記・予定・ToDo・習慣</h2>
            <p>複数のアプリは不要</p>
            <span class="get-btn">入手</span>
          </div>
        </div>
      </div>
    </div>
    <div class="notes">
      <div class="note-card">
        <h3>App Store Connect 仕様に完全準拠</h3>
        <p>プロダクトページ専用（21:9・3840×1646px）と、ヘッダー＋検索結果兼用ユニバーサル版（16:9・5244×2950px）の2種類を、透過チャンネルなし（RGB PNG）で出力しています。</p>
      </div>
      <div class="note-card">
        <h3>iPhone / iPad / Mac どれでも切れない設計</h3>
        <p>「日記どこだっけ？…」の吹き出し＋6アプリ→lifelify集約図解をすべて中央セーフエリア内に収め、左右の補助領域には実際のアプリUIパーツと写真を馴染ませています。</p>
      </div>
    </div>
  </div>
</body>
</html>`, 'utf8');

execFileSync(CHROME, [
  '--headless=new',
  '--disable-gpu',
  '--hide-scrollbars',
  '--force-device-scale-factor=1',
  '--window-size=1440,1120',
  '--screenshot=/tmp/lifelify_aso/header_preview_sheet_' + locale + '.png',
  `file://${previewHtml}`,
], { stdio: 'pipe' });
console.log(`Rendered /tmp/lifelify_aso/header_preview_sheet_${locale}.png`);
