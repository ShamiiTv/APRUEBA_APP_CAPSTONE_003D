(() => {
  const params = new URLSearchParams(location.search), result = params.get('result');
  const stored = (storage, key) => { try { return storage.getItem(key); } catch { return null; } };
  const optionalStorage = action => { try { action(); } catch { return false; } return true; };
  let locale;
  optionalStorage(() => { locale = localStorage.getItem('aprueba:checkout-locale') || localStorage.getItem('lang'); });
  const en = (locale || navigator.language || 'es').startsWith('en');
  document.documentElement.lang = en ? 'en' : 'es';
  const set = (id, es, english) => { document.getElementById(id).textContent = en ? english : es; };
  const sessionKey = 'aprueba:checkout-session';
  if (result === 'opening') {
    optionalStorage(() => sessionStorage.setItem(sessionKey, params.get('session') || ''));
    set('return-title', 'Conectando con PayPal', 'Connecting to PayPal');
    set('return-message', 'Estamos preparando tu suscripción.', 'We are preparing your subscription.');
    document.getElementById('return-link').hidden = true;
    set('return-help', 'Esta ventana se actualizará automáticamente.', 'This window will update automatically.');
    return;
  }
  const cancelled = result === 'cancel';
  const link = document.getElementById('return-link');
  if (params.get('target') === 'android') {
    set('return-title', 'Vuelve a la app Aprueba', 'Return to the Aprueba app');
    set('return-message', cancelled
      ? 'La app comprobará el estado de tu suscripción. Si no completaste el pago, podrás retomarlo allí.'
      : 'Comprobaremos tu suscripción dentro de la app, con tu sesión de Aprueba.', cancelled
      ? 'The app will check your subscription. You can resume an incomplete payment there.'
      : 'Your subscription will be checked in the app, using your Aprueba session.');
    set('return-link', 'Volver a la app Aprueba', 'Return to the Aprueba app');
    link.href = 'intent://app/plans?payment=return#Intent;scheme=aprueba;package=com.example.aprueba_app;end';
    set('return-help', 'Si no se abre automáticamente, toca el botón. No necesitas iniciar sesión en Aprueba desde este navegador.', 'If the app does not open automatically, tap the button. You do not need to sign in to Aprueba in this browser.');
    setTimeout(() => { location.href = link.href; }, 300);
    return;
  }
  const querySession = params.get('session');
  const session = /^[A-Za-z0-9._-]{16,100}$/.test(querySession || '') ? querySession : stored(sessionStorage, sessionKey);
  const popup = Boolean(window.opener || session || window.name === 'aprueba-paypal');
  set('return-title', cancelled ? 'Volviendo a Aprueba' : 'Estamos confirmando tu suscripción', cancelled ? 'Returning to Aprueba' : 'Confirming your subscription');
  set('return-message', cancelled ? 'Verificaremos el estado de tu suscripción. Si no completaste el pago, puedes retomarlo desde Aprueba.' : 'El resultado se actualizará en tu ventana original de Aprueba.', cancelled ? 'We will check your subscription status. If you did not complete payment, you can resume it in Aprueba.' : 'The result will update in your original Aprueba window.');
  const notify = () => {
    if (window.opener) {
      optionalStorage(() => window.opener.postMessage({type: 'aprueba:paypal-return', cancelled}, location.origin));
    }
    if (session) {
      optionalStorage(() => localStorage.setItem('aprueba:checkout-return', JSON.stringify({session, cancelled, at: Date.now()})));
    }
  };
  link.href = '#';
  set('return-link', 'Volver a la ventana original', 'Return to the original window');
  link.addEventListener('click', event => {
    event.preventDefault();
    notify();
    if (window.opener) optionalStorage(() => window.opener.focus());
    window.close();
  });
  set('return-help', 'Si esta ventana sigue abierta, ciérrala y vuelve a tu pestaña original de Aprueba. No hace falta abrir otra sesión.', 'If this window stays open, close it and return to your original Aprueba tab. You do not need another sign-in.');
  notify();
  if (popup) setTimeout(() => window.close(), 1200);
})();
