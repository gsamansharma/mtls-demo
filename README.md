# Node.js mTLS with Private CA

A complete, self-contained demonstration of Mutual TLS (mTLS) authentication using Node.js and a custom Private Certificate Authority (CA) hierarchy.

This project demonstrates how to implement a secure mTLS setup where:
1.  **Private PKI**: A custom Root CA and Intermediate CA are generated.
2.  **Chain of Trust**: Both client and server validate certificates up to the Root CA.
3.  **Strict Authentication**: The server rejects any connection without a valid certificate signed by the internal Intermediate CA.
4.  **Bidirectional Communication**: Secure, authenticated message passing between client and server.

## Architecture

-   **Root CA**: The offline trust anchor.
-   **Intermediate CA**: Used by the Server/SecNode to sign client certificates.
-   **Server**: An HTTPS server requiring client certificates (mTLS).
-   **Client**: An authenticated agent that connects to the server using a signed certificate.

## Directory Structure

-   `root-ca/`: Contains the Root CA keys and certificates (simulating secure offline storage).
-   `server/`: Contains the Server code, Intermediate CA keys, and Server certificates.
-   `client/`: Contains the Client private keys and signed certificates.

## Prerequisites

-   Node.js (v16+)
-   OpenSSL

## Setup & Usage

Run the provided scripts in order to initialize the PKI and generate certificates.

### 1. Initialize Certificate Authorities
Generate the Root CA and the Intermediate CA.
```bash
./1-setup-cas.sh
```

### 2. Generate Client Credentials
Create a private key and Certificate Signing Request (CSR) for the client.
```bash
./2-client-gen-csr.sh
```

### 3. Issue Client Certificate
Act as the Intermediate CA to sign the client's CSR.
```bash
./3-sign-client.sh client/client.csr
```

### 4. Setup Server Identity
Generate and sign the server's own certificate.
```bash
./4-setup-server-cert.sh
```

## Running the Application

### Start the Secure Server
The server will listen on port 8443 and wait for authenticated connections.
```bash
node server.js
```

### Run the Authenticated Client
The client will connect using its signed certificate and send a secure message.
```bash
node client.js
```

## Security Notes

-   **Private Keys**: In a real deployment, `rootCA.key` and `intCA.key` should be stored in a Hardware Security Module (HSM) or a secure vault.
-   **Trust Store**: Both client and server explicitly trust the custom Root CA to validate the full certificate chain.
-   **Verification**: The server performs strict validation (`requestCert: true`, `rejectUnauthorized: true`).
