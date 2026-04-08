package com.example.printshop.controller;

import com.example.printshop.entity.Admin;
import com.example.printshop.service.AdminService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin")
public class AdminController {
    
    @Autowired
    private AdminService adminService;
    
    /**
     * 管理员登录
     */
    @PostMapping("/login")
    public Map<String, Object> login(@RequestBody Map<String, String> params) {
        Map<String, Object> result = new HashMap<>();
        
        String username = params.get("username");
        String password = params.get("password");
        
        try {
            Admin admin = adminService.login(username, password);
            
            if (admin != null) {
                result.put("code", 200);
                result.put("message", "登录成功");
                result.put("data", admin);
            } else {
                result.put("code", 401);
                result.put("message", "用户名或密码错误");
            }
        } catch (Exception e) {
            result.put("code", 500);
            result.put("message", e.getMessage());
        }
        
        return result;
    }
    
    /**
     * 注册新管理员
     */
    @PostMapping("/register")
    public Map<String, Object> register(@RequestBody Admin admin) {
        Map<String, Object> result = new HashMap<>();
        
        try {
            int rows = adminService.register(admin);
            
            if (rows > 0) {
                result.put("code", 200);
                result.put("message", "注册成功");
            } else {
                result.put("code", 500);
                result.put("message", "注册失败");
            }
        } catch (Exception e) {
            result.put("code", 500);
            result.put("message", e.getMessage());
        }
        
        return result;
    }
    
    /**
     * 获取所有管理员
     */
    @GetMapping("/")
    public List<Admin> getAll() {
        List<Admin> admins = adminService.getAll();
        // 清除密码
        admins.forEach(admin -> admin.setPassword(null));
        return admins;
    }
    
    /**
     * 获取管理员详情
     */
    @GetMapping("/{id}")
    public Admin getById(@PathVariable Integer id) {
        Admin admin = adminService.getById(id);
        if (admin != null) {
            admin.setPassword(null);  // 不返回密码
        }
        return admin;
    }
    
    /**
     * 更新管理员信息
     */
    @PutMapping("/")
    public int update(@RequestBody Admin admin) {
        // 不允许通过这个接口修改密码
        Admin existing = adminService.getById(admin.getId());
        admin.setPassword(existing.getPassword());
        
        return adminService.update(admin);
    }
    
    /**
     * 删除管理员
     */
    @DeleteMapping("/{id}")
    public Map<String, Object> delete(@PathVariable Integer id) {
        Map<String, Object> result = new HashMap<>();
        
        try {
            // 1. 获取要删除的管理员信息
            Admin admin = adminService.getById(id);
            
            if (admin == null) {
                result.put("code", 404);
                result.put("success", false);
                result.put("message", "管理员不存在");
                return result;
            }
            
            // 2. 保护超级管理员
            if ("superadmin".equals(admin.getRole())) {
                result.put("code", 403);
                result.put("success", false);
                result.put("message", "不能删除超级管理员");
                return result;
            }
            
            // 3. 保护admin账户（初始管理员）
            if ("admin".equals(admin.getUsername())) {
                result.put("code", 403);
                result.put("success", false);
                result.put("message", "不能删除初始管理员账户");
                return result;
            }
            
            // 4. 执行删除
            int rows = adminService.delete(id);
            result.put("code", 200);
            result.put("success", true);
            result.put("message", "删除成功");
        } catch (Exception e) {
            result.put("code", 500);
            result.put("success", false);
            result.put("message", e.getMessage());
        }
        
        return result;
    }
    
    /**
     * 修改密码
     */
    @PostMapping("/change-password")
    public Map<String, Object> changePassword(@RequestBody Map<String, String> params) {
        Map<String, Object> result = new HashMap<>();
        
        try {
            Integer id = Integer.parseInt(params.get("id"));
            String oldPassword = params.get("oldPassword");
            String newPassword = params.get("newPassword");
            
            int rows = adminService.changePassword(id, oldPassword, newPassword);
            
            if (rows > 0) {
                result.put("code", 200);
                result.put("message", "密码修改成功");
            } else {
                result.put("code", 500);
                result.put("message", "密码修改失败");
            }
        } catch (Exception e) {
            result.put("code", 500);
            result.put("message", e.getMessage());
        }
        
        return result;
    }
}


