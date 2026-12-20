(function () {
  'use strict';

  var config = window.__POKOPDS_RUNTIME_CONFIG__ || {};
  var endpoint = String(config.matomoUrl || '').trim().replace(/\/+$/, '');
  var siteId = String(config.matomoSiteId || '').trim();
  var consentRequired = config.requireConsent !== false;
  var useCookies = config.useCookies === true;
  var consentKey = 'pokopds_analytics_consent';
  var consentPanel = document.getElementById('analytics-consent');
  var trackingStarted = false;

  function configured() {
    return Boolean(endpoint && siteId);
  }

  function readConsent() {
    var match = document.cookie.split('; ').find(function (value) {
      return value.indexOf(consentKey + '=') === 0;
    });

    return match ? decodeURIComponent(match.slice(consentKey.length + 1)) : null;
  }

  function writeConsent(value) {
    var cookie = consentKey + '=' + encodeURIComponent(value) + '; path=/; max-age=15552000; SameSite=Lax';
    if (window.location.protocol === 'https:') cookie += '; Secure';
    document.cookie = cookie;
  }

  function clearMatomoCookies() {
    document.cookie.split('; ').forEach(function (cookie) {
      var name = cookie.split('=')[0];
      if (name.indexOf('_pk_') !== 0 && name.indexOf('_mtm') !== 0) return;
      document.cookie = name + '=; path=/; max-age=0; SameSite=Lax';
    });
  }

  function showConsent() {
    if (!configured() || !consentPanel) return;
    consentPanel.hidden = false;
  }

  function hideConsent() {
    if (consentPanel) consentPanel.hidden = true;
  }

  function trackEvent(category, action, name) {
    if (!trackingStarted) return;
    window._paq.push(['trackEvent', category, action, name || '']);
  }

  function bindTracking() {
    document.querySelectorAll('[data-track]').forEach(function (element) {
      element.addEventListener('click', function () {
        trackEvent('CTA', 'click', element.dataset.track);
      });
    });

    if (!('IntersectionObserver' in window)) return;
    var observed = new Set();
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        var section = entry.target.dataset.section;
        if (!entry.isIntersecting || observed.has(section)) return;
        observed.add(section);
        trackEvent('Section', 'view', section);
        observer.unobserve(entry.target);
      });
    }, { threshold: 0.45 });

    document.querySelectorAll('[data-section]').forEach(function (section) {
      observer.observe(section);
    });
  }

  function startTracking() {
    if (!configured() || trackingStarted) return;
    trackingStarted = true;

    var queue = window._paq = window._paq || [];
    queue.push(['setTrackerUrl', endpoint + '/matomo.php']);
    queue.push(['setSiteId', siteId]);
    queue.push(['setDoNotTrack', true]);
    if (!useCookies) queue.push(['disableCookies']);
    queue.push(['enableLinkTracking']);
    queue.push(['trackPageView']);

    var script = document.createElement('script');
    script.async = true;
    script.src = endpoint + '/matomo.js';
    script.dataset.pokopdsMatomo = 'true';
    document.head.appendChild(script);
  }

  document.querySelectorAll('[data-consent-open]').forEach(function (button) {
    button.addEventListener('click', showConsent);
  });

  var accept = document.querySelector('[data-consent-accept]');
  var reject = document.querySelector('[data-consent-reject]');
  if (accept) accept.addEventListener('click', function () {
    writeConsent('accepted');
    hideConsent();
    startTracking();
  });
  if (reject) reject.addEventListener('click', function () {
    writeConsent('rejected');
    clearMatomoCookies();
    hideConsent();
    if (trackingStarted) window.location.reload();
  });

  bindTracking();
  if (!configured()) return;
  if (!consentRequired || readConsent() === 'accepted') {
    startTracking();
  } else if (readConsent() !== 'rejected') {
    showConsent();
  }
}());
