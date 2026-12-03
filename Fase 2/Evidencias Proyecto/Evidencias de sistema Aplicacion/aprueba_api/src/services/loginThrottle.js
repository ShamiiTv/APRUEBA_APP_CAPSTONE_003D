import { createHash, randomUUID } from 'node:crypto';

const windowMs = 30 * 60 * 1000;
const leaseMs = 45 * 1000;
const delays = [30, 60, 120, 300, 900];

export function createLoginThrottle(db, now = Date.now) {
  const reference = email => db.collection('loginAttempts').doc(
    createHash('sha256').update(email.trim().toLowerCase()).digest('hex'),
  );
  const secondsUntil = until => Math.max(1, Math.ceil((until - now()) / 1000));

  async function begin(email) {
    const ref = reference(email);
    const requestId = randomUUID();
    return db.runTransaction(async tx => {
      const snapshot = await tx.get(ref);
      const previous = snapshot.data() || {};
      const time = now();
      if (previous.blockedUntil > time) {
        return { retryAfterSeconds: secondsUntil(previous.blockedUntil) };
      }
      if (previous.leaseUntil > time) {
        return { retryAfterSeconds: 1 };
      }
      const current = time - (previous.windowStart ?? time) >= windowMs
        ? { failures: 0, windowStart: time }
        : { failures: previous.failures || 0, windowStart: previous.windowStart ?? time };
      tx.set(ref, {
        ...current,
        blockedUntil: 0,
        requestId,
        leaseUntil: time + leaseMs,
        expiresAt: new Date(time + windowMs + 86400000),
      });
      return { ref, requestId };
    });
  }

  async function finish(attempt, outcome) {
    return db.runTransaction(async tx => {
      const snapshot = await tx.get(attempt.ref);
      const current = snapshot.data();
      if (!current || current.requestId !== attempt.requestId) return null;
      if (outcome === 'success') {
        tx.delete(attempt.ref);
        return { retryAfterSeconds: 0 };
      }
      const failures = current.failures + (outcome === 'failure' ? 1 : 0);
      const delay = outcome === 'failure' && failures >= 5
        ? delays[Math.min(failures - 5, delays.length - 1)]
        : 0;
      tx.set(attempt.ref, {
        failures,
        windowStart: current.windowStart,
        blockedUntil: delay ? now() + delay * 1000 : 0,
        leaseUntil: 0,
        expiresAt: new Date(now() + windowMs + 86400000),
      });
      return { retryAfterSeconds: delay };
    });
  }

  return { begin, finish, clear: email => reference(email).delete() };
}

export function loginCooldown(res, retryAfterSeconds) {
  res.set('Retry-After', String(retryAfterSeconds));
  res.set('Cache-Control', 'no-store');
  return res.fail('Demasiados intentos. Intenta más tarde.', {
    code: 'AUTH_LOGIN_COOLDOWN', retryAfterSeconds,
  }, 429);
}
