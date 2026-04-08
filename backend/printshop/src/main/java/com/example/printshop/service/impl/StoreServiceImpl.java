package com.example.printshop.service.impl;

import com.example.printshop.entity.Store;
import com.example.printshop.mapper.StoreMapper;
import com.example.printshop.service.StoreService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class StoreServiceImpl implements StoreService {
    @Autowired
    private StoreMapper mapper;

    @Override
    public Store getById(Integer id) { return mapper.selectById(id);}
    @Override
    public List<Store> getAll() { return mapper.selectAll();}
    @Override
    public List<Store> getByStatus(Integer status) { return mapper.selectByStatus(status);}
    @Override
    public int add(Store store) { return mapper.insert(store);}
    @Override
    public int update(Store store) { return mapper.update(store);}
    @Override
    public int delete(Integer id) { return mapper.delete(id);}
}






