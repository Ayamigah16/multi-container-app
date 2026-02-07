#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "Multi-Container App Test Script"
echo "=========================================="
echo ""

# Function to test endpoint
test_endpoint() {
    local url=$1
    local description=$2
    echo -e "${YELLOW}Testing:${NC} $description"
    echo "URL: $url"
    
    response=$(curl -s -w "\n%{http_code}" "$url")
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n-1)
    
    if [ "$http_code" -eq 200 ] || [ "$http_code" -eq 201 ]; then
        echo -e "${GREEN}✓ PASSED${NC} (HTTP $http_code)"
        echo "Response: $body"
    else
        echo -e "${RED}✗ FAILED${NC} (HTTP $http_code)"
        echo "Response: $body"
    fi
    echo ""
}

# Check if containers are running
echo "Checking container status..."
docker compose ps
echo ""

# Wait for services to be ready
echo "Waiting for services to be ready (10 seconds)..."
sleep 10
echo ""

# Test endpoints
BASE_URL="http://localhost:5000"

test_endpoint "$BASE_URL" "Home endpoint"
test_endpoint "$BASE_URL/health" "Health check"
test_endpoint "$BASE_URL/users" "List all users"
test_endpoint "$BASE_URL/users/1" "Get user by ID"

# Test POST endpoint
echo -e "${YELLOW}Testing:${NC} Create new user"
echo "URL: $BASE_URL/users"
response=$(curl -s -w "\n%{http_code}" -X POST "$BASE_URL/users" \
    -H "Content-Type: application/json" \
    -d '{"name":"Test User","email":"test'$(date +%s)'@example.com"}')
http_code=$(echo "$response" | tail -n1)
body=$(echo "$response" | head -n-1)

if [ "$http_code" -eq 201 ]; then
    echo -e "${GREEN}✓ PASSED${NC} (HTTP $http_code)"
    echo "Response: $body"
else
    echo -e "${RED}✗ FAILED${NC} (HTTP $http_code)"
    echo "Response: $body"
fi
echo ""

# Final summary
echo "=========================================="
echo "Test Summary"
echo "=========================================="
echo "Check the results above to verify all endpoints are working correctly."
echo ""
echo "To view logs:"
echo "  docker compose logs"
echo ""
echo "To stop the application:"
echo "  docker compose down --volumes"
echo ""
