#!/bin/bash

# Metadata exchange automation script
# Run this after all three applications are running

echo "🔄 Automating SAML Metadata Exchange..."
echo "===================================="

# Check if all services are running
echo "🔍 Checking if all services are running..."

# Check IdP
if ! curl -s http://localhost:8000 > /dev/null; then
    echo "❌ IdP not running on port 8000"
    echo "   Start with: cd idp && python3 manage.py runserver 8000"
    exit 1
fi

# Check SP1
if ! curl -s http://localhost:8001 > /dev/null; then
    echo "❌ SP1 not running on port 8001"
    echo "   Start with: cd sp1 && python3 manage.py runserver 8001"
    exit 1
fi

# Check SP2
if ! curl -s http://localhost:8002 > /dev/null; then
    echo "❌ SP2 not running on port 8002"
    echo "   Start with: cd sp2 && python3 manage.py runserver 8002"
    exit 1
fi

echo "✅ All services are running!"

# Download and place metadata
echo ""
echo "📥 Downloading metadata files..."

# Get IdP metadata for SPs
echo "Getting IdP metadata..."
curl -s http://localhost:8000/idp/metadata/ > sp1/saml/idp_metadata.xml
curl -s http://localhost:8000/idp/metadata/ > sp2/saml/idp_metadata.xml

# Get SP metadata for IdP
echo "Getting SP1 metadata..."
curl -s http://localhost:8001/saml2/metadata/ > idp/saml/sp1_metadata.xml

echo "Getting SP2 metadata..."
curl -s http://localhost:8002/saml2/metadata/ > idp/saml/sp2_metadata.xml

echo ""
echo "✅ Metadata exchange complete!"
echo ""
echo "📋 Files created:"
echo "   - sp1/saml/idp_metadata.xml"
echo "   - sp2/saml/idp_metadata.xml"
echo "   - idp/saml/sp1_metadata.xml"
echo "   - idp/saml/sp2_metadata.xml"
echo ""
echo "🔄 Please restart all applications for changes to take effect:"
echo "   1. Stop all running servers (Ctrl+C)"
echo "   2. Restart IdP: cd idp && python3 manage.py runserver 8000"
echo "   3. Restart SP1: cd sp1 && python3 manage.py runserver 8001"
echo "   4. Restart SP2: cd sp2 && python3 manage.py runserver 8002"
echo ""
echo "🎉 Then test SSO at http://localhost:8001 or http://localhost:8002"
