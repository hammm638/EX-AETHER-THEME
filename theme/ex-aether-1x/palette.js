// EX-AETHER:BEGIN (blok otomatis EX AETHER 1.2.0, dihapus saat uninstall; jangan diedit)
(function () {
  try {
    var gray = { 50: '#f3f7ff', 100: '#e6eeff', 200: '#c9d8f7', 300: '#9db2dc', 400: '#6f88ba', 500: '#4a6091', 600: '#2a3f6d', 700: '#172853', 800: '#0f1c3d', 900: '#08122b' };
    var primary = { 50: '#eef5ff', 100: '#d8e8ff', 200: '#b0d0ff', 300: '#7db3ff', 400: '#5199ff', 500: '#2f7bff', 600: '#1d63f0', 700: '#174fcc', 800: '#173fa0', 900: '#173680' };
    var cfg = module.exports || {};
    var th = cfg.theme || {};
    var sets = [th.extend && th.extend.colors, th.colors];
    sets.forEach(function (t) {
      if (!t || typeof t !== 'object') return;
      ['gray', 'neutral'].forEach(function (k) { if (t[k]) t[k] = Object.assign({}, gray); });
      ['primary', 'cyan'].forEach(function (k) { if (t[k]) t[k] = Object.assign({}, primary); });
      if (t.black) t.black = '#050b1f';
    });
  } catch (e) { /* konfigurasi tidak dikenali: tidak ada perubahan */ }
})();
// EX-AETHER:END
