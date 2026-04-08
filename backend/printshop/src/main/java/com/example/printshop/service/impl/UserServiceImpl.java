package com.example.printshop.service.impl;

import com.example.printshop.entity.User;
import com.example.printshop.mapper.UserMapper;
import com.example.printshop.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class UserServiceImpl implements UserService {
    @Autowired
    private UserMapper userMapper;

    @Override
    public User getUserById(Integer id) { return userMapper.selectById(id); }
    @Override
    public User getUserByOpenid(String openid) { return userMapper.selectByOpenid(openid); }
    @Override
    public int createUser(User user) { return userMapper.insert(user); }
    @Override
    public int updateUser(User user) { return userMapper.update(user); }
    @Override
    public int deleteUser(Integer id) { return userMapper.delete(id); }
    @Override
    public List<User> getAllUsers() { return userMapper.selectAll(); }
}