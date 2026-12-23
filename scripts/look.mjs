#!/usr/bin/env node
// Open the running product in a headless browser, walk through it, take screenshots and report what is visibly broken.
// Usage: node .beltcrew/bin/look.mjs [http://localhost:PORT/path] [--name NAME] [--size 390x844[,360x640]] [step...]
//   Without a URL it serves the folder "previewDir" of .beltcrew/config.json (built by: sh .beltcrew/bin/run-check.sh preview).
//   Steps, in order:  shot:NAME   tap:TEXT   type:FIELD=TEXT   scroll:down|up   wait:MILLISECONDS      (default: shot:start)
// Only pages of this machine are opened. Screenshots go to .beltcrew/logs/look/NAME/. Needs Node 22 or newer and Chrome, Chromium or Edge.
// /beltcrew:init copies this file to .beltcrew/bin/.
import { spawn, spawnSync } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const project = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const cleanups = [];
function finish(code, message) {
  if (message) (code ? console.error : console.log)(message);
  for (const cleanup of cleanups.reverse()) try { cleanup(); } catch { /* already gone */ }
  process.exit(code);
}
const fail = (message) => finish(2, `look: ${message}`);
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));
process.on('unhandledRejection', (error) => fail(error?.message ?? String(error)));

// --- arguments
let url, name = 'look', sizes = '390x844';
const steps = [];
const args = process.argv.slice(2);
while (args.length) {
  const arg = args.shift();
  if (arg === '--name') name = args.shift() ?? '';
  else if (arg === '--size') sizes = args.shift() ?? '';
  else if (/^https?:/.test(arg)) url = arg;
  else if (/^(shot|tap|type|scroll|wait):./.test(arg)) steps.push([arg.slice(0, arg.indexOf(':')), arg.slice(arg.indexOf(':') + 1)]);
  else fail(`unknown argument: ${arg}`);
}
if (!steps.length) steps.push(['shot', 'start']);
const isPlainName = (text) => /^[\w-][\w.-]*$/.test(text);
if (!isPlainName(name) || steps.some(([kind, value]) => kind === 'shot' && !isPlainName(value))) fail('names use letters, numbers, ".", "-" and "_"');
const viewports = sizes.split(',').map((size) => /^(\d{3,4})x(\d{3,4})$/.exec(size)?.slice(1).map(Number) ?? fail(`invalid size: ${size}`));
if (url && !['localhost', '127.0.0.1', '[::1]'].includes(new URL(url).hostname)) fail('only pages of this machine (localhost) are opened');
if (typeof WebSocket === 'undefined') fail('Node 22 or newer is needed');

