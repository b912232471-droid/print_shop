package com.example.printshop.service.impl;

import com.example.printshop.entity.Admin;
import com.example.printshop.mapper.AdminMapper;
import com.example.printshop.service.AdminService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class AdminServiceImpl implements AdminService {
    
    @Autowired
    private AdminMapper adminMapper;
    
    @Override
    public Admin getById(Integer id) {
        return adminMapper.selectById(id);
    }
    
    @Override
    public Admin getByUsername(String username) {
        return adminMapper.selectByUsername(username);
    }
    
    @Override
    public List<Admin> getAll() {
        return adminMapper.selectAll();
    }
    
    @Override
    public int register(Admin admin) {
        // 检查用户名是否存在
        Admin existing = adminMapper.selectByUsername(admin.getUsername());
        if (existing != null) {
            throw new RuntimeException("用户名已存在");
        }
        
        // 密码加密（简单处理，生产环境应该用BCrypt）
        // admin.setPassword(BCrypt.hashpw(admin.getPassword(), BCrypt.gensalt()));
        
        // 默认角色和状态
        if (admin.getRole() == null) {
            admin.setRole("admin");
        }
        if (admin.getStatus() == null) {
            admin.setStatus(1);
        }
        
        return adminMapper.insert(admin);
    }
    
    @Override
    public int update(Admin admin) {
        return adminMapper.update(admin);
    }
    
    @Override
    public int delete(Integer id) {
        // 不能删除超级管理员
        Admin admin = adminMapper.selectById(id);
        if (admin != null && "superadmin".equals(admin.getRole())) {
            throw new RuntimeException("不能删除超级管理员");
        }
        return adminMapper.delete(id);
    }
    
    @Override
    public Admin login(String username, String password) {
        Admin admin = adminMapper.selectByUsername(username);
        
        if (admin == null) {
            return null;  // 用户不存在
        }
        
        // 验证密码（简单对比，生产环境用BCrypt）
        if (!password.equals(admin.getPassword())) {
            return null;  // 密码错误
        }
        
        // 检查状态
        if (admin.getStatus() == 0) {
            throw new RuntimeException("账号已被禁用");
        }
        
        // 更新最后登录时间
        adminMapper.updateLastLoginTime(admin.getId());
        
        // 不返回密码
        admin.setPassword(null);
        
        return admin;
    }
    
    @Override
    public int changePassword(Integer id, String oldPassword, String newPassword) {
        Admin admin = adminMapper.selectById(id);
        
        if (admin == null) {
            throw new RuntimeException("用户不存在");
        }
        
        // 验证旧密码
        if (!oldPassword.equals(admin.getPassword())) {
            throw new RuntimeException("旧密码错误");
        }
        
        // 更新密码
        admin.setPassword(newPassword);
        return adminMapper.update(admin);
    }
}


