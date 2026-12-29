// Apply the saved choice before the first paint. An unset choice follows the OS.
const root = document.documentElement;
try {
  const saved = localStorage.getItem('themeState');
  if (saved !== null) root.dataset.theme = saved === 'true' ? 'nord' : 'dim';
} catch {
  // Storage can be unavailable in private browsing.
}

document.addEventListener('DOMContentLoaded', () => {
  const checkbox = document.getElementById('themeController');
  const dark = matchMedia('(prefers-color-scheme: dark)');
  function syncTheme() {
    checkbox.checked = root.dataset.theme ? root.dataset.theme === 'nord' : !dark.matches;
  }
  syncTheme();
  dark.addEventListener('change', syncTheme);
  checkbox.addEventListener('change', () => {
    root.dataset.theme = checkbox.checked ? 'nord' : 'dim';
    try {
      localStorage.setItem('themeState', String(checkbox.checked));
    } catch {
      // The choice still applies until the next navigation.
    }
  });
});
