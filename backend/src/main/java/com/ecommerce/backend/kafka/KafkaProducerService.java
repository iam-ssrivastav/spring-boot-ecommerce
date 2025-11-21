package com.ecommerce.backend.kafka;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
@Slf4j
public class KafkaProducerService {

    private final KafkaTemplate<String, Object> kafkaTemplate;

    public void sendOrderCreatedEvent(OrderEvent orderEvent) {
        log.info("Publishing order created event for order ID: {}", orderEvent.getOrderId());
        kafkaTemplate.send(KafkaTopics.ORDER_CREATED, orderEvent.getOrderId().toString(), orderEvent);
    }

    public void sendOrderStatusUpdatedEvent(OrderEvent orderEvent) {
        log.info("Publishing order status updated event for order ID: {}", orderEvent.getOrderId());
        kafkaTemplate.send(KafkaTopics.ORDER_STATUS_UPDATED, orderEvent.getOrderId().toString(), orderEvent);
    }

    public void sendInventoryUpdatedEvent(InventoryEvent inventoryEvent) {
        log.info("Publishing inventory updated event for product ID: {}", inventoryEvent.getProductId());
        kafkaTemplate.send(KafkaTopics.INVENTORY_UPDATED, inventoryEvent.getProductId().toString(), inventoryEvent);
    }
}
