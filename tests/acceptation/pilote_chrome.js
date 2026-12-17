const { chromium } = require('playwright');
const http = require('http');
(async () => {
  const browser = await chromium.launch({ args: ['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist'] });
  const page = await browser.newPage({ viewport: { width: 1280, height: 720 } });
  const logs = [];
  page.on('console', m => logs.push(`[${m.type()}] ${m.text()}`));
  page.on('pageerror', e => logs.push(`[pageerror] ${e.message}`));
  const t0 = Date.now();
  await page.goto('http://127.0.0.1:8060/index.html');
  logs.push(`[driver] goto done ${Date.now()-t0}ms`);
  http.createServer(async (req, res) => {
    let body = ''; req.on('data', d => body += d); req.on('end', async () => {
      const out = [];
      try {
        for (const c of JSON.parse(body)) {
          const [op, ...a] = c;
          if (op === 'click') await page.mouse.click(a[0], a[1], { button: a[2] || 'left' });
          else if (op === 'wheel') { await page.mouse.move(a[0], a[1]); await page.mouse.wheel(0, a[2]); }
          else if (op === 'dbl') await page.mouse.dblclick(a[0], a[1]);
          else if (op === 'move') await page.mouse.move(a[0], a[1], { steps: 5 });
          else if (op === 'down') await page.mouse.down({ button: a[0] || 'left' });
          else if (op === 'up') await page.mouse.up({ button: a[0] || 'left' });
          else if (op === 'key') await page.keyboard.press(a[0]);
          else if (op === 'kdown') await page.keyboard.down(a[0]);
          else if (op === 'kup') await page.keyboard.up(a[0]);
          else if (op === 'hold') { await page.keyboard.down(a[0]); await page.waitForTimeout(a[1]); await page.keyboard.up(a[0]); }
          else if (op === 'reload') await page.reload();
          else if (op === 'viewport') await page.setViewportSize({ width: a[0], height: a[1] });
          else if (op === 'wait') await page.waitForTimeout(a[0]);
          else if (op === 'shot') await page.screenshot({ path: a[0], type: 'png' });
          else if (op === 'logs') { out.push(logs.splice(0).join('\n')); }
          else if (op === 'quit') { await browser.close(); process.exit(0); }
        }
        res.end(out.join('\n') || 'ok');
      } catch (e) { res.end('ERR ' + e.message); }
    });
  }).listen(9300);
  console.log('ready');
})();
