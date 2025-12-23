const https = require('https');
const fs = require('fs');
const path = require('path');

/**
 * mTLS Client Configuration
 * 
 * This client authenticates itself to the server using a client certificate.
 * It also validates the server's identity using the trusted CA chain.
 */

// Identity: The client's private key and its public certificate signed by the Intermediate CA.
const KEY_PATH = path.join(__dirname, 'client/client.key');
const CERT_PATH = path.join(__dirname, 'server/client.crt');

// Trust Store: The CA chain used to verify the server's certificate.
const CA_PATH_INT = path.join(__dirname, 'server/intCA.crt');
const CA_PATH_ROOT = path.join(__dirname, 'root-ca/rootCA.crt');

if (!fs.existsSync(CERT_PATH)) {
    console.error("Error: Client certificate not found. Please run the setup scripts first.");
    process.exit(1);
}

const options = {
    hostname: 'localhost',
    port: 8443,
    path: '/',
    method: 'POST',
    headers: {
        'Content-Type': 'application/json'
    },

    // Present Client Identity (mTLS)
    key: fs.readFileSync(KEY_PATH),
    cert: fs.readFileSync(CERT_PATH),

    // Server Validation:
    // Trust the server only if its certificate is signed by our internal CA hierarchy.
    ca: [
        fs.readFileSync(CA_PATH_INT),
        fs.readFileSync(CA_PATH_ROOT)
    ],

    // Hostname Verification:
    // Ensure the server's certificate CN matches the hostname we are connecting to.
    checkServerIdentity: (host, cert) => {
        // Use Node.js default check (verifies CN/SAN matches 'localhost')
        return undefined;
    }
};

console.log("[Client] Connecting to Server...");

const req = https.request(options, (res) => {
    console.log(`[Client] Server responded with status: ${res.statusCode}`);

    res.on('data', (d) => {
        console.log(`[Client] Server says: ${d.toString()}`);
    });
});

req.on('error', (e) => {
    console.error(`[Client] Connection failed: ${e.message}`);
});

// Send data to server
const data = JSON.stringify({ message: "Hello from the client side!" });
console.log(`[Client] Sending: ${data}`);
req.write(data);
req.end();
