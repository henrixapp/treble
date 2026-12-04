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
    width: 1680,
    height: 1050,
    deviceScaleFactor: 2,
    mobile: false,
  });

  await send('Page.navigate', { url: WEB_URL });
  await sleep(2000);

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

  // Wait for camera image and projected wireframe to render onto the calibration canvas
  for (let i = 0; i < 30; i++) {
    await sleep(300);
    const ready = await send('Runtime.evaluate', {
      returnByValue: true,
      expression: `(() => {
        const canvas = document.querySelector('canvas');
        if (!canvas || canvas.width < 100 || canvas.height < 100) return false;
        const ctx = canvas.getContext('2d');
        if (!ctx) return false;
        const sample = ctx.getImageData(Math.floor(canvas.width / 2), Math.floor(canvas.height / 2), 1, 1).data;
        return sample[0] + sample[1] + sample[2] > 10;
      })()`,
    });
    if (ready?.result?.value) break;
  }

  // Click 'Fit' button if present so the full calibrated board is framed cleanly
  await send('Runtime.evaluate', {
    expression: `(() => {
      const btns = Array.from(document.querySelectorAll('button'));
      const fit = btns.find(b => b.textContent && b.textContent.trim() === 'Fit');
      if (fit) fit.click();
      return !!fit;
    })()`,
  });
  await sleep(500);

  const cal = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`${OUT_DIR}/web-calibration.png`, Buffer.from(cal.data, 'base64'));
  console.log('Saved web-calibration.png');

  await send('Runtime.evaluate', {
    expression: `(() => {
      const btns = Array.from(document.querySelectorAll('button'));
      const cams = btns.find(b => b.textContent && b.textContent.includes('Cameras'));
      if (cams) cams.click();
      return !!cams;
    })()`,
  });

  for (let i = 0; i < 20; i++) {
    await sleep(300);
    const ready = await send('Runtime.evaluate', {
      returnByValue: true,
      expression: `(() => {
        const imgs = Array.from(document.querySelectorAll('img'));
        return imgs.length > 0 && imgs.every(img => img.complete && img.naturalWidth > 0);
      })()`,
    });
    if (ready?.result?.value) break;
  }
  await sleep(300);

  const cams = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`${OUT_DIR}/web-cameras.png`, Buffer.from(cams.data, 'base64'));
  console.log('Saved web-cameras.png');

  ws.close();
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
