package com.example.printshop.controller;

import com.example.printshop.entity.OrderInfo;
import com.example.printshop.service.OrderInfoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/order")
public class OrderInfoController {
    @Autowired
    private OrderInfoService orderInfoService;

    @GetMapping("/{id}")
    public OrderInfo getOrderById(@PathVariable Integer id) {
        return orderInfoService.getOrderById(id);
    }

    @GetMapping("/user/{userId}")
    public List<OrderInfo> getOrdersByUserId(@PathVariable Integer userId) {
        return orderInfoService.getOrdersByUserId(userId);
    }

    @GetMapping("/user/{userId}/status/{status}")
    public List<OrderInfo> getOrdersByStatus(@PathVariable Integer userId, @PathVariable Integer status) {
        return orderInfoService.getOrdersByStatus(userId, status);
    }

    @PostMapping("/")
    public Integer createOrder(@RequestBody OrderInfo info) {
        // 自动生成排队号和取件码
        String queueNumber = info.getQueueNumber();
        if (queueNumber == null || queueNumber.trim().isEmpty()) {
            info.setQueueNumber(orderInfoService.generateQueueNumber());
        }
        
        String fetchCode = info.getFetchCode();
        if (fetchCode == null || fetchCode.trim().isEmpty()) {
            info.setFetchCode(orderInfoService.generateFetchCode());
        }
        
        orderInfoService.createOrder(info);
        return info.getId();  // 返回自动生成的订单ID
    }

    @PostMapping("/{orderId}/status")
    public int updateOrderStatus(@PathVariable Integer orderId,
                                 @RequestParam Integer status,
                                 @RequestParam(required = false) String fetchCode) {
        return orderInfoService.updateOrderStatus(orderId, status, fetchCode);
    }

    @DeleteMapping("/{id}")
    public int deleteOrder(@PathVariable Integer id) {
        return orderInfoService.deleteOrder(id);
    }

    @GetMapping("/")
    public List<OrderInfo> getAllOrders() {
        return orderInfoService.getAllOrders();
    }

    // 获取当前排队信息
    @GetMapping("/queue/count")
    public Integer getQueueCount() {
        // 统计状态为0(待处理)和1(打印中)的订单数量
        return orderInfoService.getQueueCount();
    }
}