#!/bin/bash

# Test script to verify SAML SSO setup
echo "🧪 SAML SSO Demo Test Script"
echo "==========================="

# Check python3 version
echo "🐍 python3 version:"
python33 --version

# Check if xmlsec1 is installed
echo ""
echo "🔐 XMLSec1 check:"
if command -v xmlsec1 &> /dev/null; then
    echo "✅ xmlsec1 is installed: $(which xmlsec1)"
else
    echo "❌ xmlsec1 not found - please install it"
    echo "   Ubuntu/Debian: sudo apt-get install xmlsec1"
    echo "   macOS: brew install xmlsec1"
    exit 1
fi

# Check if requirements can be installed
echo ""
echo "📦 Testing pip dependencies..."
if pip install --dry-run -r requirements.txt > /dev/null 2>&1; then
    echo "✅ All pip dependencies can be installed"
else
    echo "❌ Some pip dependencies have issues"
    echo "   Try: pip install --upgrade pip"
fi

# Check directory structure
echo ""
echo "📁 Directory structure check:"
REQUIRED_DIRS=("idp" "sp1" "sp2" "idp/idp" "sp1/sp1" "sp2/sp2")

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo "✅ $dir/"
    else
        echo "❌ $dir/ not found"
    fi
done

# Check for required files
echo ""
echo "📄 Required files check:"
REQUIRED_FILES=(
    "requirements.txt"
    "idp/manage.py"
    "sp1/manage.py" 
    "sp2/manage.py"
    "idp/idp/settings.py"
    "sp1/sp1/settings.py"
    "sp2/sp2/settings.py"
)

for file in "${REQUIRED_FILES[@]}"; do
    if [ -f "$file" ]; then
        echo "✅ $file"
    else
        echo "❌ $file not found"
    fi
done

# Check shell scripts
echo ""
echo "📜 Shell scripts check:"
SCRIPTS=("setup.sh" "generate_certificates.sh" "start_all.sh" "stop_all.sh" "exchange_metadata.sh")

for script in "${SCRIPTS[@]}"; do
    if [ -f "$script" ] && [ -x "$script" ]; then
        echo "✅ $script (executable)"
    elif [ -f "$script" ]; then
        echo "⚠️  $script (not executable - run: chmod +x $script)"
    else
        echo "❌ $script not found"
    fi
done

echo ""
echo "🎯 Test Summary:"
echo "==============="

# Check if certificates exist
if [ -d "idp/certificates" ] && [ -d "sp1/certificates" ] && [ -d "sp2/certificates" ]; then
    echo "✅ Certificate directories exist"
    
    if [ -f "idp/certificates/private.pem" ]; then
        echo "✅ Certificates already generated"
    else
        echo "⚠️  Certificates not generated yet - run: ./generate_certificates.sh"
    fi
else
    echo "❌ Certificate directories missing"
fi

# Check if databases exist
DB_COUNT=0
[ -f "idp/db.sqlite3" ] && ((DB_COUNT++))
[ -f "sp1/db.sqlite3" ] && ((DB_COUNT++))
[ -f "sp2/db.sqlite3" ] && ((DB_COUNT++))

echo "📊 Databases initialized: $DB_COUNT/3"
if [ $DB_COUNT -eq 0 ]; then
    echo "⚠️  No databases found - run: ./setup.sh"
elif [ $DB_COUNT -eq 3 ]; then
    echo "✅ All databases initialized"
else
    echo "⚠️  Partial database setup"
fi

echo ""
echo "🚀 Next Steps:"
if [ ! -f "idp/certificates/private.pem" ]; then
    echo "1. Run: ./setup.sh (complete setup)"
elif [ $DB_COUNT -lt 3 ]; then
    echo "1. Run: ./setup.sh (initialize databases)"
else
    echo "1. Run: ./start_all.sh (start all applications)"
    echo "2. Test SSO at http://localhost:8001"
fi

echo ""
echo "📖 See README.md for detailed instructions"
