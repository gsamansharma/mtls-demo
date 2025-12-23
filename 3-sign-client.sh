#!/bin/bash
set -e

# ==============================================================================
# Step 3: Client Certificate Issuance
# 
# This script acts as the Intermediate CA:
# 1. Validates the received CSR.
# 2. Signs the CSR to issue a valid client certificate.
# ==============================================================================

CSR_FILE=$1

if [ -z "$CSR_FILE" ]; then
  echo "Usage: ./3-sign-client.sh <path-to-csr>"
  exit 1
fi

echo "Received CSR: $CSR_FILE"

# 1. Validate CSR (Basic check)
echo "Validating CSR..."
openssl req -text -noout -verify -in "$CSR_FILE" | grep "Subject:"
openssl req -text -noout -verify -in "$CSR_FILE" | grep "DNS:"

# 2. Sign the CSR with Intermediate CA
echo "Signing Client CSR..."
openssl x509 -req -in "$CSR_FILE" -CA server/intCA.crt -CAkey server/intCA.key -CAcreateserial -out server/client.crt -days 30 -sha256

echo "✅ Client Certificate Issued."
echo "   Cert: server/client.crt"
echo "   Chain: server/intCA.crt"
