package com.example.printshop.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.io.File;

@Configuration
public class WebConfig implements WebMvcConfigurer {
    
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // 配置文件访问路径
        // 访问 /api/files/** 时，映射到文件存储目录
        
        String uploadDir = "/www/wwwroot/printshop/files/";
        File dir = new File(uploadDir);
        
        // 如果生产环境目录不存在，使用本地开发目录
        if (!dir.exists()) {
            uploadDir = System.getProperty("user.dir") + "/files/";
            dir = new File(uploadDir);
            if (!dir.exists()) {
                dir.mkdirs();
            }
        }
        
        System.out.println("静态文件目录: " + uploadDir);
        
        // 确保目录以/结尾
        if (!uploadDir.endsWith("/")) {
            uploadDir += "/";
        }
        
        // 配置文件访问（包括子目录avatars）
        registry.addResourceHandler("/api/files/**")
                .addResourceLocations("file:" + uploadDir);
        
        // 创建头像目录
        String avatarDir = uploadDir + "avatars/";
        File avatarDirFile = new File(avatarDir);
        if (!avatarDirFile.exists()) {
            avatarDirFile.mkdirs();
        }
        System.out.println("头像目录: " + avatarDir);
    }
}


