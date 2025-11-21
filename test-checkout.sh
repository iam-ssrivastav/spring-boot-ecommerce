#!/bin/bash

echo "=== TESTING CHECKOUT WITH KAFKA ==="

# 1. Register a new user
TIMESTAMP=$(date +%s)
USERNAME="user_$TIMESTAMP"
EMAIL="user_$TIMESTAMP@test.com"

echo "Registering user: $USERNAME"
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"$USERNAME\",\"email\":\"$EMAIL\",\"password\":\"password123\"}")
TOKEN=$(echo "$REGISTER_RESPONSE" | jq -r '.token')

if [ "$TOKEN" == "null" ]; then
  echo "Registration failed"
  echo "$REGISTER_RESPONSE"
  exit 1
fi

echo "User registered. Token acquired."

# 2. Add item to cart (Product ID 1)
echo "Adding product 1 to cart..."
curl -s -X POST http://localhost:8080/api/cart \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"productId":1,"quantity":1}' > /dev/null

# 3. Checkout
echo "Attempting checkout..."
START_TIME=$(date +%s)
CHECKOUT_RESPONSE=$(curl -s -X POST http://localhost:8080/api/orders/checkout \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"shippingAddress":"123 Kafka Blvd"}')
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

echo "Checkout response:"
echo "$CHECKOUT_RESPONSE" | jq .

if [ $DURATION -gt 5 ]; then
  echo "⚠️ WARNING: Checkout took $DURATION seconds. Might still be hanging/timeout."
else
  echo "✅ Checkout completed in $DURATION seconds."
fi

# 4. Verify Order in Database
echo "Verifying order in database..."
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c \
  "SELECT o.id, u.username, o.total_amount, o.status FROM orders o JOIN users u ON o.user_id = u.id WHERE u.username = '$USERNAME';"
