(() => {
  let popup, session;
  const optionalStorage = action => { try { action(); } catch { return false; } return true; };
  const returnKey = 'aprueba:checkout-return';
  const sessionKey = 'aprueba:checkout-session';
  const allowed = value => {
    try {
      const url = new URL(value);
      return url.protocol === 'https:' && url.hostname === 'www.sandbox.paypal.com' && !url.username && !url.password;
    } catch { return false; }
  };
  const returned = data => {
    if (!session || data?.session !== session || Date.now() - data.at > 60000 || data.at > Date.now() + 5000) return;
    window.dispatchEvent(new CustomEvent('aprueba:checkout-return', {detail: {cancelled: data.cancelled === true}}));
  };
  window.apruebaCheckout = {
    prepare(locale) {
      optionalStorage(() => localStorage.setItem('aprueba:checkout-locale', ['en', 'es'].includes(locale) ? locale : document.documentElement.lang === 'en' ? 'en' : 'es'));
      if (popup && !popup.closed) { popup.focus(); return true; }
      session ||= typeof crypto !== 'undefined' && crypto.randomUUID ? crypto.randomUUID() : `${Date.now()}-${Math.random()}`;
      optionalStorage(() => sessionStorage.setItem(sessionKey, session));
      const width = 500, height = Math.min(760, screen.availHeight - 60);
      popup = window.open(`/paypal-return.html?result=opening&session=${encodeURIComponent(session)}`, 'aprueba-paypal', `popup=yes,width=${width},height=${height},left=${Math.max(0, Math.round(screenX + (outerWidth - width) / 2))},top=${Math.max(0, Math.round(screenY + (outerHeight - height) / 2))}`);
      return !!popup;
    },
    sessionId() { return session || null; },
    navigate(url) { if (!allowed(url) || !popup || popup.closed) return false; popup.location.href = url; popup.focus(); return true; },
    open(url) { return this.prepare() && this.navigate(url); },
    close() {
      if (popup && !popup.closed) popup.close();
      popup = null;
      session = null;
      optionalStorage(() => sessionStorage.removeItem(sessionKey));
    },
  };
  window.addEventListener('storage', event => {
    if (event.key !== returnKey || !event.newValue) return;
    try { returned(JSON.parse(event.newValue)); } catch { return; }
  });
  window.addEventListener('message', event => {
    if (event.origin !== location.origin || event.source !== popup || event.data?.type !== 'aprueba:paypal-return') return;
    window.dispatchEvent(new CustomEvent('aprueba:checkout-return', {detail: {cancelled: event.data.cancelled === true}}));
  });
})();
