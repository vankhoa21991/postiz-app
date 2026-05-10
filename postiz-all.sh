#!/bin/bash
# postiz-all.sh — Start all Postiz services in background

set -e

cd /home/vankhoa/projects/postiz-app

echo "=== Starting Docker services ==="
pnpm run dev:docker
sleep 10

echo "=== Fixing Temporal race condition ==="
docker restart temporal
until nc -z 127.0.0.1 7233 2>/dev/null; do
  echo "  waiting for Temporal..."
  sleep 2
done
echo "  Temporal ready"

echo "=== Clearing ports ==="
kill $(lsof -ti:3000) 2>/dev/null || true
kill $(lsof -ti:3002) 2>/dev/null || true
kill $(lsof -ti:4200) 2>/dev/null || true
sleep 1

echo "=== Starting backend (port 3000) ==="
pnpm run dev:backend > /tmp/postiz-backend.log 2>&1 &
BACKEND_PID=$!
echo "  backend PID: $BACKEND_PID"

echo "=== Waiting for backend ==="
until curl -s http://localhost:3000/health > /dev/null 2>/dev/null; do
  echo "  waiting for backend..."
  sleep 2
done
echo "  backend ready"

echo "=== Starting frontend (port 4200) ==="
pnpm run dev:frontend > /tmp/postiz-frontend.log 2>&1 &
FRONTEND_PID=$!
echo "  frontend PID: $FRONTEND_PID"

echo "=== Starting orchestrator (port 3002) ==="
pnpm run dev:orchestrator > /tmp/postiz-orchestrator.log 2>&1 &
ORCHESTRATOR_PID=$!
echo "  orchestrator PID: $ORCHESTRATOR_PID"

echo "=== Starting ngrok ==="
ngrok http --domain=reforest-speech-untimely.ngrok-free.dev 4200 > /tmp/postiz-ngrok.log 2>&1 &
NGROK_PID=$!
echo "  ngrok PID: $NGROK_PID"

echo ""
echo "=== All services started ==="
echo "  backend:     http://localhost:3000  (PID $BACKEND_PID)"
echo "  frontend:    http://localhost:4200  (PID $FRONTEND_PID)"
echo "  orchestrator: http://localhost:3002  (PID $ORCHESTRATOR_PID)"
echo "  ngrok:       https://reforest-speech-untimely.ngrok-free.dev  (PID $NGROK_PID)"
echo ""
echo "Logs:"
echo "  tail -f /tmp/postiz-backend.log     # backend"
echo "  tail -f /tmp/postiz-frontend.log     # frontend"
echo "  tail -f /tmp/postiz-orchestrator.log # orchestrator"
echo "  tail -f /tmp/postiz-ngrok.log       # ngrok"
echo ""
echo "To stop all:"
echo "  kill $BACKEND_PID $FRONTEND_PID $ORCHESTRATOR_PID $NGROK_PID 2>/dev/null; docker stop \$(docker ps -q --filter label=com.docker.compose.service in 'temporal' 'temporal-postgresql' 'temporal-elasticsearch') 2>/dev/null; echo done"