/**
 * SecretSnap static site i18n (i18next + HTTP backend, no bundler).
 * Detects language from URL path, ?lang=, localStorage, or browser; falls back to English.
 */
(function () {
  'use strict';

  var SUPPORTED_LANGS = [
    'en',
    'zh-Hans',
    'zh-Hant',
    'ja',
    'ko',
    'de',
    'fr',
    'es',
    'pt',
    'it',
    'ru',
    'vi',
    'th',
    'hi',
    'bn',
    'pa',
    'mr',
    'ml',
    'ta',
    'te',
    'kn',
    'gu',
    'or',
    'pl',
    'nl',
    'cs',
    'hr',
    'ro',
    'sv',
    'sk',
    'sl',
    'uk',
    'el',
    'hu',
    'da',
    'fi',
    'nb',
    'ca',
    'tr',
    'ms',
    'id'
  ];
  var LANG_LABELS = {
    'en': 'English',
    'zh-Hans': '简体中文',
    'zh-Hant': '繁體中文',
    'ja': '日本語',
    'ko': '한국어',
    'de': 'Deutsch',
    'fr': 'Français',
    'es': 'Español',
    'pt': 'Português',
    'it': 'Italiano',
    'ru': 'Русский',
    'vi': 'Tiếng Việt',
    'th': 'ไทย',
    'hi': 'हिन्दी',
    'bn': 'বাংলা',
    'pa': 'ਪੰਜਾਬੀ',
    'mr': 'मराठी',
    'ml': 'മലയാളം',
    'ta': 'தமிழ்',
    'te': 'తెలుగు',
    'kn': 'ಕನ್ನಡ',
    'gu': 'ગુજરાતી',
    'or': 'ଓଡ଼ିଆ',
    'pl': 'Polski',
    'nl': 'Nederlands',
    'cs': 'Čeština',
    'hr': 'Hrvatski',
    'ro': 'Română',
    'sv': 'Svenska',
    'sk': 'Slovenčina',
    'sl': 'Slovenščina',
    'uk': 'Українська',
    'el': 'Ελληνικά',
    'hu': 'Magyar',
    'da': 'Dansk',
    'fi': 'Suomi',
    'nb': 'Norsk',
    'ca': 'Català',
    'tr': 'Türkçe',
    'ms': 'Bahasa Melayu',
    'id': 'Bahasa Indonesia'
  };
  var DEFAULT_LANG = 'en';
  var STORAGE_KEY = 'secretsnap.lang';
  var SCROLL_TOP_KEY = 'secretsnap.scrollTop';
  var SCREENSHOT_FALLBACK_LANG = 'en';
  var SCREENSHOT_SLOTS = ['web-01', 'web-02', 'web-03', 'web-04'];

  var PAGE_ROUTES = ['', 'features', 'support', 'privacy', 'terms'];

  function normalizeLang(code) {
    if (!code) return DEFAULT_LANG;
    var c = String(code).trim().replace('_', '-');
    if (SUPPORTED_LANGS.indexOf(c) !== -1) return c;
    var base = c.split('-')[0].toLowerCase();
    if (base === 'zh') {
      if (/hans|cn|sg/i.test(c)) {
        return SUPPORTED_LANGS.indexOf('zh-Hans') !== -1 ? 'zh-Hans' : DEFAULT_LANG;
      }
      if (/hant|tw|hk|mo/i.test(c)) {
        return SUPPORTED_LANGS.indexOf('zh-Hant') !== -1 ? 'zh-Hant' : DEFAULT_LANG;
      }
    }
    if (SUPPORTED_LANGS.indexOf(base) !== -1) return base;
    return DEFAULT_LANG;
  }

  function stripLocalePrefix(pathname) {
    var parts = pathname.replace(/\/+$/, '').split('/').filter(Boolean);
    if (parts.length && SUPPORTED_LANGS.indexOf(parts[0]) !== -1 && parts[0] !== DEFAULT_LANG) {
      parts.shift();
    }
    return '/' + parts.join('/');
  }

  function detectLanguage() {
    var params = new URLSearchParams(window.location.search);
    var q = params.get('lang');
    if (q) return normalizeLang(q);

    var parts = window.location.pathname.replace(/\/+$/, '').split('/').filter(Boolean);
    if (parts.length && SUPPORTED_LANGS.indexOf(parts[0]) !== -1) {
      return parts[0];
    }

    try {
      var stored = localStorage.getItem(STORAGE_KEY);
      if (stored) return normalizeLang(stored);
    } catch (e) { /* private browsing */ }

    if (navigator.languages && navigator.languages.length) {
      for (var i = 0; i < navigator.languages.length; i++) {
        var guess = normalizeLang(navigator.languages[i]);
        if (guess !== DEFAULT_LANG || navigator.languages[i].toLowerCase().indexOf('en') === 0) {
          if (SUPPORTED_LANGS.indexOf(guess) !== -1) return guess;
        }
      }
    }
    return normalizeLang(navigator.language);
  }

  function localizedPath(path, lng) {
    var clean = path.charAt(0) === '/' ? path : '/' + path;
    if (lng === DEFAULT_LANG) return clean === '//' ? '/' : clean;
    if (clean === '/') return '/' + lng + '/';
    return '/' + lng + clean;
  }

  function currentPageName() {
    var path = stripLocalePrefix(window.location.pathname);
    if (path === '/' || path === '/index.html') return 'home';
    var segment = path.replace(/^\//, '').replace(/\/index\.html$/, '').split('/')[0];
    return PAGE_ROUTES.indexOf(segment) !== -1 && segment ? segment : 'home';
  }

  function parseLinks(el) {
    var raw = el.getAttribute('data-i18n-links');
    if (!raw) return [];
    try {
      var links = JSON.parse(raw);
      return links.map(function (link) {
        return {
          href: localizedPath(link.href || '/', window.i18nLang),
          external: !!link.external,
          mailto: link.mailto || null
        };
      });
    } catch (e) {
      return [];
    }
  }

  function renderRichText(text, links) {
    return text.replace(/<(\d+)>(.*?)<\/\1>/g, function (_, idx, label) {
      var link = links[parseInt(idx, 10) - 1];
      if (!link) return label;
      if (link.mailto) {
        var mailLabel = label && label.trim() ? label : link.mailto;
        return '<a href="mailto:' + link.mailto + '">' + mailLabel + '</a>';
      }
      var hrefLabel = label && label.trim() ? label : (link.href || '');
      var attrs = link.external ? ' rel="noopener" target="_blank"' : '';
      return '<a href="' + link.href + '"' + attrs + '>' + hrefLabel + '</a>';
    });
  }

  function screenshotLang(lng) {
    lng = normalizeLang(lng);
    if (lng === DEFAULT_LANG) return SCREENSHOT_FALLBACK_LANG;
    return lng;
  }

  function screenshotSrc(slot, lng) {
    var lang = screenshotLang(lng);
    return '/assets/screenshots/' + lang + '/' + slot + '.jpg';
  }

  function applyScreenshotSources() {
    var lng = window.i18nLang || DEFAULT_LANG;
    document.querySelectorAll('[data-i18n-screenshot]').forEach(function (img) {
      var slot = img.getAttribute('data-i18n-screenshot');
      if (!slot) return;
      img.setAttribute('src', screenshotSrc(slot, lng));
    });
  }

  function populateLangSwitcher() {
    var select = document.getElementById('lang-switcher');
    if (!select) return;
    select.innerHTML = '';
    SUPPORTED_LANGS.forEach(function (lng) {
      var opt = document.createElement('option');
      opt.value = lng;
      opt.textContent = LANG_LABELS[lng] || lng;
      select.appendChild(opt);
    });
    if (window.i18nLang && SUPPORTED_LANGS.indexOf(window.i18nLang) !== -1) {
      select.value = window.i18nLang;
    }
  }

  function applyTranslations() {
    var t = i18next.t.bind(i18next);
    var page = document.body.getAttribute('data-page') || currentPageName();

    document.querySelectorAll('[data-i18n]').forEach(function (el) {
      var key = el.getAttribute('data-i18n');
      if (!key) return;
      el.textContent = t(key);
    });

    document.querySelectorAll('[data-i18n-html]').forEach(function (el) {
      var key = el.getAttribute('data-i18n-html');
      if (!key) return;
      el.innerHTML = renderRichText(t(key), parseLinks(el));
    });

    document.querySelectorAll('[data-i18n-attr]').forEach(function (el) {
      el.getAttribute('data-i18n-attr').split(';').forEach(function (pair) {
        var bits = pair.split(':');
        if (bits.length < 2) return;
        var attr = bits[0].trim();
        var key = bits.slice(1).join(':').trim();
        el.setAttribute(attr, t(key));
      });
    });

    document.querySelectorAll('[data-i18n-placeholder]').forEach(function (el) {
      el.setAttribute('placeholder', t(el.getAttribute('data-i18n-placeholder')));
    });

    var titleKey = 'meta.' + page + '.title';
    if (i18next.exists(titleKey)) {
      document.title = t(titleKey);
    }

    var descKey = 'meta.' + page + '.description';
    var descEl = document.querySelector('meta[name="description"]');
    if (descEl && i18next.exists(descKey)) {
      descEl.setAttribute('content', t(descKey));
    }

    var ogTitle = document.querySelector('meta[property="og:title"]');
    var ogTitleKey = 'meta.' + page + '.ogTitle';
    if (ogTitle && i18next.exists(ogTitleKey)) {
      ogTitle.setAttribute('content', t(ogTitleKey));
    } else if (ogTitle && i18next.exists(titleKey)) {
      ogTitle.setAttribute('content', t(titleKey));
    }

    var ogDesc = document.querySelector('meta[property="og:description"]');
    var ogDescKey = 'meta.' + page + '.ogDescription';
    if (ogDesc && i18next.exists(ogDescKey)) {
      ogDesc.setAttribute('content', t(ogDescKey));
    } else if (ogDesc && i18next.exists(descKey)) {
      ogDesc.setAttribute('content', t(descKey));
    }

    document.documentElement.lang = window.i18nLang;

    document.querySelectorAll('[data-i18n-href]').forEach(function (el) {
      var route = el.getAttribute('data-i18n-href');
      el.setAttribute('href', localizedPath(route, window.i18nLang));
    });

    document.querySelectorAll('.nav-links a[data-nav]').forEach(function (el) {
      var route = el.getAttribute('data-nav');
      var href = localizedPath(route === 'home' ? '/' : '/' + route, window.i18nLang);
      el.setAttribute('href', href);
      var path = stripLocalePrefix(window.location.pathname);
      var active = (route === 'home' && (path === '/' || path === '/index.html')) ||
        (route !== 'home' && path.indexOf('/' + route) === 0);
      el.classList.toggle('active', active);
    });

    populateLangSwitcher();
    applyScreenshotSources();

    if (typeof window.__secretsnapUpdateBackToTopLabel === 'function') {
      window.__secretsnapUpdateBackToTopLabel();
    }
    setNavOpen(false);

    document.body.classList.remove('i18n-pending');
    document.body.classList.add('i18n-ready');
  }

  function persistLanguage(lng) {
    try {
      localStorage.setItem(STORAGE_KEY, lng);
    } catch (e) { /* ignore */ }
  }

  function switchLanguage(lng) {
    lng = normalizeLang(lng);
    if (lng === window.i18nLang) return;
    persistLanguage(lng);
    closeNav();
    var path = stripLocalePrefix(window.location.pathname);
    var pagePath = path === '/index.html' ? '/' : path;
    var nextUrl = localizedPath(pagePath, lng) + window.location.search.replace(/[?&]lang=[^&]+&?/, '?').replace(/\?$/, '');
    try {
      sessionStorage.setItem(SCROLL_TOP_KEY, '1');
    } catch (e) { /* ignore */ }
    document.body.classList.add('i18n-switching');
    window.setTimeout(function () {
      window.location.href = nextUrl;
    }, 150);
  }

  function restoreScrollAfterLanguageSwitch() {
    try {
      if (sessionStorage.getItem(SCROLL_TOP_KEY)) {
        sessionStorage.removeItem(SCROLL_TOP_KEY);
        window.scrollTo({ top: 0, behavior: 'smooth' });
      }
    } catch (e) { /* ignore */ }
  }

  function setNavOpen(open) {
    var nav = document.querySelector('.site-nav');
    var toggle = document.querySelector('.nav-toggle');
    var backdrop = document.querySelector('.nav-backdrop');
    if (!nav || !toggle) return;
    nav.classList.toggle('is-open', open);
    toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
    if (backdrop) {
      backdrop.hidden = !open;
    }
    document.body.classList.toggle('nav-open', open);
    if (open && i18next && i18next.exists('nav.closeMenu')) {
      toggle.setAttribute('aria-label', i18next.t('nav.closeMenu'));
    } else if (i18next && i18next.exists('nav.menu')) {
      toggle.setAttribute('aria-label', i18next.t('nav.menu'));
    }
  }

  function closeNav() {
    setNavOpen(false);
  }

  function toggleNav() {
    var nav = document.querySelector('.site-nav');
    setNavOpen(!(nav && nav.classList.contains('is-open')));
  }

  function initSiteNav() {
    var toggle = document.querySelector('.nav-toggle');
    var backdrop = document.querySelector('.nav-backdrop');
    if (toggle) {
      toggle.addEventListener('click', toggleNav);
    }
    if (backdrop) {
      backdrop.addEventListener('click', closeNav);
    }
    document.querySelectorAll('.nav-links a').forEach(function (link) {
      link.addEventListener('click', closeNav);
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape') closeNav();
    });
    window.addEventListener('resize', function () {
      if (window.innerWidth >= 768) closeNav();
    });
  }

  function initBackToTop() {
    var btn = document.createElement('button');
    btn.type = 'button';
    btn.className = 'back-to-top';
    btn.setAttribute('aria-label', 'Back to top');
    btn.innerHTML = '&#8593;';

    function updateLabel() {
      if (i18next && i18next.exists('nav.backToTop')) {
        btn.setAttribute('aria-label', i18next.t('nav.backToTop'));
      }
    }

    function onScroll() {
      var show = window.scrollY > 400;
      btn.classList.toggle('is-visible', show);
    }

    document.body.appendChild(btn);
    btn.addEventListener('click', function () {
      window.scrollTo({ top: 0, behavior: 'smooth' });
    });

    window.addEventListener('scroll', onScroll, { passive: true });
    onScroll();
    updateLabel();
    window.__secretsnapUpdateBackToTopLabel = updateLabel;
  }

  window.SecretSnapI18n = {
    supportedLangs: SUPPORTED_LANGS,
    defaultLang: DEFAULT_LANG,
    detectLanguage: detectLanguage,
    localizedPath: localizedPath,
    switchLanguage: switchLanguage,
    currentPageName: currentPageName
  };

  document.addEventListener('DOMContentLoaded', function () {
    document.body.classList.add('i18n-pending');
    restoreScrollAfterLanguageSwitch();
    initSiteNav();
    initBackToTop();

    var lang = detectLanguage();
    window.i18nLang = lang;
    persistLanguage(lang);
    populateLangSwitcher();

    i18next
      .use(i18nextHttpBackend)
      .init({
        lng: lang,
        fallbackLng: DEFAULT_LANG,
        supportedLngs: SUPPORTED_LANGS,
        load: 'currentOnly',
        ns: ['translation'],
        defaultNS: 'translation',
        backend: {
          loadPath: '/locales/{{lng}}.json'
        },
        interpolation: {
          escapeValue: false
        },
        returnEmptyString: false
      }, function (err) {
        if (err) {
          console.error('i18n init failed', err);
          document.body.classList.remove('i18n-pending');
          return;
        }
        applyTranslations();

        var select = document.getElementById('lang-switcher');
        if (select) {
          select.addEventListener('change', function () {
            switchLanguage(select.value);
          });
        }
      });
  });
})();
