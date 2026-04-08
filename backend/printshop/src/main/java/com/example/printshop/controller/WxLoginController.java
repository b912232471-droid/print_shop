package com.example.printshop.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.web.bind.annotation.*;
import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/wx")
public class WxLoginController {
    
    // 微信小程序配置
    private static final String APP_ID = "wxea2f9214c1090305";
    private static final String APP_SECRET = "5a85dc10c4d7666f9142d3d48cdc47d7";
    
    /**
     * 小程序登录：用code换取openid
     * @param code 小程序wx.login()获取的code
     * @return openid和session_key
     */
    @GetMapping("/login")
    public Map<String, Object> wxLogin(@RequestParam String code) {
        Map<String, Object> result = new HashMap<>();
        
        try {
            // 构建微信API URL
            String apiUrl = String.format(
                "https://api.weixin.qq.com/sns/jscode2session?appid=%s&secret=%s&js_code=%s&grant_type=authorization_code",
                APP_ID, APP_SECRET, code
            );
            
            // 发送HTTP GET请求
            URL url = new URL(apiUrl);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(5000);
            
            // 读取响应
            BufferedReader reader = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = reader.readLine()) != null) {
                response.append(line);
            }
            reader.close();
            
            // 解析JSON
            ObjectMapper mapper = new ObjectMapper();
            Map<String, Object> wxResponse = mapper.readValue(response.toString(), Map.class);
            
            System.out.println("微信API响应: " + wxResponse);
            
            if (wxResponse.containsKey("openid")) {
                result.put("success", true);
                result.put("openid", wxResponse.get("openid"));
                result.put("sessionKey", wxResponse.get("session_key"));
            } else {
                result.put("success", false);
                result.put("error", "获取OpenID失败：" + wxResponse.get("errmsg"));
            }
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("error", "微信登录异常：" + e.getMessage());
        }
        
        return result;
    }
}


