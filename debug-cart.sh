#!/bin/bash

echo "=== DEBUGGING CART ISSUE ==="

# 1. Register
TIMESTAMP=$(date +%s)
USERNAME="debug_user_$TIMESTAMP"
echo "Registering $USERNAME..."
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$USERNAME\",\"email\":\"$USERNAME@test.com\",\"password\":\"password123\"}")
TOKEN=$(echo "$REGISTER_RESPONSE" r '.token')
echo "Token: $TOKEN"

# 2. Add to Cart
echo "Adding to cart..."
ADD_CART_RESPONSE=$(curl -s -v -X POST http://localhost:8080/api/cart \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"productId":1,"quantity":2}' 2>&1)

echo "Add to Cart Response:"
echo "$ADD_CART_RESPONSE"

# 3. Check Cart
echo "Checking cart..."
CART_CONTENT=$(curl -s -X GET http://localhost:8080/api/cart \
  -H "Authorization: Bearer $TOKEN")
echo "Cart Content:"
echo "$CART_CONTENT" 

# 4. Checkout
echo "Checking out..."
CHECKOUT_RESPONSE=$(curl -s -X POST http://localhost:8080/api/orders/checkout \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"shippingAddress":"Debug Address"}')
echo "Checkout Response:"
echo "$CHECKOUT_RESPONSE" 
