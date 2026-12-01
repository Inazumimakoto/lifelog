import fs from 'node:fs';
import path from 'node:path';

export function localeAssetDirectory(kind, locale) {
  const root = path.join('/tmp/lifelify_aso', kind);
  const localized = path.join(root, locale);
  // The original Japanese captures and crops were saved directly under each root.
  return locale === 'ja' && !fs.existsSync(localized) ? root : localized;
}

export function fontStack(locale) {
  const scriptFont = {
    ja: "'Hiragino Sans', 'Hiragino Kaku Gothic ProN'",
    ko: "'Apple SD Gothic Neo'",
    'zh-Hans': "'PingFang SC'",
    'zh-Hant': "'PingFang TC'",
    th: "'Thonburi', 'Sarabun'",
  }[locale];
  return [scriptFont, '-apple-system', 'BlinkMacSystemFont', 'sans-serif'].filter(Boolean).join(', ');
}

export function toDataUri(filePath) {
  if (!fs.statSync(filePath, { throwIfNoEntry: false })?.isFile()) {
    throw new Error(`Missing render asset: ${filePath}`);
  }
  const mime = /\.jpe?g$/i.test(filePath) ? 'image/jpeg' : 'image/png';
  return `data:${mime};base64,${fs.readFileSync(filePath).toString('base64')}`;
}
