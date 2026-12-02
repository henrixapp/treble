import { writeFileSync } from 'node:fs';
import { resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { setTimeout as sleep } from 'node:timers/promises';

const __dirname = dirname(fileURLToPath(import.meta.url));
const CDP_URL = process.env.CDP_URL || 'http://127.0.0.1:9222';
const WEB_URL = process.env.WEB_URL || 'http://localhost:3000';
const OUT_DIR = resolve(__dirname, '../../assets/screenshots');

async function main() {
  const targets = await fetch(`${CDP_URL}/json`).then((r) => r.json());
  const page = targets.find((t) => t.type === 'page');
  if (!page) throw new Error('No page target found');

  const ws = new WebSocket(page.webSocketDebuggerUrl);
  await new Promise((res, rej) => {
    ws.onopen = res;
    ws.onerror = rej;
  });

  let id = 1;
  const pending = new Map();
  ws.onmessage = (ev) => {
    const msg = JSON.parse(ev.data);
    if (msg.id && pending.has(msg.id)) {
      const { res, rej } = pending.get(msg.id);
      pending.delete(msg.id);
      if (msg.error) rej(new Error(msg.error.message));
      else res(msg.result);
    }
  };

  const send = (method, params = {}) =>
    new Promise((res, rej) => {
      const reqId = id++;
      pending.set(reqId, { res, rej });
      ws.send(JSON.stringify({ id: reqId, method, params }));
    });

  await send('Emulation.setDeviceMetricsOverride', {
    width: 1440,
    height: 900,
    deviceScaleFactor: 2,
    mobile: false,
  });

  await send('Page.navigate', { url: WEB_URL });
  await sleep(1500);

  const sb = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`${OUT_DIR}/web-scoreboard.png`, Buffer.from(sb.data, 'base64'));
  console.log('Saved web-scoreboard.png');

  await send('Runtime.evaluate', {
    expression: `(() => {
      const btns = Array.from(document.querySelectorAll('button'));
      const cal = btns.find(b => b.textContent && b.textContent.includes('Calibration'));
      if (cal) cal.click();
      return !!cal;
    })()`,
  });
  await sleep(800);

  const cal = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`${OUT_DIR}/web-calibration.png`, Buffer.from(cal.data, 'base64'));
  console.log('Saved web-calibration.png');

  ws.close();
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
