// EX-AETHER:BEGIN (blok otomatis EX AETHER 1.2.0, dihapus saat uninstall; jangan diedit)
(function () {
  try {
    var gray = { 50: '#f3f7ff', 100: '#e6eeff', 200: '#c4d6fb', 300: '#9bb3e6', 400: '#6f90d4', 500: '#4366ad', 600: '#2a4177', 700: '#172853', 800: '#0b1636', 900: '#08122b' };
    var primary = { 50: '#eef5ff', 100: '#d8e8ff', 200: '#b0d0ff', 300: '#80b5ff', 400: '#58a0ff', 500: '#3a86ff', 600: '#2468f2', 700: '#1a53cf', 800: '#173fa0', 900: '#173680' };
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
