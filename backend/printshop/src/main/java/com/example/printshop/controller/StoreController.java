package com.example.printshop.controller;

import com.example.printshop.entity.Store;
import com.example.printshop.service.StoreService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/store")
public class StoreController {
    @Autowired
    private StoreService service;

    // 获取所有店铺
    @GetMapping("/")
    public List<Store> getAll() { 
        return service.getAll(); 
    }

    // 获取营业中的店铺
    @GetMapping("/active")
    public List<Store> getActive() { 
        return service.getByStatus(1); 
    }

    // 获取单个店铺
    @GetMapping("/{id}")
    public Store getById(@PathVariable Integer id) { 
        return service.getById(id); 
    }

    // 新增店铺（管理员功能）
    @PostMapping("/")
    public int add(@RequestBody Store store) { 
        return service.add(store); 
    }

    // 更新店铺（管理员功能）
    @PutMapping("/")
    public int update(@RequestBody Store store) { 
        return service.update(store); 
    }

    // 删除店铺（管理员功能）
    @DeleteMapping("/{id}")
    public int delete(@PathVariable Integer id) { 
        return service.delete(id); 
    }
}






