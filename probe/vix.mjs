import { chromium } from 'playwright';
const b = await chromium.launch(); const pg = await b.newPage();
await pg.goto('https://rupanidakshu123-max.github.io/market-desk/probe/vix.html'); await pg.waitForTimeout(12000);
for (const f of pg.frames()) { if (f === pg.mainFrame()) continue; try { const t = (await f.innerText('body')).replace(/\s+/g, ' ').slice(0, 120); const sym = decodeURIComponent((f.url().match(/symbol%22%3A%22([^%]+%3A[^%]+)/) || f.url().match(/"symbol":"([^"]+)"/) || [,'?'])[1]); console.log('VIXTEST', f.url().slice(0, 160), '|', t); } catch (e) {} }
await b.close();
