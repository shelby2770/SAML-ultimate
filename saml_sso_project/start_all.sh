#!/bin/bash

# Start all applications script
# This script starts all three applications in the background

echo "🚀 Starting SAML SSO Demo Applications..."
echo "======================================="

# Function to check if port is available
check_port() {
    local port=$1
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null; then
        echo "⚠️  Port $port is already in use"
        return 1
    fi
    return 0
}

# Check all ports
echo "🔍 Checking ports..."
check_port 8000 || exit 1
check_port 8001 || exit 1  
check_port 8002 || exit 1

echo "✅ All ports available"

# Start applications
echo ""
echo "🆔 Starting Identity Provider on port 8000..."
cd idp
python3 manage.py runserver 8000 &
IDP_PID=$!
cd ..

sleep 2

echo "🔧 Starting Service Provider 1 on port 8001..."
cd sp1
python3 manage.py runserver 8001 &
SP1_PID=$!
cd ..

sleep 2

echo "🔧 Starting Service Provider 2 on port 8002..."
cd sp2
python3 manage.py runserver 8002 &
SP2_PID=$!
cd ..

sleep 3

echo ""
echo "✅ All applications started!"
echo ""
echo "📋 Running services:"
echo "   - IdP:  http://localhost:8000 (PID: $IDP_PID)"
echo "   - SP1:  http://localhost:8001 (PID: $SP1_PID)"
echo "   - SP2:  http://localhost:8002 (PID: $SP2_PID)"
echo ""
echo "⏳ Waiting 5 seconds for services to fully start..."
sleep 5

echo ""
echo "🔄 Running metadata exchange..."
./exchange_metadata.sh

echo ""
echo "🎉 SAML SSO Demo is ready!"
echo ""
echo "🌐 Access points:"
echo "   - Identity Provider: http://localhost:8000"
echo "   - Service Provider 1: http://localhost:8001"  
echo "   - Service Provider 2: http://localhost:8002"
echo ""
echo "👤 Demo credentials: admin / admin123"
echo ""
echo "🛑 To stop all services, run: ./stop_all.sh"
echo "   Or manually kill processes: kill $IDP_PID $SP1_PID $SP2_PID"

# Save PIDs for stop script
echo "$IDP_PID $SP1_PID $SP2_PID" > .pids
