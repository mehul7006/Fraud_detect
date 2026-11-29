// FraudShield admin dashboard (roadmap 20.8). Plain JS, no libraries, no inline code (strict CSP).
// SECURITY: everything shown comes from users (reported links, UPI IDs, feedback notes) - it is ALWAYS written with
// textContent / DOM nodes, never innerHTML, so a reported value cannot run code in the admin's browser.
'use strict';

const API = '/api/v1';
let token = null;

function store(k, v) { try { if (v == null) sessionStorage.removeItem(k); else sessionStorage.setItem(k, v); } catch (e) { /* private mode */ } }
function load(k) { try { return sessionStorage.getItem(k); } catch (e) { return null; } }

const $ = (id) => document.getElementById(id);
function say(text, kind) {
  const s = $('status');
  s.textContent = text || '';
  s.className = 'status' + (kind ? ' ' + kind : '');
}
function el(tag, props, ...kids) {
  const e = document.createElement(tag);
  Object.entries(props || {}).forEach(([k, v]) => { if (k === 'class') e.className = v; else if (k === 'text') e.textContent = v; else e.setAttribute(k, v); });
  kids.filter(Boolean).forEach((c) => e.append(c));
  return e;
}
function button(label, onClick, cls) {
  const b = el('button', { type: 'button', class: cls || '' }, label);
  b.addEventListener('click', onClick);
  return b;
}
function when(iso) { if (!iso) return ''; try { return new Date(iso).toLocaleString(); } catch (e) { return iso; } }

class HttpError extends Error { constructor(status, message) { super(message); this.status = status; } }

async function call(method, path, body) {
  const headers = { Accept: 'application/json' };
  if (token) headers.Authorization = 'Bearer ' + token;
  if (body !== undefined) headers['Content-Type'] = 'application/json';
  const res = await fetch(API + path, { method, headers, body: body === undefined ? undefined : JSON.stringify(body) });
  const text = await res.text();
  let data = null;
  try { data = text ? JSON.parse(text) : null; } catch (e) { data = text; }
  if (res.status === 401) { signOut('Your session ended - please sign in again.'); throw new HttpError(401, 'signed out'); }
  if (!res.ok) throw new HttpError(res.status, (data && data.message) || ('HTTP ' + res.status));
  return data;
}

async function guarded(fn, okText) {
  try { await fn(); if (okText) say(okText, 'ok'); }
  catch (e) { if (e.status !== 401) say(e.status === 403 ? 'This account is not an admin.' : 'Failed: ' + e.message, 'error'); }
}

// ---------------- sign in ----------------
let cfg = { passwordLogin: false, firebaseApiKey: null };

async function initLogin() {
  try { cfg = await (await fetch('/admin/login-config.json')).json(); } catch (e) { /* keep defaults */ }
  const both = cfg.passwordLogin && cfg.firebaseApiKey;
  $('method-box').hidden = !both;
  if (!cfg.passwordLogin && !cfg.firebaseApiKey) { $('no-login').hidden = false; $('login-form').hidden = true; }
  if (!both && cfg.passwordLogin) document.querySelector('input[name=method][value=password]').checked = true;
}

async function firebaseToken(email, password) {
  const r = await fetch('https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=' + encodeURIComponent(cfg.firebaseApiKey),
    { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ email, password, returnSecureToken: true }) });
  const d = await r.json();
  if (!r.ok) throw new HttpError(r.status, 'Wrong email or password');
  return d.idToken;
}

async function signIn(ev) {
  ev.preventDefault();
  const email = $('email').value.trim(), password = $('password').value;
  if (!email || !password) { say('Enter email and password.', 'error'); return; }
  const method = (document.querySelector('input[name=method]:checked') || {}).value || (cfg.firebaseApiKey ? 'firebase' : 'password');
  say('Signing in…');
  try {
    let res;
    if (method === 'firebase') {
      res = await call('POST', '/auth/firebase', { idToken: await firebaseToken(email, password) });
    } else {
      res = await call('POST', '/auth/login', { email, password });
    }
    token = res.token;
    $('password').value = '';
    await call('GET', '/admin/feedback?status=OPEN'); // proves the ADMIN role before showing anything
    store('fs_admin_token', token);
    showApp();
  } catch (e) {
    token = null;
    if (e.status === 403) say(method === 'firebase' && /verif/i.test(e.message) ? 'Verify your email first (link in your inbox).' : 'This account is not an admin.', 'error');
    else if (e.status !== 401) say(e.message === 'Wrong email or password' || e.status === 400 ? 'Wrong email or password.' : 'Sign-in failed: ' + e.message, 'error');
    else say('Wrong email or password.', 'error');
  }
}

function signOut(message) {
  token = null; store('fs_admin_token', null);
  $('app').hidden = true; $('logout').hidden = true; $('login').hidden = false;
  say(message || 'Signed out.');
}

function showApp() {
  $('login').hidden = true; $('app').hidden = false; $('logout').hidden = false;
  say('Signed in.', 'ok');
  selectTab('reports');
}

