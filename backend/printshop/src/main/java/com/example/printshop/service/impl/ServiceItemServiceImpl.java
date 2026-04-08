package com.example.printshop.service.impl;

import com.example.printshop.entity.ServiceItem;
import com.example.printshop.mapper.ServiceItemMapper;
import com.example.printshop.service.ServiceItemService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class ServiceItemServiceImpl implements ServiceItemService {
    @Autowired
    private ServiceItemMapper mapper;

    @Override
    public ServiceItem getById(Integer id) { return mapper.selectById(id);}
    @Override
    public List<ServiceItem> getAll() { return mapper.selectAll();}
    @Override
    public List<ServiceItem> getByCategory(String category) { return mapper.selectByCategory(category);}
    @Override
    public int add(ServiceItem item) { return mapper.insert(item);}
    @Override
    public int update(ServiceItem item) { return mapper.update(item);}
    @Override
    public int delete(Integer id) { return mapper.delete(id);}
}