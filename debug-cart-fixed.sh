#!/bin/bash

echo "=== DEBUGGING CART ISSUE (FIXED) ==="

# 1. Register
TIMESTAMP=$(date +%s)
USERNAME="debug_user_$TIMESTAMP"
echo "Registering $USERNAME..."
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$USERNAME\",\"email\":\"$USERNAME@test.com\",\"password\":\"password123\"}")

# Extract token using grep/sed/awk to avoid jq issues if any
TOKEN=$(echo $REGISTER_RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)

if [ -z "$TOKEN" ]; then
  echo "Failed to extract token. Response:"
  echo "$REGISTER_RESPONSE"
  exit 1
fi

echo "Token: $TOKEN"

# 2. Add to Cart
echo "Adding to cart..."
curl -v -X POST http://localhost:8080/api/cart \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"productId":1,"quantity":2}'

# 3. Check Cart
echo -e "\nChecking cart..."
curl -s -X GET http://localhost:8080/api/cart \
  -H "Authorization: Bearer $TOKEN"

# 4. Checkout
echo -e "\nChecking out..."
curl -v -X POST http://localhost:8080/api/orders/checkout \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"shippingAddress":"Debug Address"}'
