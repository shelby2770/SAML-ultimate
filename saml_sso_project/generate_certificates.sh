#!/bin/bash

# Certificate generation script for SAML SSO demo
# This script generates self-signed certificates for development/demo purposes only

echo "Generating SAML certificates for development..."

# Function to generate certificate pair
generate_cert() {
    local dir=$1
    local name=$2
    
    echo "Generating certificate for $name..."
    
    # Generate private key
    openssl genrsa -out "$dir/private.pem" 2048
    
    # Generate certificate
    openssl req -new -x509 -key "$dir/private.pem" -out "$dir/public.pem" -days 365 -subj "/CN=$name-saml-demo/O=SAML Demo/C=US"
    
    echo "Certificate generated for $name"
}

# Generate certificates for each component
generate_cert "idp/certificates" "idp"
generate_cert "sp1/certificates" "sp1" 
generate_cert "sp2/certificates" "sp2"

echo "All certificates generated successfully!"
echo ""
echo "IMPORTANT: These are self-signed certificates for development only."
echo "Do NOT use these certificates in production!"
echo ""
echo "Certificate files created:"
echo "- idp/certificates/private.pem & public.pem"
echo "- sp1/certificates/private.pem & public.pem" 
echo "- sp2/certificates/private.pem & public.pem"