// ---------------- tabs ----------------
const TABS = ['reports', 'feedback', 'numbers', 'blocklist', 'apps', 'versions'];
const LOADERS = { reports: loadReports, feedback: loadFeedback, blocklist: loadBlocklist, apps: loadApps, versions: loadVersions };

function selectTab(name) {
  TABS.forEach((t) => {
    const on = t === name;
    $('tab-' + t).setAttribute('aria-selected', String(on));
    $('tab-' + t).tabIndex = on ? 0 : -1;
    $('panel-' + t).hidden = !on;
  });
  if (LOADERS[name]) LOADERS[name]();
}

function tabKeys(ev) { // arrow keys move between tabs (WAI-ARIA tabs pattern)
  const i = TABS.findIndex((t) => $('tab-' + t) === ev.target);
  if (i < 0) return;
  let j = null;
  if (ev.key === 'ArrowRight') j = (i + 1) % TABS.length;
  if (ev.key === 'ArrowLeft') j = (i - 1 + TABS.length) % TABS.length;
  if (ev.key === 'Home') j = 0;
  if (ev.key === 'End') j = TABS.length - 1;
  if (j === null) return;
  ev.preventDefault();
  selectTab(TABS[j]);
  $('tab-' + TABS[j]).focus();
}

// ---------------- reports ----------------
async function loadReports() {
  const list = $('reports-list');
  await guarded(async () => {
    const items = await call('GET', '/admin/reports/queue');
    list.replaceChildren();
    if (!items.length) { list.append(el('p', { class: 'muted' }, 'Nothing waiting.')); return; }
    items.forEach((i) => {
      const what = i.type === 'LINK' && i.linkHost ? i.linkHost : (i.type + ' ' + String(i.valueHash || '').slice(0, 12) + '…');
      list.append(el('div', { class: 'item' },
        el('div', { class: 'main' },
          el('strong', { text: what }), el('br'),
          el('span', { class: 'muted', text: i.reportCount + ' reports · trust ' + Number(i.trustScore).toFixed(1) + ' · ' + i.status + ' · since ' + when(i.firstAt) })),
        el('div', { class: 'actions' },
          button('Confirm scam', () => review(i.id, 'CONFIRM'), 'danger'),
          button('Clear (not a scam)', () => review(i.id, 'CLEAR'), 'ghost'))));
    });
  });
}
async function review(id, decision) {
  await guarded(async () => { await call('POST', '/admin/reports/' + id + '/review', { decision }); await loadReports(); },
    decision === 'CONFIRM' ? 'Confirmed as a scam.' : 'Cleared.');
}

// ---------------- feedback ----------------
async function loadFeedback() {
  const list = $('feedback-list');
  await guarded(async () => {
    const items = await call('GET', '/admin/feedback?status=OPEN');
    list.replaceChildren();
    if (!items.length) { list.append(el('p', { class: 'muted' }, 'No open feedback.')); return; }
    items.forEach((f) => {
      list.append(el('div', { class: 'item' },
        el('div', { class: 'main' },
          el('strong', { text: f.host }), ' ', el('span', { class: 'pill', text: f.kind === 'FALSE_POSITIVE' ? 'says: wrongly blocked' : 'says: missed scam' }), el('br'),
          el('span', { class: 'muted', text: (f.note ? '“' + f.note + '” · ' : '') + when(f.createdAt) })),
        el('div', { class: 'actions' },
          button('Add to block list', () => closeFeedback(f.id, 'ADD_TO_BLOCKLIST'), 'danger'),
          button('Allow (safe)', () => closeFeedback(f.id, 'ALLOW')),
          button('Dismiss', () => closeFeedback(f.id, 'DISMISS'), 'ghost'))));
    });
  });
}
async function closeFeedback(id, resolution) {
  await guarded(async () => { await call('POST', '/admin/feedback/' + id + '/close', { resolution }); await loadFeedback(); }, 'Feedback closed.');
}

// ---------------- numbers ----------------
async function clearNumber(ev) {
  ev.preventDefault();
  const number = $('number').value.trim();
  if (!number) { say('Enter a phone number.', 'error'); return; }
  try {
    await call('POST', '/admin/numbers/clear', { number });
    $('number').value = '';
    say('Number cleared - phones get the change with the next list update.', 'ok');
  } catch (e) {
    if (e.status === 404) say('That number is not flagged.', 'error');
    else if (e.status === 400) say('That is not a valid phone number.', 'error');
    else if (e.status !== 401) say('Failed: ' + e.message, 'error');
  }
}

