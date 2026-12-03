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

  /* Messenger buttons: QR popup on desktop (and always for WeChat), open the app directly on phones */
  const langKey = root.lang === 'zh-TW' ? 'tw' : (root.lang || 'ko').slice(0, 2);
  const qrText = {
    ko: { scan: '휴대폰 카메라로 QR 코드를 스캔하세요', wechat: 'WeChat 앱에서 QR 코드를 스캔하세요', open: '앱으로 바로 열기', close: '닫기' },
    en: { scan: 'Scan the QR code with your phone camera', wechat: 'Scan the QR code in the WeChat app', open: 'Open in app', close: 'Close' },
    zh: { scan: '请用手机相机扫描二维码', wechat: '请在微信中扫描二维码', open: '在应用中打开', close: '关闭' },
    tw: { scan: '請用手機相機掃描 QR 碼', wechat: '請在微信中掃描 QR 碼', open: '在應用程式中開啟', close: '關閉' },
    ja: { scan: 'スマートフォンのカメラでQRコードを読み取ってください', wechat: 'WeChatアプリでQRコードを読み取ってください', open: 'アプリで開く', close: '閉じる' }
  }[langKey] || null;
  const isPhone = () => window.matchMedia('(max-width: 820px)').matches && 'ontouchstart' in window;
  let qrModal;
  const openQr = (a) => {
    const t = qrText || { scan: '', wechat: '', open: 'Open', close: 'Close' };
    const isWechat = a.classList.contains('msg--wechat');
    if (!qrModal) {
      qrModal = document.createElement('div');
      qrModal.className = 'qr-modal';
      qrModal.innerHTML = '<div class="qr-modal__box" role="dialog" aria-modal="true"><button type="button" class="qr-modal__close"></button><p class="qr-modal__title"></p><img class="qr-modal__img" alt="" width="240" height="240" /><p class="qr-modal__desc"></p><a class="btn btn--gold btn--block qr-modal__open" target="_blank" rel="noopener"></a></div>';
      document.body.appendChild(qrModal);
      qrModal.addEventListener('click', (e) => { if (e.target === qrModal || e.target.closest('.qr-modal__close')) qrModal.classList.remove('is-open'); });
      document.addEventListener('keydown', (e) => { if (e.key === 'Escape') qrModal.classList.remove('is-open'); });
    }
    const name = a.textContent.trim();
    qrModal.querySelector('.qr-modal__close').textContent = '×';
    qrModal.querySelector('.qr-modal__close').setAttribute('aria-label', t.close);
    qrModal.querySelector('.qr-modal__title').textContent = name;
    const img = qrModal.querySelector('.qr-modal__img');
    img.src = a.dataset.qr; img.alt = name + ' QR';
    qrModal.querySelector('.qr-modal__desc').textContent = isWechat ? t.wechat : t.scan;
    const open = qrModal.querySelector('.qr-modal__open');
    open.hidden = isWechat;
    open.href = a.href; open.textContent = t.open;
    qrModal.classList.add('is-open');
  };
  document.querySelectorAll('.msg[data-qr]').forEach((a) => a.addEventListener('click', (e) => {
    if (isPhone() && !a.classList.contains('msg--wechat')) return; // let the phone open the app
    e.preventDefault();
    openQr(a);
  }));

  /* Analytics events: phone, messenger and e-mail clicks count as contact attempts */
  const track = (name, params) => { if (typeof window.gtag === 'function') window.gtag('event', name, params); };
  document.addEventListener('click', (e) => {
    const a = e.target.closest('a');
    if (!a) return;
    const href = a.getAttribute('href') || '';
    if (href.startsWith('tel:')) track('contact_click', { method: 'phone' });
    else if (a.classList.contains('msg')) track('contact_click', { method: (a.className.match(/msg--(\w+)/) || [])[1] || 'messenger' });
    else if (href.startsWith('mailto:') && !a.matches('[data-consult], .cta__box .btn--gold')) track('contact_click', { method: 'email' });
  });

  /* Online consultation form (sent through Formspree to the office e-mail) */
  const FORM_ENDPOINT = 'https://formspree.io/f/mvkrppnb';
  const formText = {
    ko: {
      title: '온라인 무료상담 신청', lead: '남겨주신 내용을 확인한 뒤 행정사가 직접 연락드립니다. 상담 언어: 한국어 · English',
      name: '이름', nationality: '국적', email: '이메일', phone: '전화번호 또는 메신저 ID', prefer: '희망 연락 방법', field: '문의 분야', message: '문의 내용',
      messagePh: '현재 체류자격, 원하시는 업무, 일정 등을 적어 주시면 더 정확히 안내해 드립니다.',
      fields: ['외국인투자 · 외환', '출입국 · 비자', '동물인허가', '의료 · 요양', '보훈 · 복지', '법인행정', '기타'],
      prefers: ['이메일', '전화', 'KakaoTalk', 'WhatsApp', 'LINE', 'WeChat'],
      consent: '[필수] 개인정보 수집·이용에 동의합니다.',
      consentDetail: '수집 항목: 이름, 국적, 이메일, 전화번호·메신저 ID, 문의 내용 / 목적: 상담 문의 확인 및 회신 / 보유 기간: 상담 완료 후 1년 뒤 파기. 접수 내용은 폼 전송 서비스(Formspree, 미국)를 거쳐 사무소 이메일로 전달됩니다. 동의하지 않으실 수 있으나, 이 경우 온라인 상담 신청이 어렵습니다.',
      needContact: '이메일 또는 전화번호·메신저 ID 중 하나는 입력해 주세요.',
      submit: '상담 신청하기', sending: '보내는 중…',
      done: '상담 신청이 접수되었습니다. 확인 후 남겨주신 연락처로 연락드리겠습니다.',
      fail: '전송에 실패했습니다. joosk1363@gmail.com 또는 메신저로 문의해 주세요.', close: '닫기', required: '필수'
    },
    en: {
      title: 'Request a Free Consultation', lead: 'A licensed administrative agent will review your inquiry and contact you directly. Consultation in English and Korean.',
      name: 'Name', nationality: 'Nationality', email: 'Email', phone: 'Phone or messenger ID', prefer: 'Preferred contact method', field: 'Service', message: 'Your inquiry',
      messagePh: 'Your current visa status, what you need and your timeline help us give you an accurate answer.',
      fields: ['Foreign investment & FX', 'Immigration & visa', 'Animal licensing', 'Healthcare & care', 'Veterans & welfare', 'Corporate affairs', 'Other'],
      prefers: ['Email', 'Phone', 'KakaoTalk', 'WhatsApp', 'LINE', 'WeChat'],
      consent: '[Required] I agree to the collection and use of my personal information.',
      consentDetail: 'Items: name, nationality, email, phone/messenger ID, inquiry / Purpose: reviewing and replying to your inquiry / Retention: deleted 1 year after the consultation ends. Your inquiry is delivered to our office email through a form service (Formspree, USA). You may decline, but we then cannot accept an online request.',
      needContact: 'Please enter an email or a phone/messenger ID.',
      submit: 'Send request', sending: 'Sending…',
      done: 'Thank you. Your request has been received and we will contact you soon.',
      fail: 'Sending failed. Please email joosk1363@gmail.com or message us.', close: 'Close', required: 'required'
    },
    zh: {
      title: '在线免费咨询申请', lead: '行政士确认您的咨询内容后会亲自与您联系。咨询语言：韩语·英语 (Korean · English)。',
      name: '姓名', nationality: '国籍', email: '邮箱', phone: '电话或社交软件ID', prefer: '希望的联系方式', field: '咨询业务', message: '咨询内容',
      messagePh: '请写明目前的滞留资格、需要办理的业务和时间安排，以便我们更准确地答复。',
      fields: ['外商投资 · 外汇', '出入境 · 签证', '动物相关许可', '医疗 · 养老', '报勋 · 福利', '企业行政', '其他'],
      prefers: ['邮箱', '电话', 'KakaoTalk', 'WhatsApp', 'LINE', 'WeChat'],
      consent: '[必选] 同意收集和使用个人信息。',
      consentDetail: '收集项目：姓名、国籍、邮箱、电话/社交软件ID、咨询内容 / 目的：确认并回复咨询 / 保存期限：咨询结束1年后销毁。咨询内容经表单服务(Formspree，美国)发送至事务所邮箱。您可以不同意，但将无法在线申请咨询。',
      needContact: '请至少填写邮箱或电话/社交软件ID其中一项。',
      submit: '提交咨询', sending: '发送中…',
      done: '咨询申请已提交。确认后我们会通过您留下的联系方式与您联系。',
      fail: '发送失败。请发送邮件至 joosk1363@gmail.com 或通过社交软件联系我们。', close: '关闭', required: '必填'
    },
    tw: {
      title: '線上免費諮詢申請', lead: '行政士確認您的諮詢內容後會親自與您聯繫。諮詢語言：韓語·英語 (Korean · English)。',
      name: '姓名', nationality: '國籍', email: '電子郵件', phone: '電話或通訊軟體 ID', prefer: '希望的聯繫方式', field: '諮詢業務', message: '諮詢內容',
      messagePh: '請寫明目前的居留身分、需要辦理的業務和時程，以便我們更準確地答覆。',
      fields: ['外商投資 · 外匯', '出入境 · 簽證', '動物相關許可', '醫療 · 長照', '報勳 · 福利', '企業行政', '其他'],
      prefers: ['電子郵件', '電話', 'KakaoTalk', 'WhatsApp', 'LINE', 'WeChat'],
      consent: '[必選] 同意蒐集及使用個人資料。',
      consentDetail: '蒐集項目：姓名、國籍、電子郵件、電話/通訊軟體 ID、諮詢內容 / 目的：確認並回覆諮詢 / 保存期限：諮詢結束1年後銷毀。諮詢內容經表單服務(Formspree，美國)傳送至事務所信箱。您可以不同意，但將無法線上申請諮詢。',
      needContact: '請至少填寫電子郵件或電話/通訊軟體 ID 其中一項。',
      submit: '送出諮詢', sending: '傳送中…',
      done: '諮詢申請已送出。確認後我們會透過您留下的聯繫方式與您聯繫。',
      fail: '傳送失敗。請寄信至 joosk1363@gmail.com 或透過通訊軟體聯繫我們。', close: '關閉', required: '必填'
    },
    ja: {
      title: 'オンライン無料相談のお申し込み', lead: '内容を確認のうえ、行政士が直接ご連絡します。ご相談言語：韓国語・英語 (Korean · English)。',
      name: 'お名前', nationality: '国籍', email: 'メールアドレス', phone: '電話番号またはメッセンジャーID', prefer: 'ご希望の連絡方法', field: 'ご相談分野', message: 'ご相談内容',
      messagePh: '現在の在留資格、ご希望の手続き、スケジュールなどをご記入いただくと、より正確にご案内できます。',
      fields: ['外国人投資 · 外為', '出入国 · ビザ', '動物関連許認可', '医療 · 介護', '報勲 · 福祉', '法人行政', 'その他'],
      prefers: ['メール', '電話', 'KakaoTalk', 'WhatsApp', 'LINE', 'WeChat'],
      consent: '[必須] 個人情報の収集・利用に同意します。',
      consentDetail: '収集項目：お名前、国籍、メールアドレス、電話番号・メッセンジャーID、ご相談内容 / 目的：お問い合わせの確認と返信 / 保有期間：相談終了から1年後に破棄。お問い合わせ内容はフォーム送信サービス(Formspree、米国)を経由して事務所のメールに届きます。同意しないこともできますが、その場合オンラインでのお申し込みはできません。',
      needContact: 'メールアドレスまたは電話番号・メッセンジャーIDのいずれかをご入力ください。',
      submit: '相談を申し込む', sending: '送信中…',
      done: 'お申し込みを受け付けました。確認のうえ、ご入力の連絡先にご連絡します。',
      fail: '送信できませんでした。joosk1363@gmail.com またはメッセンジャーでお問い合わせください。', close: '閉じる', required: '必須'
    }
  };
  const ft = formText[langKey] || formText.en;
  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  let consultModal;
  const buildConsult = () => {
    const opt = (list) => list.map((v) => `<option>${esc(v)}</option>`).join('');
    const req = `<span class="req" aria-hidden="true">*</span>`;
    consultModal = document.createElement('div');
    consultModal.className = 'qr-modal consult-modal';
    consultModal.innerHTML = `
      <div class="qr-modal__box consult" role="dialog" aria-modal="true" aria-labelledby="consult-title">
        <button type="button" class="qr-modal__close" aria-label="${esc(ft.close)}">×</button>
        <form class="consult__form" novalidate>
          <p class="consult__title" id="consult-title">${esc(ft.title)}</p>
          <p class="consult__lead">${esc(ft.lead)}</p>
          <div class="consult__grid">
            <label><span>${esc(ft.name)}${req}</span><input name="name" required autocomplete="name" /></label>
            <label><span>${esc(ft.nationality)}</span><input name="nationality" autocomplete="country-name" /></label>
            <label><span>${esc(ft.email)}</span><input name="email" type="email" autocomplete="email" /></label>
            <label><span>${esc(ft.phone)}</span><input name="phone" autocomplete="tel" /></label>
            <label><span>${esc(ft.prefer)}</span><select name="preferred_contact">${opt(ft.prefers)}</select></label>
            <label><span>${esc(ft.field)}</span><select name="service">${opt(ft.fields)}</select></label>
          </div>
          <label class="consult__full"><span>${esc(ft.message)}${req}</span><textarea name="message" rows="5" required placeholder="${esc(ft.messagePh)}"></textarea></label>
          <label class="consult__consent"><input type="checkbox" name="privacy_consent" value="yes" required /><span><b>${esc(ft.consent)}</b><small>${esc(ft.consentDetail)}</small></span></label>
          <input type="text" name="_gotcha" class="consult__trap" tabindex="-1" autocomplete="off" aria-hidden="true" />
          <p class="consult__msg" role="status" aria-live="polite"></p>
          <button type="submit" class="btn btn--gold btn--block">${esc(ft.submit)}</button>
        </form>
      </div>`;
    document.body.appendChild(consultModal);
    const close = () => consultModal.classList.remove('is-open');
    consultModal.addEventListener('click', (e) => { if (e.target === consultModal || e.target.closest('.qr-modal__close')) close(); });
    document.addEventListener('keydown', (e) => { if (e.key === 'Escape') close(); });

    const form = consultModal.querySelector('form');
    const msg = form.querySelector('.consult__msg');
    const btn = form.querySelector('button[type=submit]');
    form.addEventListener('submit', async (e) => {
      e.preventDefault();
      msg.className = 'consult__msg';
      if (!form.reportValidity()) return;
      if (!form.elements.email.value.trim() && !form.elements.phone.value.trim()) { msg.textContent = ft.needContact; msg.classList.add('is-error'); form.elements.email.focus(); return; }
      const data = new FormData(form);
      data.append('_subject', `[홈페이지 상담] ${form.elements['name'].value.trim()} · ${form.elements.service.value} (${root.lang || 'ko'})`);
      data.append('page', location.href);
      data.append('language', root.lang || 'ko');
      btn.disabled = true; btn.textContent = ft.sending; msg.textContent = '';
      try {
        const res = await fetch(FORM_ENDPOINT, { method: 'POST', body: data, headers: { Accept: 'application/json' } });
        if (!res.ok) throw new Error(res.status);
        form.reset();
        msg.textContent = ft.done; msg.classList.add('is-done');
        track('generate_lead', { method: 'consultation_form', service: data.get('service') });
      } catch (err) {
        msg.textContent = ft.fail; msg.classList.add('is-error');
      } finally {
        btn.disabled = false; btn.textContent = ft.submit;
      }
    });
  };
  const openConsult = () => {
    if (!consultModal) buildConsult();
    consultModal.classList.add('is-open');
    setTimeout(() => consultModal.querySelector('input[name=name]').focus(), 50);
    track('consultation_form_open', {});
  };
  document.querySelectorAll('[data-consult], .cta__box a.btn--gold[href^="mailto:"]').forEach((a) => a.addEventListener('click', (e) => { e.preventDefault(); openConsult(); }));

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
