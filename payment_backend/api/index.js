'use strict';

const { handleRequest } = require('../src/router');

// Vercel Serverless Function entrypoint (`vercel.json` routes `/api/*` & `/health` here).
module.exports = (req, res) => handleRequest(req, res);
