// 번체 중국어(대만·홍콩) 페이지 자동 생성
// - 간체 원본(zh/index.html, src/zh/pages/**)을 OpenCC(대만 표현 포함)로 바꿔
//   zh-tw/index.html, src/zh-tw/pages/** 를 만듭니다. (직접 고치지 말고 간체 원본을 고치세요)
// - 모든 언어 첫 화면의 hreflang 목록도 함께 맞춥니다.
// build.ps1 이 매번 먼저 실행합니다.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';

const require = createRequire(import.meta.url);
const OpenCC = require('opencc-js');
const toTw = OpenCC.Converter({ from: 'cn', to: 'twp' });

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const site = 'https://iroom-admin.com';

// 변환 후 손볼 부분: 주소, 언어 표시, 글꼴
const fix = (s) => s
  .replace(/(["'(=])\/zh\//g, '$1/zh-tw/')
  .replace(/https:\/\/iroom-admin\.com\/zh\//g, `${site}/zh-tw/`)
  .replace(/lang="zh-CN"/g, 'lang="zh-TW"')
  .replace(/zh_CN/g, 'zh_TW')
  .replace(/Noto\+Serif\+SC/g, 'Noto+Serif+TC');

// 1) 본문 조각
const srcDir = path.join(root, 'src', 'zh', 'pages');
const outDir = path.join(root, 'src', 'zh-tw', 'pages');
fs.rmSync(outDir, { recursive: true, force: true });
const walk = (dir) => fs.readdirSync(dir, { withFileTypes: true }).flatMap((e) => e.isDirectory() ? walk(path.join(dir, e.name)) : [path.join(dir, e.name)]);
let n = 0;
for (const f of walk(srcDir).filter((f) => f.endsWith('.html'))) {
  const out = path.join(outDir, path.relative(srcDir, f));
  fs.mkdirSync(path.dirname(out), { recursive: true });
  fs.writeFileSync(out, fix(toTw(fs.readFileSync(f, 'utf8'))));
  n++;
}

// 2) 첫 화면
let home = fix(toTw(fs.readFileSync(path.join(root, 'zh', 'index.html'), 'utf8')));
home = home.replace(/<link rel="canonical" href="[^"]*" \/>/, `<link rel="canonical" href="${site}/zh-tw/" />`);
fs.mkdirSync(path.join(root, 'zh-tw'), { recursive: true });
fs.writeFileSync(path.join(root, 'zh-tw', 'index.html'), home);

// 3) 모든 첫 화면의 hreflang 목록
const alts = [['ko', '/'], ['en', '/en/'], ['zh-CN', '/zh/'], ['zh-TW', '/zh-tw/'], ['ja', '/ja/'], ['x-default', '/en/']]
  .map(([l, p]) => `  <link rel="alternate" hreflang="${l}" href="${site}${p}" />`).join('\n');
for (const d of ['', 'en', 'zh', 'zh-tw', 'ja']) {
  const f = path.join(root, d, 'index.html');
  const h = fs.readFileSync(f, 'utf8');
  const eol = h.includes('\r\n') ? '\r\n' : '\n'; // Windows(CRLF) 체크아웃에서도 맞도록
  const out = h.replace(/(  <link rel="alternate" hreflang="[^"]+" href="[^"]+" \/>\r?\n)+/, alts.replace(/\n/g, eol) + eol);
  if (out !== h) fs.writeFileSync(f, out);
}
console.log(`zh-tw: ${n} pages + index`);
