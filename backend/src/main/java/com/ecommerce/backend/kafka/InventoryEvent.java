package com.ecommerce.backend.kafka;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class InventoryEvent {
    private Long productId;
    private String productName;
    private Integer quantityChanged;
    private Integer newStockLevel;
    private String eventType; // STOCK_REDUCED, STOCK_INCREASED
    private LocalDateTime timestamp;
}