// --- the page: a running server, or the preview folder
if (!url) {
  let folder;
  try { folder = JSON.parse(fs.readFileSync(path.join(project, '.beltcrew/config.json'), 'utf8')).previewDir; } catch { /* reported below */ }
  if (!folder || /^(none|[<{].*)$/.test(folder)) fail('no URL given and "previewDir" is not set in .beltcrew/config.json');
  const root = path.resolve(project, folder);
  const index = path.join(root, 'index.html');
  if (!root.startsWith(project + path.sep)) fail('"previewDir" must be inside the project');
  if (!fs.existsSync(index)) fail(`${folder}/index.html not found; build it first: sh .beltcrew/bin/run-check.sh preview`);
  const types = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.wasm': 'application/wasm' };
  const server = http.createServer((request, response) => {
    let file = index;
    try { file = path.join(root, decodeURIComponent(new URL(request.url, 'http://x').pathname)); } catch { /* bad address: the index */ }
    const isFile = file.startsWith(root + path.sep) && fs.existsSync(file) && fs.statSync(file).isFile();
    if (!isFile && path.extname(file)) { response.writeHead(404).end(); return; }
    if (!isFile) file = fs.existsSync(path.join(file, 'index.html')) && file.startsWith(root) ? path.join(file, 'index.html') : index;
    response.setHeader('content-type', types[path.extname(file)] ?? 'application/octet-stream');
    response.end(fs.readFileSync(file));
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  cleanups.push(() => server.close());
  url = `http://127.0.0.1:${server.address().port}/`;
}

// --- the browser, with a profile of its own that is removed at the end
const browser = [process.env.CHROME_PATH, 'google-chrome', 'google-chrome-stable', 'chromium', 'chromium-browser', 'microsoft-edge',
  '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge']
  .find((command) => command && spawnSync(command, ['--version'], { stdio: 'ignore' }).status === 0);
if (!browser) fail('no Chrome, Chromium or Edge found (set CHROME_PATH)');
const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'beltcrew-look-'));
cleanups.push(() => fs.rmSync(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 }));
const chrome = spawn(browser, ['--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`, '--no-first-run', '--disable-gpu', '--hide-scrollbars', 'about:blank'], { stdio: 'ignore' });
cleanups.push(() => {
  chrome.kill('SIGKILL');
  Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 400); // its helper processes still write to the profile
});
setTimeout(() => fail('took more than 90 seconds'), 90_000).unref();

let port;
for (let i = 0; i < 80 && !port; i++) {
  await sleep(150);
  try { port = fs.readFileSync(path.join(profile, 'DevToolsActivePort'), 'utf8').split('\n')[0]; } catch { /* still starting */ }
}
if (!port) fail('the browser did not start');
const target = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find((item) => item.type === 'page');
const socket = new WebSocket(target.webSocketDebuggerUrl);
await new Promise((resolve, reject) => { socket.onopen = resolve; socket.onerror = () => reject(new Error('could not talk to the browser')); });

const waiting = new Map();
const errors = new Set();
let lastId = 0;
const send = (method, params = {}) => new Promise((resolve, reject) => {
  waiting.set(++lastId, { resolve, reject });
  socket.send(JSON.stringify({ id: lastId, method, params }));
});
socket.onmessage = ({ data }) => {
  const { id, method, params, result, error } = JSON.parse(data);
  if (id) {
    const call = waiting.get(id);
    waiting.delete(id);
    if (error) call.reject(new Error(error.message)); else call.resolve(result);
  } else if (method === 'Runtime.exceptionThrown') errors.add(`uncaught: ${params.exceptionDetails.exception?.description?.split('\n')[0] ?? params.exceptionDetails.text}`);
  else if (method === 'Runtime.consoleAPICalled' && params.type === 'error') errors.add(`console: ${params.args.map((arg) => arg.value ?? arg.description ?? '').join(' ').slice(0, 200)}`);
  else if (method === 'Network.responseReceived' && params.response.status >= 400 && !params.response.url.endsWith('/favicon.ico')) errors.add(`${params.response.status}: ${params.response.url.slice(0, 150)}`);
  else if (method === 'Page.javascriptDialogOpening') { errors.add(`native dialog: ${params.message}`); send('Page.handleJavaScriptDialog', { accept: false }); }
};
const run = async (fn, ...values) => {
  const { result, exceptionDetails } = await send('Runtime.evaluate', { expression: `(${fn})(...${JSON.stringify(values)})`, returnByValue: true, awaitPromise: true });
  if (exceptionDetails) throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
  return result.value;
};

// --- runs inside the page
// Finds the smallest visible control (or field) with this text, brings it into view and says where to click.
const locate = (text, isField) => {
  const label = (el) => [el.getAttribute('aria-label'), el.innerText, el.placeholder, el.name, ...[...(el.labels ?? [])].map((item) => item.innerText)].filter(Boolean);
  const selector = isField ? 'input,textarea,select,[contenteditable=true]' : 'button,a[href],summary,label,input,[role=button],[role=link],[role=tab],[role=menuitem],[role=checkbox],[role=radio],[role=switch],[role=option],[tabindex]';
  const wanted = text.trim().toLowerCase();
  const found = [...document.querySelectorAll(selector)].filter((el) => el.getClientRects().length).flatMap((el) => label(el).map((value) => ({ el, value: value.trim().toLowerCase() }))).filter(({ value }) => value.includes(wanted));
  found.sort((a, b) => (b.value === wanted) - (a.value === wanted) || a.value.length - b.value.length);
  if (!found.length) return null;
  const { el } = found[0];
  el.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' });
  const box = el.getBoundingClientRect();
  const x = box.x + box.width / 2, y = box.y + box.height / 2;
  const top = document.elementFromPoint(x, y);
  return { x, y, covered: !(top && (el.contains(top) || top.contains(el) || [...(el.labels ?? [])].some((item) => item.contains(top)))) };
};
const inspect = (screenWidth) => {
  const problems = [];
  const width = innerWidth, height = innerHeight;
  const nameOf = (el) => (el.getAttribute('aria-label') || el.innerText || el.getAttribute('alt') || el.tagName).trim().replace(/\s+/g, ' ').slice(0, 50);
  // The part of the control that its scrolling containers and the screen let through; null when there is none.
  const visiblePart = (el) => {
    let { left, top, right, bottom } = el.getBoundingClientRect();
    for (let parent = el.parentElement; parent; parent = parent.parentElement) {
      if (parent === document.body || parent === document.documentElement || getComputedStyle(parent).overflow === 'visible') continue;
      const box = parent.getBoundingClientRect();
      left = Math.max(left, box.left); top = Math.max(top, box.top); right = Math.min(right, box.right); bottom = Math.min(bottom, box.bottom);
    }
    left = Math.max(left, 0); top = Math.max(top, 0); right = Math.min(right, width); bottom = Math.min(bottom, height);
    return right - left > 2 && bottom - top > 2 ? { left, top, right, bottom } : null;
  };
  const isHidden = (el) => {
    const part = visiblePart(el);
    if (!part) return false;
    return [0.2, 0.5, 0.8].some((share) => {
      const over = document.elementFromPoint((part.left + part.right) / 2, part.top + (part.bottom - part.top) * share);
      return over && !el.contains(over) && !over.contains(el);
    });
  };
  // Being under a bar in the middle of a scroll is normal. Staying there when the user scrolls to it is not.
  const staysHidden = (el) => {
    const before = [];
    for (let parent = el.parentElement; parent; parent = parent.parentElement) before.push([parent, parent.scrollLeft, parent.scrollTop]);
    el.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' });
    const result = isHidden(el); // a closed drawer never comes into view: it is not covered, only closed
    for (const [parent, x, y] of before) parent.scrollTo({ left: x, top: y, behavior: 'instant' });
    return result;
  };
  // A phone browser zooms out to fit a page that is too wide, so innerWidth grows with it.
  const extra = Math.max(document.documentElement.scrollWidth, width) - screenWidth;
  if (extra > 1) problems.push(`WIDE: the page is ${extra}px wider than the screen`);
  for (const img of document.images) if (img.complete && !img.naturalWidth && img.getAttribute('src')) problems.push(`BROKEN IMAGE: ${img.alt || img.src.slice(0, 80)}`);
  for (const el of document.querySelectorAll('button,a[href],input,select,textarea,[role=button],[role=link],[role=tab],[role=checkbox],[role=switch]')) {
    const box = el.getBoundingClientRect();
    if (!box.width || !box.height || getComputedStyle(el).visibility === 'hidden') continue;
    if (box.height > height * 0.6) problems.push(`TALL: "${nameOf(el)}" is ${Math.round(box.height)}px high on a ${height}px screen`);
    if ((isHidden(el) || !visiblePart(el)) && staysHidden(el)) problems.push(`COVERED: "${nameOf(el)}" is behind something, even after scrolling`);
  }
  return [...new Set(problems)].slice(0, 15);
};

// --- the walk, once per size
await send('Page.enable'); await send('Runtime.enable'); await send('Network.enable');
const folder = path.join(project, '.beltcrew/logs/look', name);
fs.mkdirSync(folder, { recursive: true });
fs.writeFileSync(path.join(project, '.beltcrew/logs/.gitignore'), '*\n');
let problemCount = 0;
for (const [width, height] of viewports) {
  console.log(`== ${width}x${height}`);
  await send('Emulation.setDeviceMetricsOverride', { width, height, deviceScaleFactor: 1, mobile: width < 700 });
  const { errorText } = await send('Page.navigate', { url });
  if (errorText) fail(`${url} did not open: ${errorText}`);
  for (let i = 0; i < 40 && !(await run(() => document.readyState === 'complete' && document.body?.innerText.trim().length > 0)); i++) await sleep(250);
  await run(() => document.fonts.ready.then(() => true));
  await sleep(600);
  for (const [kind, value] of steps) {
    if (kind === 'wait') await sleep(Math.min(Number(value) || 0, 10_000));
    else if (kind === 'scroll') {
      await send('Input.dispatchMouseEvent', { type: 'mouseWheel', x: width / 2, y: height / 2, deltaX: 0, deltaY: (value === 'up' ? -0.8 : 0.8) * height });
      await sleep(400);
    } else if (kind === 'shot') {
      const { data } = await send('Page.captureScreenshot', { format: 'png' });
      const file = path.join(folder, `${value}-${width}x${height}.png`);
      fs.writeFileSync(file, Buffer.from(data, 'base64'));
      const problems = await run(inspect, width);
      problemCount += problems.length;
      console.log(`shot ${path.relative(project, file)}${problems.map((problem) => `\n  ${problem}`).join('')}`);
    } else {
      const [text, input] = kind === 'type' ? [value.slice(0, value.indexOf('=')), value.slice(value.indexOf('=') + 1)] : [value];
      const place = await run(locate, text, kind === 'type');
      if (!place) { problemCount++; console.log(`NOT FOUND: ${kind} "${text}"`); continue; }
      if (place.covered) { problemCount++; console.log(`COVERED: "${text}" cannot be reached, something is over it`); }
      const point = { x: place.x, y: place.y, button: 'left', clickCount: 1 };
      await send('Input.dispatchMouseEvent', { type: 'mousePressed', ...point });
      await send('Input.dispatchMouseEvent', { type: 'mouseReleased', ...point });
      if (kind === 'type') await send('Input.insertText', { text: input });
      await sleep(400);
      console.log(`${kind} "${text}"`);
    }
  }
}
for (const error of errors) console.log(`ERROR ${error}`);
const total = problemCount + errors.size;
finish(total ? 1 : 0, total ? `${total} problem(s) found. Look at the screenshots too: this list only knows a few kinds of defect.`
  : 'No automatic finding. This is not a pass: look at the screenshots and compare them with the design.');
