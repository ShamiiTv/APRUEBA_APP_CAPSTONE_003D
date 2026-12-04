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
  const session = stored(sessionStorage, sessionKey);
  const popup = Boolean(window.opener || session || window.name === 'aprueba-paypal');
  const cancelled = result === 'cancel';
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
  const link = document.getElementById('return-link');
  set('return-link', 'Volver a Aprueba', 'Return to Aprueba');
  if (popup) {
    link.href = '#';
    link.addEventListener('click', event => { event.preventDefault(); notify(); window.close(); });
    set('return-help', 'Esta ventana se cerrará. Si sigue abierta, ciérrala y vuelve a la pestaña original de Aprueba.', 'This window will close. If it stays open, close it and return to your original Aprueba tab.');
    notify();
    setTimeout(() => window.close(), 1200);
  } else {
    link.href = params.get('target') === 'mobile' ? '/movil/#/plans?payment=return' : '/plan?payment=return';
    set('return-help', 'Vuelve a Aprueba para comprobar el estado. Si usas la app, regresa a ella.', 'Return to Aprueba to check the status. If you use the app, switch back to it.');
  }
})();
