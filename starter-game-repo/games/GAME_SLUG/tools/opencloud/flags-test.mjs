// flags-test.mjs: runs flags.sh against a stand-in for Open Cloud's DataStore entries, so a change to the switch
// script is proven before it touches a real experience. No network, no key.
//   node tools/opencloud/flags-test.mjs
// It makes its own LiveFlags folder with three switches (newThing off, parked off, killThing on), so it does not
// depend on the game's switches. Exit 0 when every case passes.
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const DEV = '111', LIVE = '222';
const store = new Map(); // "<universe>/<store>/<entry>" -> { value, etag }
let raceOnce = null; // a write that lands between this run's read and its write
let failNext = 0; // answer 500 this many times

const server = http.createServer((req, res) => {
  const m = /^\/cloud\/v2\/universes\/(\d+)\/data-stores\/([^/]+)\/entries\/([^/?]+)/.exec(req.url);
  const send = (code, body) => {
    res.writeHead(code, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify(body));
  };
  if (!m) return send(404, { message: 'no such path' });
  if (req.headers['x-api-key'] !== 'test-key') return send(401, { message: 'bad key' });
  if (failNext > 0) {
    failNext -= 1;
    return send(500, { message: 'try again' });
  }
  const id = `${m[1]}/${m[2]}/${m[3]}`;
  if (req.method === 'GET') {
    const entry = store.get(id);
    return entry ? send(200, entry) : send(404, { message: 'not found' });
  }
  if (req.method === 'PATCH') {
    let raw = '';
    req.on('data', (chunk) => (raw += chunk));
    req.on('end', () => {
      if (raceOnce) {
        const now = store.get(id) ?? { value: {}, etag: '0' };
        store.set(id, { value: { ...now.value, ...raceOnce }, etag: String(Number(now.etag) + 1) });
        raceOnce = null;
      }
      const body = JSON.parse(raw);
      const now = store.get(id);
      if (body.etag !== undefined && (!now || now.etag !== body.etag)) return send(409, { message: 'changed' });
      const next = { value: body.value, etag: String(Number(now?.etag ?? 0) + 1) };
      store.set(id, next);
      send(200, next);
    });
    return undefined;
  }
  return send(405, { message: 'method' });
});

await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
const base = `http://127.0.0.1:${server.address().port}`;

const work = fs.mkdtempSync(path.join(os.tmpdir(), 'flags-test-'));
const shared = path.join(work, 'src', 'shared');
fs.mkdirSync(path.join(shared, 'LiveFlagSwitches'), { recursive: true });
fs.writeFileSync(path.join(shared, 'LiveFlags.luau'), 'LiveFlags.STORE = "Test_Flags"\nLiveFlags.ALL_ENTRY = "_switches"\n');
for (const [name, def] of [['newThing', 'off'], ['parked', 'off'], ['killThing', 'on']]) {
  fs.writeFileSync(path.join(shared, 'LiveFlagSwitches', `${name}.luau`), `-- ${name}\nreturn { default = "${def}" }\n`);
}
const hold = path.join(work, 'hold.txt');
fs.writeFileSync(hold, '# held\nparked   # waits for its other half\n');

// Not spawnSync: the stand-in server runs in this process and must answer while flags.sh runs.
function flags(args, env = {}) {
  return new Promise((resolve) => {
    const child = spawn('bash', [path.join(here, 'flags.sh'), ...args], {
      env: {
        PATH: process.env.PATH,
        ROBLOX_PUBLISH_KEY: 'test-key',
        UNIVERSE_ID: DEV,
        LIVE_UNIVERSE_ID: LIVE,
        LIVEFLAGS: path.join(shared, 'LiveFlags.luau'),
        HOLD_FILE: hold,
        OPEN_CLOUD_URL: base,
        FLAGS_RETRY_WAITS: '0.1 0.1',
        NO_PROXY: '127.0.0.1',
        no_proxy: '127.0.0.1',
        ...env,
      },
    });
    let out = '';
    child.stdout.on('data', (chunk) => (out += chunk));
    child.stderr.on('data', (chunk) => (out += chunk));
    child.on('close', (code) => resolve({ code, out }));
  });
}
const entry = (universe, suffix = '') => store.get(`${universe}/Test_Flags${suffix}/_switches`)?.value;

