import { chromium } from 'playwright';
const b = await chromium.launch();
async function run(label, blockWs){
  const pg = await b.newPage({viewport:{width:390, height:1200}});
  const errs = [];
  pg.on('pageerror', e => errs.push('PAGEERROR ' + e.message));
  if (blockWs) await pg.routeWebSocket(/bitget/, ws => ws.close());
  await pg.goto('https://rupanidakshu123-max.github.io/market-desk/?t=' + Date.now(), {waitUntil:'domcontentloaded'});
  const snap = async t => console.log(label, t, JSON.stringify(await pg.evaluate(() => ({
    version: document.querySelector('.bar .chip')?.textContent,
    status: document.getElementById('bgStatus')?.textContent,
    btc: document.getElementById('card-BTC')?.querySelector('[data-r="px"]')?.textContent,
    strip: document.getElementById('bgStrip')?.innerText.replace(/\n/g, ' ').slice(0, 120),
    matrix: document.getElementById('mxBody')?.innerText.replace(/\n/g, ' | ').slice(0, 200),
    newsUpdated: document.getElementById('newsUpdated')?.textContent,
    news: [...document.querySelectorAll('#newsW li')].slice(0, 8).map(li => li.innerText.replace(/\n/g, ' — ').slice(0, 90)), sources: [...new Set([...document.querySelectorAll('#newsW li .muted')].map(d => d.textContent.split(' · ')[0]))]
  }))));
  await pg.waitForTimeout(9000); await snap('T+9s');
  await pg.waitForTimeout(8000); await snap('T+17s');
  await pg.click('#chatOpen'); await pg.waitForTimeout(300);
  console.log(label, 'CHAT', (await pg.innerText('#msgs')).slice(0, 120).replace(/\n/g, ' '));
  console.log(label, 'ERRORS', JSON.stringify(errs.slice(0, 10)));
  await pg.close();
}
await run('NORMAL', false);
await run('WS-BLOCKED', true);
await b.close();
