package com.ecommerce.backend.service;

import com.ecommerce.backend.dto.CheckoutRequest;
import com.ecommerce.backend.kafka.InventoryEvent;
import com.ecommerce.backend.kafka.KafkaProducerService;
import com.ecommerce.backend.kafka.OrderEvent;
import com.ecommerce.backend.model.*;
import com.ecommerce.backend.repository.CartItemRepository;
import com.ecommerce.backend.repository.OrderRepository;
import com.ecommerce.backend.repository.ProductRepository;
import com.ecommerce.backend.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class OrderService {

    private final OrderRepository orderRepository;
    private final CartItemRepository cartItemRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;
    private final KafkaProducerService kafkaProducerService;

    @Transactional(readOnly = true)
    public Page<Order> getUserOrders(String username, Pageable pageable) {
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));
        return orderRepository.findByUserId(user.getId(), pageable);
    }

    @Transactional(readOnly = true)
    public Order getOrderById(String username, Long orderId) {
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));

        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new RuntimeException("Order not found"));

        if (!order.getUser().getId().equals(user.getId())) {
            throw new RuntimeException("Unauthorized");
        }

        return order;
    }

    @Transactional
    public Order checkout(String username, CheckoutRequest request) {
        User user = userRepository.findByUsername(username)
                .orElseThrow(() -> new RuntimeException("User not found"));

        List<CartItem> cartItems = cartItemRepository.findByUserId(user.getId());
        if (cartItems.isEmpty()) {
            throw new RuntimeException("Cart is empty");
        }

        // Create order
        Order order = new Order();
        order.setUser(user);
        order.setShippingAddress(request.getShippingAddress());
        order.setStatus(OrderStatus.PENDING);

        BigDecimal totalAmount = BigDecimal.ZERO;

        // Create order items and update stock
        for (CartItem cartItem : cartItems) {
            Product product = cartItem.getProduct();

            if (product.getStockQuantity() < cartItem.getQuantity()) {
                throw new RuntimeException("Insufficient stock for product: " + product.getName());
            }

            OrderItem orderItem = new OrderItem();
            orderItem.setOrder(order);
            orderItem.setProduct(product);
            orderItem.setQuantity(cartItem.getQuantity());
            orderItem.setPrice(product.getPrice());

            order.getOrderItems().add(orderItem);

            BigDecimal itemTotal = product.getPrice().multiply(BigDecimal.valueOf(cartItem.getQuantity()));
            totalAmount = totalAmount.add(itemTotal);

            // Update stock
            product.setStockQuantity(product.getStockQuantity() - cartItem.getQuantity());
            productRepository.save(product);

            // Publish inventory updated event
            InventoryEvent inventoryEvent = new InventoryEvent(
                    product.getId(),
                    product.getName(),
                    -cartItem.getQuantity(),
                    product.getStockQuantity(),
                    "STOCK_REDUCED",
                    LocalDateTime.now());
            kafkaProducerService.sendInventoryUpdatedEvent(inventoryEvent);
        }

        order.setTotalAmount(totalAmount);

        // Mock payment - in real scenario, integrate with Stripe here
        order.setPaymentIntentId("mock_payment_" + System.currentTimeMillis());
        order.setStatus(OrderStatus.PROCESSING);

        Order savedOrder = orderRepository.save(order);

        // Publish order created event
        OrderEvent orderEvent = new OrderEvent(
                savedOrder.getId(),
                user.getId(),
                user.getUsername(),
                savedOrder.getTotalAmount(),
                savedOrder.getStatus().name(),
                savedOrder.getOrderItems().stream()
                        .map(item -> new OrderEvent.OrderItemEvent(
                                item.getProduct().getId(),
                                item.getProduct().getName(),
                                item.getQuantity(),
                                item.getPrice()))
                        .collect(Collectors.toList()),
                LocalDateTime.now());
        kafkaProducerService.sendOrderCreatedEvent(orderEvent);

        // Clear cart
        cartItemRepository.deleteByUserId(user.getId());

        return savedOrder;
    }

    @Transactional(readOnly = true)
    public Page<Order> getAllOrders(Pageable pageable) {
        return orderRepository.findAll(pageable);
    }

    @Transactional
    public Order updateOrderStatus(Long orderId, OrderStatus status) {
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new RuntimeException("Order not found"));

        order.setStatus(status);
        Order updatedOrder = orderRepository.save(order);

        // Publish order status updated event
        OrderEvent orderEvent = new OrderEvent(
                updatedOrder.getId(),
                updatedOrder.getUser().getId(),
                updatedOrder.getUser().getUsername(),
                updatedOrder.getTotalAmount(),
                updatedOrder.getStatus().name(),
                updatedOrder.getOrderItems().stream()
                        .map(item -> new OrderEvent.OrderItemEvent(
                                item.getProduct().getId(),
                                item.getProduct().getName(),
                                item.getQuantity(),
                                item.getPrice()))
                        .collect(Collectors.toList()),
                LocalDateTime.now());
        kafkaProducerService.sendOrderStatusUpdatedEvent(orderEvent);

        return updatedOrder;
    }
}
