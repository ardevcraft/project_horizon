// Wallpaper picker: the page's sky follows the phone's wallpaper.
const sky = document.getElementById('sky');
const screen = document.getElementById('screen');
const picker = document.querySelector('.picker');
const barColors = { dusk: '#1a1450', dawn: '#e9cdea', aurora: '#03161d', dunes: '#e9dcc6', midnight: '#0c0b2b', mist: '#d9dfe7' };
let wanted = 'dusk';

const load = src => new Promise((done, failed) => {
  const image = new Image();
  image.onload = () => done(image);
  image.onerror = failed;
  image.src = src;
});

picker.hidden = false;
picker.addEventListener('change', async event => {
  const name = wanted = event.target.value;
  const label = name[0].toUpperCase() + name.slice(1);
  document.getElementById('sky-name').textContent = label;
  try {
    const [next] = await Promise.all([load(`img/sky-${name}.webp`), load(`img/home-${name}.webp`)]);
    if (wanted !== name) return; // another one was picked while this loaded
    next.alt = '';
    next.style.opacity = 0;
    document.body.dataset.sky = name;
    next.style.setProperty('--y', getComputedStyle(document.body).getPropertyValue('--sky-y'));
    sky.append(next);
    next.getBoundingClientRect();
    next.style.opacity = 1;
    setTimeout(() => { while (sky.firstChild !== next && next.isConnected) sky.firstChild.remove(); }, 800);
    screen.src = `img/home-${name}.webp`;
    screen.alt = screen.alt.replace(/the \w+ wallpaper/, `the ${label} wallpaper`);
    document.querySelector('meta[name=theme-color]').content = barColors[name];
  } catch { /* offline: keep the current sky */ }
});

// Copy the Theme Studio commands.
const copy = document.getElementById('copy');
if (navigator.clipboard) {
  copy.hidden = false;
  copy.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(document.getElementById('clone').textContent);
      copy.textContent = 'Copied';
    } catch {
      copy.textContent = 'Select the text to copy';
    }
    setTimeout(() => { copy.textContent = 'Copy'; }, 2000);
  });
}

// Point the buttons at the newest APK. Without this they open the latest release page.
const each = (selector, change) => document.querySelectorAll(selector).forEach(change);
fetch('https://api.github.com/repos/ardevcraft/project_horizon/releases/latest')
  .then(response => (response.ok ? response.json() : Promise.reject(response.status)))
  .then(release => {
    const apk = release.assets.find(asset => asset.name.endsWith('.apk'));
    const version = release.tag_name.replace(/^v/, '');
    if (!apk || !/^\d+(\.\d+)*$/.test(version)) return;
    each('[data-download]', link => { link.href = apk.browser_download_url; });
    each('[data-notes]', link => { link.href = release.html_url; });
    each('[data-version]', text => { text.textContent = version; });
    each('[data-size]', text => { text.textContent = `${(apk.size / 1024 / 1024).toFixed(1)} MB`; });
    const hash = /^sha256:([0-9a-f]{64})$/.exec(apk.digest || '');
    each('[data-hash]', text => { if (hash) text.textContent = hash[1]; else text.closest('details').hidden = true; });
    const [major, minor = 0] = version.split('.').map(Number);
    if (major > 1 || minor >= 3) each('[data-until-1-3]', note => note.remove());
  })
  .catch(() => {});
