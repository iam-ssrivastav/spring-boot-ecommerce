package com.ecommerce.backend.kafka;

import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Service;

@Service
@Slf4j
public class KafkaConsumerService {

    @KafkaListener(topics = KafkaTopics.ORDER_CREATED, groupId = "ecommerce-group")
    public void consumeOrderCreatedEvent(OrderEvent orderEvent) {
        log.info("Consumed order created event: Order ID = {}, User = {}, Total = ${}",
                orderEvent.getOrderId(),
                orderEvent.getUsername(),
                orderEvent.getTotalAmount());

        // Here you can add logic for:
        // - Sending email notifications
        // - Updating analytics
        // - Triggering fulfillment process
    }

    @KafkaListener(topics = KafkaTopics.ORDER_STATUS_UPDATED, groupId = "ecommerce-group")
    public void consumeOrderStatusUpdatedEvent(OrderEvent orderEvent) {
        log.info("Consumed order status updated event: Order ID = {}, New Status = {}",
                orderEvent.getOrderId(),
                orderEvent.getStatus());

        // Here you can add logic for:
        // - Sending status update notifications
        // - Updating external systems
    }

    @KafkaListener(topics = KafkaTopics.INVENTORY_UPDATED, groupId = "ecommerce-group")
    public void consumeInventoryUpdatedEvent(InventoryEvent inventoryEvent) {
        log.info("Consumed inventory updated event: Product ID = {}, Event Type = {}, New Stock = {}",
                inventoryEvent.getProductId(),
                inventoryEvent.getEventType(),
                inventoryEvent.getNewStockLevel());

        // Here you can add logic for:
        // - Low stock alerts
        // - Reorder notifications
        // - Analytics updates
    }
}
