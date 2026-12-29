const $ = id => document.getElementById(id);
// escape text so data is never run as HTML
const esc = v => String(v ?? '').replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

// form fields for each CRUD entity: [name, options or type]
const forms = {
  incidents: { id: 'incident_id', fields: [['title'], ['description'], ['severity', ['Low','Medium','High','Critical']],
    ['status', ['Open','In Progress','Closed']], ['assigned_to', 'number']] },
  updates: { id: 'update_id', fields: [['incident_id', 'number'], ['update_type', ['Comment','Status Change','Finding']], ['update_text']] },
  users: { id: 'user_id', fields: [['username'], ['full_name'], ['email', 'email'], ['password', 'password'], ['is_active', ['true','false']]] }
};
let current, editing;

async function api(url, method = 'GET', body) {
  const res = await fetch(url, { method, headers: { 'Content-Type': 'application/json' }, body: body && JSON.stringify(body) });
  if (res.status === 401) location.href = 'login.html';
  if (!res.ok) throw new Error(await res.text());
  return res.headers.get('content-type').includes('json') ? res.json() : res.text();
}
// show dates in a short, readable form
const show = (col, v) => col.endsWith('_at') && v
  ? new Date(v).toLocaleString('en-GB', { dateStyle: 'medium', timeStyle: 'short' })
  : v;
function draw(rows, actions) {
  if (!rows.length) return $('table').innerHTML = '<tr><td>No data</td></tr>';
  const cols = Object.keys(rows[0]);
  $('table').innerHTML = '<tr>' + cols.map(c => `<th>${esc(c)}</th>`).join('') + (actions ? '<th></th>' : '') + '</tr>' +
    rows.map((r, i) => '<tr>' + cols.map(c => `<td>${esc(r[c])}</td>`).join('') +
      (actions ? `<td><button data-edit="${i}">Edit</button> <button data-del="${i}">Delete</button></td>` : '') + '</tr>').join('');
}

function showForm(row) {
  editing = row;
  $('editor').hidden = false;
  $('editor').innerHTML = forms[current].fields.map(([name, type]) => {
    const value = esc(row?.[name]);
    if (Array.isArray(type)) return `<label>${name}<select name="${name}">` +
      type.map(o => `<option ${String(row?.[name]) === o ? 'selected' : ''}>${o}</option>`).join('') + '</select></label>';
    return `<label>${name}<input name="${name}" type="${type || 'text'}" value="${value}"></label>`;
  }).join('') + `<button>${row ? 'Save changes' : 'Add'}</button>` + (row ? '<button type="reset" id="cancel">Cancel</button>' : '');
}

let rows = [];
async function open_(name, isCrud) {
  $('message').textContent = ''; $('table').innerHTML = ''; $('editor').hidden = true;
  $('title').textContent = document.querySelector(`[data-${isCrud ? 'crud' : 'view'}="${name}"]`).textContent;
  current = isCrud ? name : null;
  try {
    rows = await api(isCrud ? '/' + name : '/data/' + name);
    draw(rows, isCrud);
    if (isCrud) showForm();
  } catch (e) { $('message').textContent = e.message; }
}

document.onclick = async e => {
  const d = e.target.dataset;
  if (d.crud) return open_(d.crud, true);
  if (d.view) return open_(d.view, false);
  if (d.edit) return showForm(rows[d.edit]);
  if (e.target.id === 'cancel') return showForm();
  if (e.target.id === 'logout') { await api('/auth/logout', 'POST'); location.href = 'login.html'; }
  if (d.del && confirm('Delete this record?')) {
    try { await api(`/${current}/${rows[d.del][forms[current].id]}`, 'DELETE'); await open_(current, true); stats(); }
    catch (err) { $('message').textContent = err.message; }
  }
};

$('editor').onsubmit = async e => {
  e.preventDefault();
  const body = Object.fromEntries([...new FormData(e.target)].filter(([, v]) => v !== '')); // skip empty
  const url = '/' + current + (editing ? '/' + editing[forms[current].id] : '');
  try { await api(url, editing ? 'PUT' : 'POST', body); await open_(current, true); stats(); }
  catch (err) { $('message').textContent = err.message; }
};

async function stats() {
  const [s] = await api('/data/stats');
  $('stats').innerHTML = Object.entries(s).map(([k, v]) => `<div class="card"><h2>${v}</h2>${k.replace('_', ' ')}</div>`).join('');
  const sev = await api('/data/severity');
  const colors = { low: '#22c55e', medium: '#f59e0b', high: '#ef4444' };
  const total = sev.reduce((n, x) => n + Number(x.total), 0);
  let at = 0;
  const parts = sev.map(x => { const from = at; at += x.total / total * 100; return `${colors[x.severity]} ${from}% ${at}%`; });
  if (total) $('pie').style.background = `conic-gradient(${parts})`;
  $('legend').innerHTML = 'Alerts: ' + sev.map(x => `<span style="color:${colors[x.severity]}">● ${x.severity} ${x.total}</span>`).join(' ');
}

api('/auth/me').then(u => {
  $('who').textContent = `${u.name} (${u.role})`;
  if (u.role !== 'Admin') document.querySelector('[data-crud="users"]').hidden = true;
  stats();
});
