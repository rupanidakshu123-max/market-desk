import { chromium } from 'playwright';
const b = await chromium.launch();
async function shoot(w, h, name){
  const pg = await b.newPage({viewport:{width:w, height:h}});
  const errs = [], fails = [];
  pg.on('pageerror', e => errs.push(e.message)); pg.on('console', m => { if (m.type() === 'error') errs.push('console: ' + m.text().slice(0, 200)); });
  const r429 = {}; pg.on('response', r => { if (r.status() === 429) { const k = r.url().split('?')[0]; r429[k] = (r429[k] || 0) + 1; } });
  pg.on('requestfailed', r => fails.push(r.url().slice(0, 120) + ' ' + (r.failure() || {}).errorText));
  const t0 = Date.now();
  await pg.goto('https://rupanidakshu123-max.github.io/market-desk/?t=' + Date.now(), {waitUntil:'domcontentloaded'});
  const firstPrice = await pg.waitForFunction(() => document.getElementById('dPx')?.textContent.includes('$'), null, {timeout:30000}).then(() => Date.now() - t0).catch(() => 'never');
  await pg.waitForTimeout(75000);
  const info = await pg.evaluate(() => {
    const M = window.__md.M, all = Object.values(M);
    const sec = [...document.querySelectorAll('section, details')].map(s => ({id:s.id, h:Math.round(s.getBoundingClientRect().height)}));
    return {docH:document.documentElement.scrollHeight, sections:sec,
      empty:[...document.querySelectorAll('.empty')].map(e => e.textContent.slice(0, 80)),
      setupsAll:all.filter(m => ['scalp','day','swing','position'].every(k => m.setups[k])).length,
      waits:all.filter(m => m.setups.day && m.setups.day.side === 'Wait').length, longs:all.filter(m => m.setups.day && m.setups.day.side === 'Long').length, shorts:all.filter(m => m.setups.day && m.setups.day.side === 'Short').length,
      rr:all.map(m => m.setups.day && m.setups.day.rr).filter(Boolean).map(x => +x.toFixed(1)),
      news:document.getElementById('newsUpdated')?.textContent, newsTop:[...document.querySelectorAll('#newsW li')].slice(0,15).map(li=>li.innerText.replace(/\n/g,' — ').slice(0,140)),
      cal:document.getElementById('calBox')?.innerText.slice(0,300), pos:document.getElementById('posBody')?.innerText.replace(/\s+/g,' '), prints:document.querySelectorAll('#printsBody tr').length,
      lqsrc:document.getElementById('lqSrc')?.innerText, lqex:document.getElementById('lqEx')?.innerText.replace(/\s+/g,' '), lqstatus:document.getElementById('lqStatus')?.innerText.replace(/\s+/g,' '), hm:document.getElementById('hmInfo')?.innerText, feed:document.getElementById('liqBody')?.innerText.replace(/\s+/g,' ').slice(0,300),
      lq:[document.getElementById('lqTotal')?.innerText, document.getElementById('lqTotLbl')?.innerText, document.querySelector('.lqsplit')?.innerText.replace(/\s+/g,' '), document.getElementById('lqTree')?.innerText.replace(/\s+/g,' ').slice(0,200), document.getElementById('lqFoot')?.innerText.slice(0,160)],
      tfs:['scalp','s5','day','h1','swing','position','week'].map(k=>k+':'+all.filter(m=>m.setups[k]).length+'/'+all.filter(m=>m.setups[k]&&m.setups[k].side!=='Wait').length+'/'+all.filter(m=>(m.bars[k]||[]).length>=60).length).join(' '),
      grades:all.map(m => m.setups.day && (m.setups.day.side === 'Wait' ? 'W' : m.setups.day.grade)).join(''), calc:document.getElementById('cOut')?.innerText, meta:document.getElementById('dMeta')?.innerText, insiders:document.getElementById('insiderBox')?.innerText.slice(0, 160),
      chain:document.getElementById('chainBody')?.innerText.slice(0, 160), wallets:document.getElementById('walletBody')?.innerText.slice(0, 200)};
  });
  console.log('REVIEW', name, 'firstPriceMs', firstPrice, JSON.stringify(info));
  console.log('REVIEW', name, 'ERRORS', JSON.stringify(errs.slice(0, 12)));
  console.log('REVIEW', name, '429', JSON.stringify(r429));
  console.log('REVIEW', name, 'FAILED', JSON.stringify(fails.slice(0, 12)));
  await pg.screenshot({path:`${name}.png`, fullPage:true});
  const lq = await pg.$('#liqs'); if (lq) await lq.screenshot({path:`${name}-liqs.png`});
  await pg.close();
}
await shoot(1280, 900, 'desk');
await shoot(390, 844, 'phone');
await b.close();
