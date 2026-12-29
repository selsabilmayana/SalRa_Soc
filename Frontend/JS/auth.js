const form = document.getElementById('auth');
form.onsubmit = async e => {
  e.preventDefault();
  const action = form.dataset.action;
  const res = await fetch('/auth/' + action, {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(Object.fromEntries(new FormData(form)))
  });
  if (res.ok) location.href = action === 'login' ? 'index.html' : 'login.html';
  else document.getElementById('message').textContent = await res.text();
};
