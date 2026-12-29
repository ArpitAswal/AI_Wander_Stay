'use strict';

const http = require('node:http');
const { handleRequest } = require('./src/router');

const port = Number(process.env.PORT) || 3000;

const server = http.createServer((req, res) => {
  handleRequest(req, res);
});

server.listen(port, () => {
  console.log(`[wanderstay-payment-backend] listening on port ${port}`);
});
