// EX-AETHER:BEGIN (blok otomatis EX AETHER 1.1.0, dihapus saat uninstall; jangan diedit)
(function () {
  try {
    var gray = { 50: '#f5f8fd', 100: '#e8edf7', 200: '#c9d3e6', 300: '#9aa8bd', 400: '#74849f', 500: '#4a5c7b', 600: '#2c3e5c', 700: '#1a2740', 800: '#121c30', 900: '#0b1220' };
    var primary = { 50: '#eff5ff', 100: '#dbe8ff', 200: '#bfd6ff', 300: '#93baff', 400: '#6b9cff', 500: '#4a82f5', 600: '#2563eb', 700: '#1d4fd0', 800: '#1e40a6', 900: '#1e3a85' };
    var cfg = module.exports || {};
    var th = cfg.theme || {};
    var sets = [th.extend && th.extend.colors, th.colors];
    sets.forEach(function (t) {
      if (!t || typeof t !== 'object') return;
      ['gray', 'neutral'].forEach(function (k) { if (t[k]) t[k] = Object.assign({}, gray); });
      ['primary', 'cyan'].forEach(function (k) { if (t[k]) t[k] = Object.assign({}, primary); });
      if (t.black) t.black = '#080d18';
    });
  } catch (e) { /* konfigurasi tidak dikenali: tidak ada perubahan */ }
})();
// EX-AETHER:END
