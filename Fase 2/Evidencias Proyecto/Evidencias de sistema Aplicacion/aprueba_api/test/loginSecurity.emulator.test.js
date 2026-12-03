import { test, after } from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID, createHash } from 'node:crypto';
import { createLoginThrottle, loginCooldown } from '../src/services/loginThrottle.js';

const project = process.env.AUTH_TEST_PROJECT_ID;
if (!project?.startsWith('demo-')) throw new Error('Use an isolated demo- project');
process.env.FIREBASE_PROJECT_ID = project;
process.env.FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080';
const { db } = await import('../src/config/firebase.js');
const emails = [];
const email = () => {
  const value = `${randomUUID()}@example.test`;
  emails.push(value);
  return value;
};
const ref = value => db.collection('loginAttempts').doc(createHash('sha256').update(value.toLowerCase()).digest('hex'));
after(async () => {
  await Promise.all(emails.map(value => ref(value).delete()));
  await db.terminate();
});

test('five failures start a persistent cooldown, then delays increase without extending active blocks', async () => {
  let time = 1800000000000;
  const guard = createLoginThrottle(db, () => time);
  const value = email();
  for (let failure = 1; failure <= 10; failure++) {
    const attempt = await guard.begin(value);
    assert.ok(attempt.requestId);
    const result = await guard.finish(attempt, 'failure');
    const expected = failure < 5 ? 0 : [30, 60, 120, 300, 900][Math.min(failure - 5, 4)];
    assert.equal(result.retryAfterSeconds, expected);
    if (!expected) continue;
    const stored = (await ref(value).get()).data();
    time += 1000;
    const afterRestart = createLoginThrottle(db, () => time);
    assert.equal((await afterRestart.begin(value.toUpperCase())).retryAfterSeconds, expected - 1);
    assert.deepEqual((await ref(value).get()).data(), stored);
    time += (expected - 1) * 1000;
  }
});

test('only one concurrent authentication receives the lease', async () => {
  const guard = createLoginThrottle(db);
  const value = email();
  const attempts = await Promise.all(Array.from({ length: 8 }, () => guard.begin(value)));
  const accepted = attempts.filter(attempt => attempt.requestId);
  assert.equal(accepted.length, 1);
  assert.equal(attempts.filter(attempt => attempt.retryAfterSeconds === 1).length, 7);
  await guard.finish(accepted[0], 'failure');
  assert.equal((await ref(value).get()).data().failures, 1);
});

test('valid login resets failures; infrastructure failures do not consume the budget', async () => {
  const guard = createLoginThrottle(db);
  const value = email();
  await guard.finish(await guard.begin(value), 'failure');
  await guard.finish(await guard.begin(value), 'release');
  assert.equal((await ref(value).get()).data().failures, 1);
  await guard.finish(await guard.begin(value), 'success');
  assert.equal((await ref(value).get()).exists, false);
  await guard.finish(await guard.begin(value), 'failure');
  assert.equal((await ref(value).get()).data().failures, 1);
});

test('expired leases cannot overwrite a newer successful login', async () => {
  let time = 1800000000000;
  const guard = createLoginThrottle(db, () => time);
  const value = email();
  const stale = await guard.begin(value);
  time += 45001;
  await guard.finish(await guard.begin(value), 'success');
  assert.equal(await guard.finish(stale, 'failure'), null);
  assert.equal((await ref(value).get()).exists, false);
});

test('failure window expires after 30 minutes and accounts have independent counters', async () => {
  let time = 1800000000000;
  const guard = createLoginThrottle(db, () => time);
  const first = email();
  const second = email();
  for (let i = 0; i < 5; i++) await guard.finish(await guard.begin(first), 'failure');
  await guard.finish(await guard.begin(second), 'success');
  time += 30 * 60 * 1000;
  assert.equal((await guard.finish(await guard.begin(first), 'failure')).retryAfterSeconds, 0);
  assert.equal((await ref(first).get()).data().failures, 1);
});

test('cooldown response includes a generic message and retry information', () => {
  const headers = {};
  const res = {
    set: (key, value) => { headers[key] = value; },
    fail: (message, details, status) => ({ message, details, status }),
  };
  const result = loginCooldown(res, 30);
  assert.equal(result.status, 429);
  assert.equal(result.details.code, 'AUTH_LOGIN_COOLDOWN');
  assert.equal(headers['Retry-After'], '30');
  assert.equal(headers['Cache-Control'], 'no-store');
});
