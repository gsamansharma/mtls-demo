#!/bin/bash
set -e

# ==============================================================================
# Step 4: Server Identity Setup
# 
# This script sets up the server's own credentials:
# 1. Generates a private key for the server.
# 2. Issues a server certificate signed by the Intermediate CA.
# ==============================================================================

echo "Generating Server Key and Cert..."

# 1. Generate Server Key
openssl genrsa -out server/server.key 2048

# 2. Generate Server CSR
openssl req -new -key server/server.key -out server/server.csr -subj "/C=US/ST=State/L=City/O=Server/CN=localhost" -addext "subjectAltName = DNS:localhost,IP:127.0.0.1"

# 3. Sign Server Cert with Intermediate CA
openssl x509 -req -in server/server.csr -CA server/intCA.crt -CAkey server/intCA.key -CAcreateserial -out server/server.crt -days 365 -sha256

echo "✅ Server Certificate Created."
