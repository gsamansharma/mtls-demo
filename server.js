const https = require('https');
const fs = require('fs');
const path = require('path');

/**
 * mTLS Server Configuration
 * 
 * This server enforces Mutual TLS (mTLS) authentication.
 * It requires all clients to present a valid certificate signed by our internal Intermediate CA.
 */
const options = {
  key: fs.readFileSync(path.join(__dirname, 'server/server.key')),
  cert: fs.readFileSync(path.join(__dirname, 'server/server.crt')),

  // Trust Store:
  // We load the certificate chain (Intermediate + Root) to validate client certificates.
  // This ensures that any client cert signed by our Intermediate CA is accepted.
  ca: [
    fs.readFileSync(path.join(__dirname, 'server/intCA.crt')),
    fs.readFileSync(path.join(__dirname, 'root-ca/rootCA.crt'))
  ],

  // Enforce mTLS:
  // Request a certificate from the connecting client.
  requestCert: true,

  // Security:
  // Immediately reject the connection if the client does not provide a valid, trusted certificate.
  rejectUnauthorized: true
};

const server = https.createServer(options, (req, res) => {
  const cert = req.socket.getPeerCertificate();

  if (req.client.authorized) {
    console.log(`[Server] Authorized connection from: ${cert.subject.CN}`);
    console.log(`[Server] Fingerprint: ${cert.fingerprint}`);

    // Read request body
    let body = '';
    req.on('data', chunk => {
      body += chunk.toString();
    });

    req.on('end', () => {
      if (body) {
        console.log(`[Server] Received data from client: ${body}`);
      }
      res.writeHead(200);
      res.end(`Hello ${cert.subject.CN}, received your message: "${body}"`);
    });
  } else {
    // This block might not be reached if rejectUnauthorized is true, 
    // but useful if we set it to false for debugging.
    console.log(`[Server] Unauthorized connection attempt.`);
    res.writeHead(401);
    res.end('Unauthorized');
  }
});

server.listen(8443, () => {
  console.log('[Server] mTLS Server listening on port 8443');
  console.log('[Server] Waiting for authenticated clients...');
});
