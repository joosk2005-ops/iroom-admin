/* Google Analytics 4 — 실제 사이트(iroom-admin.com)에서만 수집 */
(function () {
  var id = 'G-CT68RKB1N0';
  if (!/(^|\.)iroom-admin\.com$/.test(location.hostname)) return;
  var s = document.createElement('script');
  s.async = true;
  s.src = 'https://www.googletagmanager.com/gtag/js?id=' + id;
  document.head.appendChild(s);
  window.dataLayer = window.dataLayer || [];
  window.gtag = function () { window.dataLayer.push(arguments); };
  window.gtag('js', new Date());
  window.gtag('config', id);
})();
