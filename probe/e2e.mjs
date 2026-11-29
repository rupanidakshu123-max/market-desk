import { chromium } from 'playwright';
const b = await chromium.launch();
const pg = await b.newPage({viewport:{width:1280, height:900}});
const errs = []; pg.on('pageerror', e => errs.push('PAGEERROR ' + e.message));
await pg.goto('https://rupanidakshu123-max.github.io/market-desk/?t=' + Date.now(), {waitUntil:'domcontentloaded'});
await pg.waitForTimeout(45000);
const r = await pg.evaluate(() => ({
  version: document.querySelector('.footmeta')?.textContent.slice(0, 40),
  status: document.getElementById('bgStatus')?.textContent,
  priced: Object.values(window.__md.M).filter(m => m.tick).length,
  hmInfo: document.getElementById('hmInfo')?.textContent,
  liqNote: document.getElementById('liqNote')?.textContent,
  liqCards: document.getElementById('liqCards')?.innerText.replace(/\n/g, ' | ').slice(0, 700),
  liqRows: document.querySelectorAll('#liqBody tr').length,
  liqTop: [...document.querySelectorAll('#liqBody tr')].slice(0, 4).map(tr => tr.innerText.replace(/\s+/g, ' ')),
  detailTitle: document.getElementById('bgTitle')?.textContent
}));
console.log('E2E', JSON.stringify(r));
for (const s of ['ETHUSDT','SOXLUSDT']) { await pg.click(`#hmTabs button[data-s="${s}"]`); await pg.waitForTimeout(2500); console.log('E2E HM', s, await pg.innerText('#hmInfo')); }
await pg.click('#hmTabs button[data-s="BTCUSDT"]'); await pg.waitForTimeout(1500);
await pg.screenshot({path:'top.png'});
await (await pg.$('#liquidity')).screenshot({path:'hm.png'});
await (await pg.$('#liqs')).screenshot({path:'lq.png'});
const m = await b.newPage({viewport:{width:390, height:900}}); await m.goto('https://rupanidakshu123-max.github.io/market-desk/?t=' + Date.now()); await m.waitForTimeout(20000); await m.screenshot({path:'mobile.png'});
console.log('E2E ERRORS', JSON.stringify(errs.slice(0, 10)));
await b.close();
