// 실제 사이트 SEO 기술 점검 (매주 칼럼 작업 때 실행)
// 사용: node tools/seo-check.mjs [사이트주소]   → 결과를 표준출력에 마크다운으로 출력
// 문제가 있으면 종료 코드 1, 없으면 0. 경고(warn)는 종료 코드에 영향 없음.
const site = (process.argv[2] || 'https://iroom-admin.com').replace(/\/$/, '');
const errors = [];
const warns = [];
const err = (u, m) => errors.push(`${u.replace(site, '') || '/'} — ${m}`);
const warn = (u, m) => warns.push(`${u.replace(site, '') || '/'} — ${m}`);

const get = async (url, tries = 3) => {
  for (let i = 0; i < tries; i++) {
    try {
      const r = await fetch(url, { redirect: 'follow', headers: { 'User-Agent': 'iroom-seo-check' } });
      return { status: r.status, text: r.ok ? await r.text() : '', finalUrl: r.url };
    } catch (e) { if (i === tries - 1) return { status: 0, text: '', error: String(e) }; }
    await new Promise((r) => setTimeout(r, 800));
  }
};
const pool = async (items, n, fn) => {
  const out = []; let i = 0;
  await Promise.all(Array.from({ length: n }, async () => { while (i < items.length) { const k = i++; out[k] = await fn(items[k]); } }));
  return out;
};
const attr = (tag, name) => (tag.match(new RegExp(`${name}="([^"]*)"`)) || [])[1];
const decode = (s) => s.replace(/&amp;/g, '&').replace(/&quot;/g, '"').replace(/&#39;/g, "'").replace(/&lt;/g, '<').replace(/&gt;/g, '>');
// 화면 폭 기준 대략 길이: 한·중·일 글자는 2, 나머지 1
const width = (s) => [...s].reduce((n, c) => n + (/[ᄀ-ᇿ　-鿿가-힯＀-￯]/.test(c) ? 2 : 1), 0);

// 1) robots.txt
const robots = await get(`${site}/robots.txt`);
if (robots.status !== 200) err('/robots.txt', `HTTP ${robots.status}`);
else if (!/Sitemap:\s*\S+sitemap\.xml/i.test(robots.text)) err('/robots.txt', 'Sitemap 줄 없음');
if (/Disallow:\s*\/\s*$/m.test(robots.text)) err('/robots.txt', '사이트 전체 차단(Disallow: /)');

// 2) sitemap.xml
const sm = await get(`${site}/sitemap.xml`);
if (sm.status !== 200) { err('/sitemap.xml', `HTTP ${sm.status}`); }
const entries = [...sm.text.matchAll(/<url>([\s\S]*?)<\/url>/g)].map((m) => ({
  loc: (m[1].match(/<loc>([^<]+)<\/loc>/) || [])[1],
  alts: [...m[1].matchAll(/hreflang="([^"]+)" href="([^"]+)"/g)].map((a) => ({ lang: a[1], href: a[2] }))
}));
const urls = entries.map((e) => e.loc);
const urlSet = new Set(urls);

// 3) 각 페이지
const titles = new Map(); const descs = new Map();
const internalLinks = new Set();
const pages = await pool(entries, 8, async (e) => {
  const r = await get(e.loc);
  if (r.status !== 200) { err(e.loc, `HTTP ${r.status}`); return null; }
  const h = r.text;
  const head = h.slice(0, h.indexOf('</head>'));
  const title = decode((h.match(/<title>([^<]*)<\/title>/) || [])[1] || '').trim();
  const desc = decode(attr((head.match(/<meta name="description"[^>]*>/) || [''])[0], 'content') || '').trim();
  const canon = attr((head.match(/<link rel="canonical"[^>]*>/) || [''])[0], 'href');
  const lang = attr((h.match(/<html[^>]*>/) || [''])[0], 'lang');
  const robotsMeta = attr((head.match(/<meta name="robots"[^>]*>/) || [''])[0], 'content') || '';
  const h1s = (h.match(/<h1[\s>]/g) || []).length;
  const pageAlts = [...head.matchAll(/<link rel="alternate" hreflang="([^"]+)" href="([^"]+)"/g)].map((a) => ({ lang: a[1], href: a[2] }));

  if (!title) err(e.loc, 'title 없음'); else { const main = title.split(" | ")[0]; if (width(main) > 70) warn(e.loc, `title 본문이 길어 핵심 단어가 잘릴 수 있음 (${width(main)})`); titles.set(title, [...(titles.get(title) || []), e.loc]); }
  if (!desc) err(e.loc, 'meta description 없음'); else { if (width(desc) < 50) warn(e.loc, `description 이 짧음 (${width(desc)})`); if (width(desc) > 320) warn(e.loc, `description 이 김 (${width(desc)})`); descs.set(desc, [...(descs.get(desc) || []), e.loc]); }
  if (canon !== e.loc) err(e.loc, `canonical 불일치: ${canon}`);
  if (/noindex/i.test(robotsMeta)) err(e.loc, 'noindex 인데 사이트맵에 있음');
  if (h1s !== 1) warn(e.loc, `h1 이 ${h1s}개`);
  const self = pageAlts.find((a) => a.href === e.loc);
  if (!self) err(e.loc, 'hreflang 에 자기 자신이 없음');
  else if (self.lang.toLowerCase() !== (lang || '').toLowerCase()) err(e.loc, `html lang(${lang}) 과 hreflang(${self.lang}) 불일치`);
  if (!pageAlts.some((a) => a.lang === 'x-default')) warn(e.loc, 'x-default 없음');
  for (const a of pageAlts) if (!urlSet.has(a.href)) err(e.loc, `hreflang 대상이 사이트맵에 없음: ${a.href}`);
  for (const m of h.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g)) { try { JSON.parse(m[1]); } catch { err(e.loc, '구조화 데이터(JSON-LD) 문법 오류'); } }
  for (const m of h.matchAll(/<a [^>]*href="(\/[^"#?]*)/g)) internalLinks.add(m[1]);
  return { url: e.loc, alts: pageAlts };
});

// hreflang 상호 연결 (A→B 이면 B→A)
const altMap = new Map(pages.filter(Boolean).map((p) => [p.url, new Set(p.alts.map((a) => a.href))]));
for (const [u, set] of altMap) for (const t of set) if (altMap.has(t) && !altMap.get(t).has(u)) err(u, `hreflang 상호 연결 안 됨: ${t}`);
for (const [t, list] of titles) if (list.length > 1) warn(list[0], `같은 title 이 ${list.length}개 페이지에 있음: ${list.map((x) => x.replace(site, '')).join(', ')}`);
for (const [d, list] of descs) if (list.length > 1) warn(list[0], `같은 description 이 ${list.length}개 페이지에 있음`);

// 4) 깨진 내부 링크
const known = new Set(urls.map((u) => u.replace(site, '')));
const toCheck = [...internalLinks].filter((p) => !known.has(p) && !known.has(p.replace(/\/$/, '')) && !/\.(png|jpg|svg|webp|ico|css|js|xml|txt|webmanifest)$/.test(p));
const linkRes = await pool(toCheck, 8, async (p) => ({ p, r: await get(site + p, 2) }));
for (const { p, r } of linkRes) if (r.status !== 200) err(p, `깨진 내부 링크 (HTTP ${r.status})`);

// 결과
const now = new Date().toISOString().slice(0, 10);
console.log(`## 사이트 기술 점검 (${now})`);
console.log(`- 사이트맵 주소 ${urls.length}개, 확인한 내부 링크 ${internalLinks.size}개`);
console.log(`- 오류 ${errors.length}건, 경고 ${warns.length}건`);
if (errors.length) { console.log('\n### 오류 (고쳐야 함)'); errors.forEach((x) => console.log(`- ${x}`)); }
if (warns.length) { console.log('\n### 경고 (참고)'); warns.slice(0, 40).forEach((x) => console.log(`- ${x}`)); if (warns.length > 40) console.log(`- … 외 ${warns.length - 40}건`); }
process.exit(errors.length ? 1 : 0);
