import { chromium } from 'playwright';
const b = await chromium.launch();
async function run(label, blockWs){
  const pg = await b.newPage({viewport:{width:390, height:1200}});
  const errs = []; pg.on('pageerror', e => errs.push('PAGEERROR ' + e.message));
  if (blockWs) await pg.routeWebSocket(/bitget/, ws => ws.close());
  await pg.goto('https://rupanidakshu123-max.github.io/market-desk/?t=' + Date.now(), {waitUntil:'domcontentloaded'});
  const snap = async t => console.log(label, t, JSON.stringify(await pg.evaluate(() => {
    const M = window.__md.M, all = Object.values(M);
    return {
      version: document.querySelector('.bar .chip')?.textContent, status: document.getElementById('bgStatus')?.textContent,
      strip: document.getElementById('bgStrip')?.innerText.replace(/\n/g, ' '),
      priced: all.filter(m => m.tick).length, bad: all.filter(m => m.bad).map(m => m.sym), noTick: all.filter(m => !m.tick && !m.bad).map(m => m.sym),
      setupsDay: all.filter(m => m.setups.day).length, setupsAll: all.filter(m => ['scalp','day','swing','position'].every(k => m.setups[k])).length,
      missingHist: all.filter(m => !m.bad && m.filled.day !== 'done').map(m => m.sym + ':' + m.filled.day),
      detail: document.getElementById('dTitle')?.textContent + ' | ' + document.getElementById('dSide')?.textContent + ' | ' + document.getElementById('dPx')?.textContent + ' | ' + document.getElementById('dMeta')?.textContent,
      top5: [...document.querySelectorAll('#scanBody tr')].slice(0, 6).map(tr => tr.innerText.replace(/\s+/g, ' ').slice(0, 90))
    };
  })));
  await pg.waitForTimeout(10000); await snap('T+10s');
  await pg.waitForTimeout(25000); await snap('T+35s');
  for (const s of ['SP500USDT','NVDAUSDT','XAUUSDT']) {
    await pg.click(`#scanBody tr[data-sym="${s}"]`); await pg.waitForTimeout(1500);
    console.log(label, 'SEL', s, await pg.innerText('#dTitle'), '|', await pg.innerText('#dSide'), '|', await pg.innerText('#dPx'), '|', await pg.innerText('#bgTitle'), '|', (await pg.innerText('#dMeta')).slice(0, 90));
  }
  console.log(label, 'ERRORS', JSON.stringify(errs.slice(0, 10)));
  await pg.close();
}
await run('NORMAL', false);
await run('WS-BLOCKED', true);
await b.close();
