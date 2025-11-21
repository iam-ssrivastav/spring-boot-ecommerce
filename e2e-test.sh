#!/bin/bash

echo "========================================="
echo "E-COMMERCE END-TO-END TEST"
echo "========================================="

# Step 1: Register User
echo -e "\n=== STEP 1: Register User ==="
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"password123"}')
echo "$REGISTER_RESPONSE" | jq .
USER_TOKEN=$(echo "$REGISTER_RESPONSE" | jq -r '.token')

echo -e "\n=== DATABASE: Users Table ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c "SELECT id, username, email, role FROM users;"

# Step 2: Register Admin and Create Category
echo -e "\n=== STEP 2: Register Admin and Create Category ==="
ADMIN_RESPONSE=$(curl -s -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","email":"admin@example.com","password":"admin123"}')
ADMIN_TOKEN=$(echo "$ADMIN_RESPONSE" | jq -r '.token')

# Manually set ADMIN role in database
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c "UPDATE users SET role = 'ADMIN' WHERE username = 'admin';" > /dev/null

# Re-login to get new token with ADMIN role
ADMIN_LOGIN=$(curl -s -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"admin","password":"admin123"}')
ADMIN_TOKEN=$(echo "$ADMIN_LOGIN" | jq -r '.token')

CATEGORY_RESPONSE=$(curl -s -X POST http://localhost:8080/api/categories \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -d '{"name":"Electronics","description":"Electronic devices"}')
echo "$CATEGORY_RESPONSE" | jq .

echo -e "\n=== DATABASE: Categories Table ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c "SELECT id, name, description FROM categories;"

# Step 3: Create Products
echo -e "\n=== STEP 3: Create Products ==="
PRODUCT1=$(curl -s -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -d '{"name":"Laptop","description":"High-performance laptop","price":999.99,"stockQuantity":10,"categoryId":1}')
echo "$PRODUCT1" | jq .

PRODUCT2=$(curl -s -X POST http://localhost:8080/api/products \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $ADMIN_TOKEN" \
  -d '{"name":"Mouse","description":"Wireless mouse","price":29.99,"stockQuantity":50,"categoryId":1}')
echo "$PRODUCT2" | jq .

echo -e "\n=== DATABASE: Products Table ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c "SELECT id, name, price, stock_quantity FROM products;"

# Step 4: Add to Cart
echo -e "\n=== STEP 4: Add Items to Cart ==="
CART1=$(curl -s -X POST http://localhost:8080/api/cart \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $USER_TOKEN" \
  -d '{"productId":1,"quantity":2}')
echo "$CART1" | jq .

CART2=$(curl -s -X POST http://localhost:8080/api/cart \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $USER_TOKEN" \
  -d '{"productId":2,"quantity":3}')
echo "$CART2" | jq .

echo -e "\n=== DATABASE: Cart Items Table ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c \
  "SELECT ci.id, u.username, p.name as product, ci.quantity 
   FROM cart_items ci 
   JOIN users u ON ci.user_id = u.id 
   JOIN products p ON ci.product_id = p.id;"

# Step 5: Checkout
echo -e "\n=== STEP 5: Checkout Order ==="
ORDER=$(curl -s -X POST http://localhost:8080/api/orders/checkout \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $USER_TOKEN" \
  -d '{"shippingAddress":"123 Main St, San Francisco, CA 94102"}')
echo "$ORDER" | jq .

echo -e "\n=== DATABASE: Orders Table ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c \
  "SELECT o.id, u.username, o.total_amount, o.status, o.shipping_address 
   FROM orders o 
   JOIN users u ON o.user_id = u.id;"

echo -e "\n=== DATABASE: Order Items Table ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c \
  "SELECT oi.id, p.name as product, oi.quantity, oi.price 
   FROM order_items oi 
   JOIN products p ON oi.product_id = p.id;"

echo -e "\n=== DATABASE: Updated Stock (After Order) ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c \
  "SELECT id, name, stock_quantity FROM products;"

echo -e "\n=== DATABASE: Cart After Checkout (Should be Empty) ==="
docker exec ecommerce-postgres psql -U postgres -d ecommerce_db -c \
  "SELECT COUNT(*) as cart_items FROM cart_items WHERE user_id = 1;"

echo -e "\n========================================="
echo "✅ END-TO-END TEST COMPLETE!"
echo "========================================="
