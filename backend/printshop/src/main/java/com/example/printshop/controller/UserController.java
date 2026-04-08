package com.example.printshop.controller;

import com.example.printshop.entity.User;
import com.example.printshop.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/user")
public class UserController {
    @Autowired
    private UserService userService;

    @GetMapping("/{id}")
    public User getUser(@PathVariable Integer id) { return userService.getUserById(id); }

    @GetMapping("/openid/{openid}")
    public User getUserByOpenid(@PathVariable String openid) { return userService.getUserByOpenid(openid); }

    @PostMapping("/")
    public Integer createUser(@RequestBody User user) { 
        userService.createUser(user);
        return user.getId();  // 返回自动生成的用户ID
    }

    @PutMapping("/")
    public int updateUser(@RequestBody User user) { return userService.updateUser(user); }

    @DeleteMapping("/{id}")
    public Map<String, Object> deleteUser(@PathVariable Integer id) {
        Map<String, Object> response = new HashMap<>();
        
        // 1. 检查是否是admin账户（假设admin的ID是1，或者通过username判断）
        User user = userService.getUserById(id);
        if (user == null) {
            response.put("success", false);
            response.put("message", "用户不存在");
            return response;
        }
        
        // 2. 保护admin账户（通过ID或username判断）
        if (id == 1 || "admin".equals(user.getUsername())) {
            response.put("success", false);
            response.put("message", "无法删除管理员账户");
            return response;
        }
        
        // 3. 执行删除
        int result = userService.deleteUser(id);
        response.put("success", result > 0);
        response.put("message", result > 0 ? "删除成功" : "删除失败");
        return response;
    }

    @GetMapping("/")
    public List<User> getAllUsers() {
        return userService.getAllUsers();
    }
}