(function () {
  const root = document.documentElement;
  const body = document.body;
  const header = document.getElementById('header');

  /* Header style + TOP button on scroll */
  const onScroll = () => {
    const y = window.scrollY;
    header.classList.toggle('is-scrolled', y > 40);
    body.classList.toggle('show-top', y > window.innerHeight * 0.8);
  };
  onScroll();
  window.addEventListener('scroll', onScroll, { passive: true });

  /* Mobile drawer: build accordion groups from desktop GNB */
  const toggle = document.querySelector('.menu-toggle');
  const drawer = document.getElementById('drawer');
  const groupsWrap = drawer.querySelector('.drawer__groups');

  document.querySelectorAll('.gnb .has-sub').forEach((li) => {
    const title = li.querySelector(':scope > a').textContent.trim();
    const links = [...li.querySelectorAll('.sub a')]
      .map((a) => `<li><a href="${a.getAttribute('href')}">${a.textContent}</a></li>`)
      .join('');
    const group = document.createElement('div');
    group.className = 'drawer__group';
    group.innerHTML = `<button type="button" aria-expanded="false">${title}</button><ul><div>${links}</div></ul>`;
    groupsWrap.appendChild(group);
  });

  groupsWrap.addEventListener('click', (e) => {
    const btn = e.target.closest('button');
    if (!btn) return;
    const g = btn.parentElement;
    const open = g.classList.toggle('is-open');
    btn.setAttribute('aria-expanded', open);
  });

  const setMenu = (open) => {
    body.classList.toggle('menu-open', open);
    toggle.setAttribute('aria-expanded', open);
    const ko = (root.lang || 'ko').startsWith('ko');
    toggle.setAttribute('aria-label', open ? (ko ? '메뉴 닫기' : 'Close menu') : (ko ? '메뉴 열기' : 'Open menu'));
    drawer.setAttribute('aria-hidden', !open);
  };
  toggle.addEventListener('click', () => setMenu(!body.classList.contains('menu-open')));
  drawer.addEventListener('click', (e) => { if (e.target.closest('a')) setMenu(false); });
  window.addEventListener('resize', () => { if (window.innerWidth > 1080) setMenu(false); });
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') setMenu(false); });

  /* Language dropdown */
  const lang = document.querySelector('.lang');
  const langBtn = lang.querySelector('.lang__btn');
  langBtn.addEventListener('click', (e) => {
    e.stopPropagation();
    const open = lang.classList.toggle('is-open');
    langBtn.setAttribute('aria-expanded', open);
  });
  document.addEventListener('click', () => {
    lang.classList.remove('is-open');
    langBtn.setAttribute('aria-expanded', false);
  });

  /* FAQ: only one open at a time */
  const accs = document.querySelectorAll('.acc');
  accs.forEach((d) => d.addEventListener('toggle', () => {
    if (d.open) accs.forEach((o) => { if (o !== d) o.open = false; });
  }));

  /* Sub page: table-of-contents highlight */
  const tocLinks = [...document.querySelectorAll('.toc a[href^="#"]')];
  if (tocLinks.length && 'IntersectionObserver' in window) {
    const map = new Map(tocLinks.map((a) => [document.querySelector(a.getAttribute('href')), a]));
    const spy = new IntersectionObserver((entries) => {
      entries.forEach((en) => {
        if (!en.isIntersecting) return;
        tocLinks.forEach((a) => a.classList.remove('is-active'));
        const link = map.get(en.target);
        if (link) link.classList.add('is-active');
      });
    }, { rootMargin: '-35% 0px -60% 0px' });
    map.forEach((_, sec) => sec && spy.observe(sec));
  }

  /* Sub nav: keep the current tab visible on narrow screens */
  const cur = document.querySelector('.subnav [aria-current="page"]');
  if (cur) cur.parentElement.parentElement.scrollLeft = cur.offsetLeft - 20;

  /* Scroll reveal (staggered within the same parent) */
  if (!('IntersectionObserver' in window)) { root.classList.add('no-js'); return; }
  const io = new IntersectionObserver((entries) => {
    entries.forEach((entry) => {
      if (!entry.isIntersecting) return;
      const el = entry.target;
      const siblings = [...el.parentElement.children].filter((c) => c.classList.contains('reveal'));
      el.style.transitionDelay = `${Math.min(siblings.indexOf(el), 6) * 70}ms`;
      el.classList.add('is-in');
      io.unobserve(el);
    });
  }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });
  document.querySelectorAll('.reveal').forEach((el) => io.observe(el));
})();
