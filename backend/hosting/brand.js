// Fills in the app name and support number from brand.json (copied here from app/brand.json on deploy).
fetch('/brand.json').then(r => r.json()).then(b => {
  document.querySelectorAll('.app-name').forEach(e => e.textContent = b.appName);
  document.querySelectorAll('.app-name-ur').forEach(e => e.textContent = b.appNameUrdu);
  document.querySelectorAll('.support').forEach(e => {
    e.textContent = '+' + b.supportWhatsApp;
    if (e.tagName === 'A') e.href = 'https://wa.me/' + b.supportWhatsApp;
  });
  document.title = document.title.replace('the app', b.appName);
}).catch(() => {});
