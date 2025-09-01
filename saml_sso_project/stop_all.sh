#!/bin/bash

# Stop all applications script

echo "🛑 Stopping SAML SSO Demo Applications..."
echo "======================================="

# Check if PID file exists
if [ -f .pids ]; then
    echo "📋 Found running processes..."
    PIDS=$(cat .pids)
    
    for pid in $PIDS; do
        if kill -0 $pid 2>/dev/null; then
            echo "🔴 Stopping process $pid..."
            kill $pid
        else
            echo "⚪ Process $pid already stopped"
        fi
    done
    
    # Wait a moment and force kill if necessary
    sleep 2
    
    for pid in $PIDS; do
        if kill -0 $pid 2>/dev/null; then
            echo "💀 Force killing process $pid..."
            kill -9 $pid
        fi
    done
    
    rm .pids
    echo "✅ All processes stopped"
else
    echo "🔍 No PID file found, attempting to find Django processes..."
    
    # Find and kill Django runserver processes
    DJANGO_PIDS=$(pgrep -f "manage.py runserver")
    
    if [ -n "$DJANGO_PIDS" ]; then
        echo "🔴 Found Django processes: $DJANGO_PIDS"
        echo $DJANGO_PIDS | xargs kill
        sleep 2
        
        # Force kill if still running
        REMAINING=$(pgrep -f "manage.py runserver")
        if [ -n "$REMAINING" ]; then
            echo "💀 Force killing remaining processes: $REMAINING"
            echo $REMAINING | xargs kill -9
        fi
        
        echo "✅ Django processes stopped"
    else
        echo "ℹ️  No Django processes found"
    fi
fi

# Also check for processes on our specific ports
echo ""
echo "🔍 Checking ports 8000, 8001, 8002..."

for port in 8000 8001 8002; do
    PID=$(lsof -ti:$port)
    if [ -n "$PID" ]; then
        echo "🔴 Killing process on port $port (PID: $PID)"
        kill $PID
        sleep 1
        
        # Force kill if still there
        PID=$(lsof -ti:$port)
        if [ -n "$PID" ]; then
            kill -9 $PID
        fi
    fi
done

echo ""
echo "✅ All SAML SSO services stopped!"
echo "🚀 To start again, run: ./start_all.sh"
