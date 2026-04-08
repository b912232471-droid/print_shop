package com.example.printshop.service.impl;

import com.example.printshop.entity.OrderInfo;
import com.example.printshop.mapper.OrderInfoMapper;
import com.example.printshop.service.OrderInfoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;
import java.util.Random;

@Service
public class OrderInfoServiceImpl implements OrderInfoService {
    @Autowired
    private OrderInfoMapper orderInfoMapper;

    @Override
    public OrderInfo getOrderById(Integer id) {
        return orderInfoMapper.selectById(id);
    }

    @Override
    public List<OrderInfo> getOrdersByUserId(Integer userId) {
        return orderInfoMapper.selectByUserId(userId);
    }

    @Override
    public List<OrderInfo> getOrdersByStatus(Integer userId, Integer status) {
        return orderInfoMapper.selectByStatus(userId, status);
    }

    @Override
    public int createOrder(OrderInfo info) {
        return orderInfoMapper.insert(info);
    }

    @Override
    public int updateOrderStatus(Integer orderId, Integer status, String fetchCode) {
        OrderInfo order = orderInfoMapper.selectById(orderId);
        if (order == null) return 0;
        order.setOrderStatus(status);
        order.setFetchCode(fetchCode);
        return orderInfoMapper.update(order);
    }

    @Override
    public int deleteOrder(Integer id) {
        return orderInfoMapper.delete(id);
    }

    @Override
    public List<OrderInfo> getAllOrders() {
        return orderInfoMapper.selectAll();
    }

    @Override
    public int getQueueCount() {
        return orderInfoMapper.selectQueueCount();
    }

    @Override
    public String generateQueueNumber() {
        // 获取今天的订单数量
        int todayCount = orderInfoMapper.selectTodayOrderCount();
        
        // 生成排队号：Q + 日期(YYYYMMDD) + 3位序号
        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyyMMdd");
        String dateStr = dateFormat.format(new Date());
        String sequence = String.format("%03d", todayCount + 1);
        
        return "Q" + dateStr + sequence;
    }

    @Override
    public String generateFetchCode() {
        // 生成6位纯数字取件码
        Random random = new Random();
        int code = 100000 + random.nextInt(900000);  // 100000-999999
        return String.valueOf(code);
    }
}