let failed = 0, count = 0;
function check(name, ok, detail = '') {
  count += 1;
  if (!ok) {
    failed += 1;
    console.log(`FAIL: ${name}${detail ? `\n    ${String(detail).split('\n').join('\n    ')}` : ''}`);
  }
}

let r = await flags(['show']);
check('show on an empty store gives every switch its default', r.code === 0 && /newThing = \(no value\) \(off \(its default\)\)/.test(r.out) && /killThing = \(no value\) \(on \(its default\)\)/.test(r.out), r.out);

r = await flags(['set', 'newThing', 'true']);
check('set writes the switch into the one entry', r.code === 0 && entry(DEV)?.newThing === true, r.out);

r = await flags(['set', 'killThing', 'false']);
check('a second set keeps the first', r.code === 0 && entry(DEV)?.newThing === true && entry(DEV)?.killThing === false, r.out);

r = await flags(['clear', 'killThing']);
check('clear takes the switch out', r.code === 0 && !('killThing' in entry(DEV)) && entry(DEV)?.newThing === true, r.out);

r = await flags(['set', 'noSuchSwitch', 'true']);
check('an unknown switch is refused', r.code === 2, r.out);

r = await flags(['set', 'newThing', 'maybe']);
check('a value that is not true or false is refused', r.code === 2, r.out);

store.clear();
r = await flags(['new-show']);
check('new-show lists the new switch and writes nothing', r.code === 0 && /would turn on 1 switch\(es\).*newThing/.test(r.out) && entry(DEV) === undefined, r.out);

r = await flags(['new-on']);
check('new-on turns on the new off-by-default switch only', r.code === 0 && JSON.stringify(entry(DEV)) === '{"newThing":true}', `${r.out}\n${JSON.stringify(entry(DEV))}`);
check('new-on names the held switch', /Held off by hold\.txt \(1\): parked/.test(r.out), r.out);

r = await flags(['new-on']);
check('a second new-on has nothing to do', r.code === 0 && /No new switches/.test(r.out), r.out);

await flags(['set', 'newThing', 'false']);
r = await flags(['new-on']);
check('a switch set to false by hand stays off', r.code === 0 && entry(DEV)?.newThing === false, r.out);

r = await flags(['new-on'], { UNIVERSE_ID: LIVE });
check('new-on refuses the live experience', r.code === 2 && entry(LIVE) === undefined, r.out);

r = await flags(['new-on'], { LIVE_UNIVERSE_ID: '' });
check('new-on refuses to run when the live id is not known', r.code === 2, r.out);

// the entry exists already: its etag is what guards a write (the very first write of an experience has none)
store.clear();
await flags(['set', 'killThing', 'true']);
raceOnce = { parked: true };
r = await flags(['set', 'newThing', 'true']);
check('a write that lands in between is kept, not undone', r.code === 0 && entry(DEV)?.newThing === true && entry(DEV)?.parked === true, `${r.out}\n${JSON.stringify(entry(DEV))}`);

failNext = 2;
r = await flags(['show']);
check('a server error is tried again', r.code === 0 && /trying again/.test(r.out), r.out);

r = await flags(['set', 'newThing', 'true'], { STORE_SUFFIX: '_dev' });
check('the Studio store is apart from the game store', r.code === 0 && entry(DEV, '_dev')?.newThing === true, r.out);

store.clear();
await flags(['set', 'newThing', 'true']);
await flags(['set', 'killThing', 'false'], { UNIVERSE_ID: LIVE });
r = await flags(['compare']);
check('compare lists the go-live gap and writes nothing', r.code === 0 && /ON in dev, not on in live \(2\):\nkillThing\nnewThing/.test(r.out) && /Kept off in both on purpose \(hold list\) \(1\):\nparked/.test(r.out), r.out);

r = await flags(['show'], { ROBLOX_PUBLISH_KEY: 'wrong' });
check('a refused key fails and names the scopes', r.code === 1 && /universe-datastores\.objects/.test(r.out), r.out);

server.close();
fs.rmSync(work, { recursive: true, force: true });
if (failed > 0) {
  console.log(`flags test FAILED: ${failed} of ${count}`);
  process.exit(1);
}
console.log(`flags test passed (${count} cases).`);
