'use strict';

const {
  createRazorpayOrder,
  verifyRazorpaySignature,
} = require('./razorpay_service');

function sendJson(res, statusCode, payload) {
  res.statusCode = statusCode;
  res.setHeader('Content-Type', 'application/json; charset=utf-8');
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.end(JSON.stringify(payload));
}

async function readJsonBody(req) {
  if (req.body && typeof req.body === 'object') {
    return req.body;
  }
  const chunks = [];
  for await (const chunk of req) {
    chunks.push(Buffer.from(chunk));
  }
  const raw = Buffer.concat(chunks).toString('utf8').trim();
  if (!raw) return {};
  try {
    return JSON.parse(raw);
  } catch {
    const err = new Error('Malformed JSON payload.');
    err.statusCode = 400;
    throw err;
  }
}

/**
 * Platform-agnostic HTTP request handler compatible with both Vercel Serverless
 * (`api/index.js`) and Render/local Node HTTP server (`server.js`).
 */
async function handleRequest(req, res, deps = {}) {
  const urlPath = (req.url || '/').split('?')[0];
  const method = (req.method || 'GET').toUpperCase();

  if (method === 'OPTIONS') {
    res.statusCode = 204;
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.end();
    return;
  }

  if (method === 'GET' && (urlPath === '/' || urlPath === '/health')) {
    sendJson(res, 200, { ok: true, service: 'wanderstay-payment-backend' });
    return;
  }

  if (method === 'POST' && urlPath === '/api/razorpay/orders') {
    try {
      const body = await readJsonBody(req);
      const order = await createRazorpayOrder(body, deps);
      sendJson(res, 201, order);
    } catch (error) {
      const code = Number(error && error.statusCode) || 500;
      sendJson(res, code, {
        error: (error && error.message) || 'Could not create Razorpay order.',
      });
    }
    return;
  }

  if (method === 'POST' && urlPath === '/api/razorpay/verify') {
    try {
      const body = await readJsonBody(req);
      const result = verifyRazorpaySignature(body, deps);
      if (!result.verified) {
        sendJson(res, 400, {
          verified: false,
          error: 'Invalid Razorpay payment signature.',
        });
        return;
      }
      sendJson(res, 200, result);
    } catch (error) {
      const code = Number(error && error.statusCode) || 500;
      sendJson(res, code, {
        verified: false,
        error: (error && error.message) || 'Could not verify payment signature.',
      });
    }
    return;
  }

  sendJson(res, 404, { error: 'Not found' });
}

module.exports = { handleRequest };
