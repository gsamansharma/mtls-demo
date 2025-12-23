#!/bin/bash
set -e

# ==============================================================================
# Step 1: Root and Intermediate CA Setup
# 
# This script initializes the Public Key Infrastructure (PKI).
# 1. Generates a self-signed Root CA (Trust Anchor).
# 2. Generates an Intermediate CA signed by the Root CA.
# ==============================================================================

# 1. Generate Root CA
echo "Generating Root CA..."
openssl genrsa -out root-ca/rootCA.key 4096
openssl req -x509 -new -nodes -key root-ca/rootCA.key -sha256 -days 1024 -out root-ca/rootCA.crt -subj "/C=US/ST=State/L=City/O=RootCA/CN=RootCA"

# 2. Generate Intermediate CA
echo "Generating Intermediate CA..."
openssl genrsa -out server/intCA.key 4096
openssl req -new -key server/intCA.key -out server/intCA.csr -subj "/C=US/ST=State/L=City/O=Server/CN=ServerIntermediateCA"

# 3. Sign Intermediate CA with Root CA
echo "Signing Intermediate CA..."
# Create a config file for extensions to allow CA creation
cat > root-ca/v3_ca.ext << EOF
basicConstraints = critical,CA:TRUE
keyUsage = critical, digitalSignature, cRLSign, keyCertSign
EOF

openssl x509 -req -in server/intCA.csr -CA root-ca/rootCA.crt -CAkey root-ca/rootCA.key -CAcreateserial -out server/intCA.crt -days 500 -sha256 -extfile root-ca/v3_ca.ext

echo "✅ Root and Intermediate CAs created."
