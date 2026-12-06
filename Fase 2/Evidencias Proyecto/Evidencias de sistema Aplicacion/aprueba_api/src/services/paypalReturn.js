export function paypalReturnUrls(origin, target = 'web', session = null) {
  if (!['web', 'mobile', 'android'].includes(target) ||
      (session !== null && (typeof session !== 'string' || !/^[A-Za-z0-9._-]{16,100}$/.test(session)))) {
    throw Object.assign(new Error('Solicitud inválida'), {status: 400});
  }
  const returned = new URL('/paypal-return.html', origin);
  if (returned.protocol !== 'https:' && !['localhost', '127.0.0.1'].includes(returned.hostname)) {
    throw Object.assign(new Error('URL de retorno no configurada'), {status: 503});
  }
  returned.searchParams.set('result', 'return');
  returned.searchParams.set('target', target);
  if (session) returned.searchParams.set('session', session);
  const cancelled = new URL(returned);
  cancelled.searchParams.set('result', 'cancel');
  return {returnUrl: returned.href, cancelUrl: cancelled.href};
}
