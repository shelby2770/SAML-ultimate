#!/bin/bash

# Setup script for SAML SSO Demo
# This script automates the initial setup process

echo "🚀 Setting up SAML SSO Demo Project..."
echo "======================================"

# Create virtual environment if it doesn't exist
if [ ! -d "saml_env" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv saml_env
    echo "✅ Virtual environment created"
else
    echo "✅ Virtual environment already exists"
fi

# Activate virtual environment
echo "🔄 Activating virtual environment..."
source saml_env/bin/activate

# Install dependencies
echo "📦 Installing Python dependencies..."
pip install --upgrade pip
pip install -r requirements.txt

# Create static directories
echo "📁 Creating static directories..."
mkdir -p idp/static sp1/static sp2/static

# Generate certificates
echo "🔐 Generating SAML certificates..."
chmod +x generate_certificates.sh
./generate_certificates.sh

# Setup IdP
echo "🆔 Setting up Identity Provider..."
cd idp
python manage.py migrate
echo "Creating superuser for IdP (admin/admin123):"
echo "from django.contrib.auth.models import User; User.objects.filter(username='admin').exists() or User.objects.create_superuser('admin', 'admin@example.com', 'admin123')" | python manage.py shell
cd ..

# Setup SP1
echo "🔧 Setting up Service Provider 1..."
cd sp1
python manage.py migrate
cd ..

# Setup SP2  
echo "🔧 Setting up Service Provider 2..."
cd sp2
python manage.py migrate
cd ..

echo ""
echo "✅ Setup complete!"
echo ""
echo "Next steps:"
echo "1. Run all three applications:"
echo "   ./start_all.sh"
echo ""
echo "2. Test SSO at:"
echo "   - IdP: http://localhost:8000"
echo "   - SP1: http://localhost:8001"
echo "   - SP2: http://localhost:8002"
echo ""
echo "👤 Demo credentials: admin / admin123"
echo ""
echo "📖 See README.md for complete instructions!"
