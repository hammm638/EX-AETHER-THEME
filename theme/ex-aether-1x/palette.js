// EX-AETHER:BEGIN (blok otomatis EX AETHER 1.2.0, dihapus saat uninstall; jangan diedit)
(function () {
  try {
    var gray = { 50: '#f3f7ff', 100: '#e3ecff', 200: '#c3d3f5', 300: '#92a8d4', 400: '#6a82b3', 500: '#44598a', 600: '#263a66', 700: '#172853', 800: '#0f1c3d', 900: '#08122b' };
    var primary = { 50: '#eaf3ff', 100: '#d2e6ff', 200: '#a8cdff', 300: '#74adff', 400: '#4d94ff', 500: '#2f7bff', 600: '#1d63f0', 700: '#174fcc', 800: '#173fa0', 900: '#173680' };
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