// ---------------- block list ----------------
let blockItems = [];
async function loadBlocklist() {
  await guarded(async () => { blockItems = await call('GET', '/admin/blocklist'); renderBlocklist(); });
}
function renderBlocklist() {
  const q = $('block-filter').value.trim().toLowerCase();
  const list = $('blocklist-list');
  list.replaceChildren();
  const shown = blockItems.filter((b) => !q || String(b.value).toLowerCase().includes(q) || String(b.reason || '').toLowerCase().includes(q));
  list.append(el('p', { class: 'muted', text: shown.length + ' of ' + blockItems.length + ' entries' }));
  shown.slice(0, 300).forEach((b) => {
    list.append(el('div', { class: 'item' },
      el('div', { class: 'main' }, el('strong', { text: b.value }), ' ', el('span', { class: 'pill', text: b.kind }), el('br'),
        el('span', { class: 'muted', text: b.reason || '' })),
      el('div', { class: 'actions' }, button('Remove', () => removeBlock(b), 'ghost'))));
  });
}
async function addBlock(ev) {
  ev.preventDefault();
  const kind = $('block-kind').value, value = $('block-value').value.trim(), reason = $('block-reason').value.trim();
  if (!value) { say('Enter a value.', 'error'); return; }
  try {
    await call('POST', '/admin/blocklist', { kind, value, reason: reason || null });
    $('block-value').value = ''; $('block-reason').value = '';
    say('Added - phones get it with the next list update.', 'ok');
    await loadBlocklist();
  } catch (e) {
    if (e.status === 409) say('Already on the block list.', 'error');
    else if (e.status === 400) say('Not a valid ' + (kind === 'DOMAIN' ? 'domain' : 'SHA-256') + '.', 'error');
    else if (e.status !== 401) say('Failed: ' + e.message, 'error');
  }
}
async function removeBlock(b) {
  if (!window.confirm('Remove ' + b.value + ' from the block list?')) return;
  await guarded(async () => { await call('DELETE', '/admin/blocklist/' + b.id); await loadBlocklist(); }, 'Removed.');
}

// ---------------- app labels ----------------
async function loadApps() {
  const verdict = $('app-show').value;
  const list = $('apps-list');
  await guarded(async () => {
    const items = await call('GET', '/admin/apps?verdict=' + encodeURIComponent(verdict));
    list.replaceChildren();
    list.append(el('p', { class: 'muted', text: items.length + ' ' + verdict + ' apps' }));
    items.slice(0, 500).forEach((a) => {
      list.append(el('div', { class: 'item' },
        el('div', { class: 'main' }, el('strong', { text: a.label || a.packageName }), el('br'),
          el('span', { class: 'muted', text: a.packageName + ' · ' + (a.source || '') + (a.certSha256 ? ' · cert known' : '') }))));
    });
  });
}
async function saveApp(ev) {
  ev.preventDefault();
  const packageName = $('app-pkg').value.trim();
  if (!packageName) { say('Enter a package name.', 'error'); return; }
  const body = { packageName, label: $('app-label').value.trim() || null, verdict: $('app-verdict').value,
    certSha256: $('app-cert').value.trim() || null };
  await guarded(async () => {
    await call('POST', '/admin/apps', body);
    ['app-pkg', 'app-label', 'app-cert'].forEach((id) => { $(id).value = ''; });
    $('app-show').value = body.verdict;
    await loadApps();
  }, 'Saved.');
}

// ---------------- versions ----------------
async function loadVersions() {
  const dl = $('versions-list');
  dl.replaceChildren();
  const add = (k, v) => dl.append(el('dt', { text: k }), el('dd', { text: v }));
  const read = async (label, path, fmt) => {
    try { add(label, fmt(await call('GET', path))); } catch (e) { if (e.status !== 401) add(label, 'not available (' + e.message + ')'); }
  };
  await read('Block list - Play build', '/config/blocklists?variant=play', (m) => m.count ? 'version ' + m.version + ' · ' + m.count + ' domains' : 'none published');
  await read('Block list - website build', '/config/blocklists?variant=web', (m) => m.count ? 'version ' + m.version + ' · ' + m.count + ' domains' : 'none published');
  await read('Scam-message model', '/config/models/message', (m) => m.version ? 'v' + m.version + ' · ' + m.classes + ' classes · ' + Math.round(m.size / 1024) + ' KB' : 'none published (phones use the built-in v1)');
}

// ---------------- start ----------------
document.addEventListener('DOMContentLoaded', () => {
  $('login-form').addEventListener('submit', signIn);
  // review 20.8: also end the session on the server (all tokens issued so far are refused), then clear locally
  $('logout').addEventListener('click', async () => {
    const t = token;
    if (t) { try { await fetch(API + '/auth/logout', { method: 'POST', headers: { 'Authorization': 'Bearer ' + t } }); } catch (e) { /* offline: local sign-out still happens */ } }
    signOut();
  });
  $('number-form').addEventListener('submit', clearNumber);
  $('block-form').addEventListener('submit', addBlock);
  $('block-filter').addEventListener('input', renderBlocklist);
  $('app-form').addEventListener('submit', saveApp);
  $('app-show').addEventListener('change', loadApps);
  TABS.forEach((t) => $('tab-' + t).addEventListener('click', () => selectTab(t)));
  document.querySelector('.tabs').addEventListener('keydown', tabKeys);
  document.querySelectorAll('[data-reload]').forEach((b) => b.addEventListener('click', () => LOADERS[b.dataset.reload]()));
  initLogin();
  const saved = load('fs_admin_token');
  if (saved) { token = saved; call('GET', '/admin/feedback?status=OPEN').then(showApp).catch(() => signOut('')); }
});
