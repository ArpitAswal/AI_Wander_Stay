'use strict';

const crypto = require('node:crypto');

const RAZORPAY_ORDERS_URL = 'https://api.razorpay.com/v1/orders';

/**
 * Reads Razorpay credentials from process environment variables.
 * Never defaults or hardcodes real secrets.
 */
function readCredentials(env = process.env) {
  const keyId = typeof env.RAZORPAY_KEY_ID === 'string' ? env.RAZORPAY_KEY_ID.trim() : '';
  const keySecret =
    typeof env.RAZORPAY_KEY_SECRET === 'string' ? env.RAZORPAY_KEY_SECRET.trim() : '';
  return { keyId, keySecret };
}

/**
 * Creates a Razorpay Order using the server-side Orders API so Checkout receives
 * a genuine `order_id` (`order_...`) bound to amount, currency, and `attemptId`.
 */
async function createRazorpayOrder(payload, { env = process.env, fetchImpl = fetch } = {}) {
  const { keyId, keySecret } = readCredentials(env);
  if (!keyId || !keySecret) {
    const err = new Error('Server payment credentials are not configured.');
    err.statusCode = 500;
    throw err;
  }

  const amountMinorUnits = Number(payload && payload.amountMinorUnits);
  const currencyCode =
    typeof (payload && payload.currencyCode) === 'string'
      ? payload.currencyCode.trim().toUpperCase()
      : '';
  const attemptId =
    typeof (payload && payload.attemptId) === 'string' ? payload.attemptId.trim() : '';

  if (!Number.isInteger(amountMinorUnits) || amountMinorUnits < 100) {
    const err = new Error('amountMinorUnits must be an integer >= 100.');
    err.statusCode = 400;
    throw err;
  }
  if (!/^[A-Z]{3}$/.test(currencyCode)) {
    const err = new Error('currencyCode must be a valid 3-letter ISO currency code.');
    err.statusCode = 400;
    throw err;
  }
  if (!attemptId) {
    const err = new Error('attemptId is required.');
    err.statusCode = 400;
    throw err;
  }

  const notes =
    payload && payload.notes && typeof payload.notes === 'object' ? payload.notes : {};
  const receipt = attemptId.slice(0, 40);
  const basicToken = Buffer.from(`${keyId}:${keySecret}`, 'utf8').toString('base64');

  const response = await fetchImpl(RAZORPAY_ORDERS_URL, {
    method: 'POST',
    headers: {
      Authorization: `Basic ${basicToken}`,
      'Content-Type': 'application/json',
      Accept: 'application/json',
    },
    body: JSON.stringify({
      amount: amountMinorUnits,
      currency: currencyCode,
      receipt,
      notes: {
        ...notes,
        attempt_id: attemptId,
      },
    }),
  });

  const body = await response.json().catch(() => ({}));
  if (!response.ok || !body || typeof body.id !== 'string' || !body.id.trim()) {
    const description =
      (body && body.error && body.error.description) ||
      `Razorpay order creation failed with HTTP ${response.status}.`;
    const err = new Error(description);
    err.statusCode = response.status >= 400 && response.status < 500 ? 400 : 502;
    throw err;
  }

  return {
    orderId: body.id,
    amountMinorUnits: Number(body.amount) || amountMinorUnits,
    currencyCode: typeof body.currency === 'string' ? body.currency : currencyCode,
    receipt: typeof body.receipt === 'string' ? body.receipt : receipt,
    status: typeof body.status === 'string' ? body.status : 'created',
  };
}

/**
 * Verifies Razorpay's `HMAC-SHA256(orderId + "|" + paymentId, RAZORPAY_KEY_SECRET)`
 * in constant time to prevent forged payment confirmations.
 */
function verifyRazorpaySignature(payload, { env = process.env } = {}) {
  const { keySecret } = readCredentials(env);
  if (!keySecret) {
    const err = new Error('Server payment secret is not configured.');
    err.statusCode = 500;
    throw err;
  }

  const orderId =
    typeof (payload && payload.orderId) === 'string' ? payload.orderId.trim() : '';
  const paymentId =
    typeof (payload && payload.paymentId) === 'string' ? payload.paymentId.trim() : '';
  const signature =
    typeof (payload && payload.signature) === 'string' ? payload.signature.trim() : '';

  if (!orderId || !paymentId || !signature) {
    const err = new Error('orderId, paymentId, and signature are required.');
    err.statusCode = 400;
    throw err;
  }

  const expectedHex = crypto
    .createHmac('sha256', keySecret)
    .update(`${orderId}|${paymentId}`, 'utf8')
    .digest('hex');

  const expectedBuf = Buffer.from(expectedHex, 'hex');
  const providedBuf = Buffer.from(signature, 'hex');

  const verified =
    providedBuf.length === expectedBuf.length &&
    expectedBuf.length > 0 &&
    crypto.timingSafeEqual(expectedBuf, providedBuf);

  return {
    verified,
    orderId,
    paymentId,
  };
}

module.exports = {
  createRazorpayOrder,
  verifyRazorpaySignature,
};
