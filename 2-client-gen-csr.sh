#!/bin/bash
set -e

# ==============================================================================
# Step 2: Client Credential Generation
# 
# This script simulates the client side:
# 1. Generates a private key (which never leaves the client).
# 2. Generates a Certificate Signing Request (CSR) to send to the CA.
# ==============================================================================

# Generate Client Private Key
echo "Generating Client Key..."
openssl genrsa -out client/client.key 2048

# Generate Client CSR
echo "Generating Client CSR..."
# Note: We are not sending the key, only the CSR
openssl req -new -key client/client.key -out client/client.csr -subj "/C=US/ST=State/L=City/O=Client/CN=client-node-001" -addext "subjectAltName = DNS:client-node-001.local"

echo "✅ Client Key and CSR generated."
echo "   Key: client/client.key (KEEP PRIVATE)"
echo "   CSR: client/client.csr (SEND TO SERVER)"
