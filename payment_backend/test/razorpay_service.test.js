'use strict';

const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const { Readable } = require('node:stream');

const {
  createRazorpayOrder,
  verifyRazorpaySignature,
} = require('../src/razorpay_service');
const { handleRequest } = require('../src/router');

const fakeEnv = {
  RAZORPAY_KEY_ID: 'rzp_test_key123',
  RAZORPAY_KEY_SECRET: 'rzp_test_secret456',
};

describe('createRazorpayOrder', () => {
  it('calls Razorpay Orders API with Basic auth and returns orderId', async () => {
    let capturedRequest = null;
    const mockFetch = async (url, init) => {
      capturedRequest = { url, init };
      return {
        ok: true,
        status: 200,
        json: async () => ({
          id: 'order_Test12345',
          amount: 52400,
          currency: 'INR',
          receipt: 'att_1700000000000_1',
          status: 'created',
        }),
      };
    };

    const order = await createRazorpayOrder(
      {
        attemptId: 'att_1700000000000_1',
        amountMinorUnits: 52400,
        currencyCode: 'inr',
        notes: { stayDescription: 'Novotel Mumbai' },
      },
      { env: fakeEnv, fetchImpl: mockFetch },
    );

    assert.equal(order.orderId, 'order_Test12345');
    assert.equal(order.amountMinorUnits, 52400);
    assert.equal(order.currencyCode, 'INR');
    assert.equal(capturedRequest.url, 'https://api.razorpay.com/v1/orders');

    const expectedAuth = Buffer.from('rzp_test_key123:rzp_test_secret456').toString(
      'base64',
    );
    assert.equal(
      capturedRequest.init.headers.Authorization,
      `Basic ${expectedAuth}`,
    );
  });

  it('rejects invalid amountMinorUnits cleanly', async () => {
    await assert.rejects(
      () =>
        createRazorpayOrder(
          { attemptId: 'att_1', amountMinorUnits: 50, currencyCode: 'INR' },
          { env: fakeEnv },
        ),
      (err) => err.statusCode === 400,
    );
  });
});

describe('verifyRazorpaySignature', () => {
  it('returns verified=true for valid HMAC-SHA256 signature', () => {
    const orderId = 'order_Test12345';
    const paymentId = 'pay_LiveOrTest99';
    const signature = crypto
      .createHmac('sha256', fakeEnv.RAZORPAY_KEY_SECRET)
      .update(`${orderId}|${paymentId}`, 'utf8')
      .digest('hex');

    const result = verifyRazorpaySignature(
      { orderId, paymentId, signature },
      { env: fakeEnv },
    );

    assert.deepEqual(result, {
      verified: true,
      orderId,
      paymentId,
    });
  });

  it('returns verified=false when signature is tampered', () => {
    const orderId = 'order_Test12345';
    const paymentId = 'pay_LiveOrTest99';
    const tampered = '0'.repeat(64);

    const result = verifyRazorpaySignature(
      { orderId, paymentId, signature: tampered },
      { env: fakeEnv },
    );

    assert.equal(result.verified, false);
  });
});

describe('HTTP router', () => {
  function createMockRes() {
    let body = '';
    const headers = {};
    return {
      statusCode: 200,
      setHeader(k, v) {
        headers[k] = v;
      },
      end(chunk) {
        body += chunk || '';
      },
      get json() {
        return JSON.parse(body);
      },
    };
  }

  it('POST /api/razorpay/verify returns 200 on valid signature and 400 on tampered signature', async () => {
    const orderId = 'order_ABC';
    const paymentId = 'pay_DEF';
    const validSig = crypto
      .createHmac('sha256', fakeEnv.RAZORPAY_KEY_SECRET)
      .update(`${orderId}|${paymentId}`, 'utf8')
      .digest('hex');

    const reqValid = Readable.from([
      JSON.stringify({ orderId, paymentId, signature: validSig }),
    ]);
    reqValid.method = 'POST';
    reqValid.url = '/api/razorpay/verify';
    const resValid = createMockRes();

    await handleRequest(reqValid, resValid, { env: fakeEnv });
    assert.equal(resValid.statusCode, 200);
    assert.equal(resValid.json.verified, true);

    const reqBad = Readable.from([
      JSON.stringify({ orderId, paymentId, signature: 'f'.repeat(64) }),
    ]);
    reqBad.method = 'POST';
    reqBad.url = '/api/razorpay/verify';
    const resBad = createMockRes();

    await handleRequest(reqBad, resBad, { env: fakeEnv });
    assert.equal(resBad.statusCode, 400);
    assert.equal(resBad.json.verified, false);
  });
});
