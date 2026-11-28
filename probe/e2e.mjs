import { chromium } from 'playwright';
const b = await chromium.launch();
const pg = await b.newPage({viewport:{width:390, height:1200}});
const errs = [];
pg.on('pageerror', e => errs.push('PAGEERROR ' + e.message));
pg.on('console', m => { if (m.type() === 'error') errs.push('CONSOLE ' + m.text().slice(0, 300)); });
pg.on('websocket', ws => { console.log('WS opened', ws.url()); ws.on('close', () => console.log('WS closed', ws.url())); });
await pg.goto('https://rupanidakshu123-max.github.io/market-desk/?t=' + Date.now(), {waitUntil:'domcontentloaded'});
const snap = async label => {
  const r = await pg.evaluate(() => ({
    status: document.getElementById('bgStatus')?.textContent,
    strip: document.getElementById('bgStrip')?.innerText.replace(/\n/g, ' '),
    btc: document.getElementById('card-BTC')?.querySelector('[data-r="px"]')?.textContent,
    ohlc: document.getElementById('bgOhlc')?.textContent,
    hist: document.getElementById('histNote')?.textContent,
    matrix: document.getElementById('mxBody')?.innerText.replace(/\n/g, ' | ').slice(0, 300),
    news: document.getElementById('newsW')?.innerText.slice(0, 200)
  }));
  console.log(label, JSON.stringify(r));
};
await pg.waitForTimeout(8000); await snap('T+8s');
await pg.waitForTimeout(10000); await snap('T+18s');
await pg.screenshot({path:'shot.png', fullPage:false});
console.log('ERRORS', JSON.stringify(errs.slice(0, 15)));
await b.close();
