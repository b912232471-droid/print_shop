package com.example.printshop.controller;

import com.example.printshop.entity.FileInfo;
import com.example.printshop.service.FileInfoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.io.FileSystemResource;
import org.springframework.core.io.Resource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/file")
public class FileInfoController {
    @Autowired
    private FileInfoService fileService;

    // 查询所有文件
    @GetMapping("/")
    public List<FileInfo> getAll() {
        return fileService.getAll();
    }

    // 查询单个文件
    @GetMapping("/{id}")
    public FileInfo getById(@PathVariable Integer id) {
        return fileService.getById(id);
    }

    // 查询订单关联的文件
    @GetMapping("/order/{orderId}")
    public List<FileInfo> getByOrder(@PathVariable Integer orderId) {
        return fileService.getByOrderId(orderId);
    }

    // 文件上传接口
    @PostMapping("/upload")
    public Map<String, Object> uploadFile(
            @RequestParam("file") MultipartFile file,
            @RequestParam("orderId") Integer orderId,
            @RequestParam(value = "originalFileName", required = false) String originalFileName) {
        Map<String, Object> result = new HashMap<>();
        
        if (file.isEmpty()) {
            result.put("code", 400);
            result.put("message", "文件为空");
            return result;
        }
        
        try {
            // 设置文件保存目录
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
            
            // 优先使用前端传递的原始文件名，否则使用 MultipartFile 的文件名
            String filename = originalFileName;
            if (filename == null || filename.isEmpty()) {
                filename = file.getOriginalFilename();
                // 修复中文文件名乱码（仅当从 MultipartFile 获取时需要转换）
                if (filename != null) {
                    filename = new String(filename.getBytes("ISO-8859-1"), "UTF-8");
                }
            }
            
            // 获取文件扩展名
            String suffix = "";
            String nameWithoutExt = filename;
            if (filename != null && filename.contains(".")) {
                suffix = filename.substring(filename.lastIndexOf("."));
                nameWithoutExt = filename.substring(0, filename.lastIndexOf("."));
            }
            
            // 生成磁盘文件名：使用纯英文（避免中文文件名在服务器上的兼容性问题）
            // 格式：order_{订单号}_{时间戳}_{UUID前8位}.扩展名
            String timestamp = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
            String uuid = UUID.randomUUID().toString().substring(0, 8);
            String savedFilename = "order_" + orderId + "_" + timestamp + "_" + uuid + suffix;
            
            // 保存文件到磁盘（使用英文文件名）
            File dest = new File(uploadDir + savedFilename);
            file.transferTo(dest);
            
            // 保存文件信息到数据库（保存原始中文文件名用于显示）
            FileInfo fileInfo = new FileInfo();
            fileInfo.setOrderId(orderId);
            fileInfo.setFileName(filename);  // 保存原始文件名（可能包含中文）
            fileInfo.setFileUrl("/files/" + savedFilename);  // 保存磁盘文件名（纯英文）
            fileInfo.setUploadTime(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()));
            fileService.add(fileInfo);
            
            result.put("code", 200);
            result.put("message", "上传成功");
            result.put("fileUrl", "/files/" + savedFilename);
            result.put("fileId", fileInfo.getId());
        } catch (Exception e) {
            result.put("code", 500);
            result.put("message", "上传失败：" + e.getMessage());
        }
        
        return result;
    }

    // 删除文件
    @DeleteMapping("/{id}")
    public int delete(@PathVariable Integer id) {
        return fileService.delete(id);
    }
    
    // 文件下载接口（带正确的响应头）
    @GetMapping("/download/{fileId}")
    public ResponseEntity<Resource> downloadFile(@PathVariable Integer fileId) {
        try {
            // 从数据库获取文件信息
            FileInfo fileInfo = fileService.getById(fileId);
            if (fileInfo == null) {
                return ResponseEntity.notFound().build();
            }
            
            // 构建文件路径
            String uploadDir = "/www/wwwroot/printshop/files/";
            File dir = new File(uploadDir);
            if (!dir.exists()) {
                uploadDir = System.getProperty("user.dir") + "/files/";
            }
            
            // fileUrl 格式是 /files/xxx，需要去掉 /files/ 前缀
            String filename = fileInfo.getFileUrl().replace("/files/", "");
            File file = new File(uploadDir + filename);
            
            if (!file.exists()) {
                return ResponseEntity.notFound().build();
            }
            
            // 创建资源
            Resource resource = new FileSystemResource(file);
            
            // 对文件名进行 URL 编码，支持中文
            String encodedFilename = URLEncoder.encode(fileInfo.getFileName(), StandardCharsets.UTF_8.toString())
                    .replaceAll("\\+", "%20");
            
            // 设置响应头
            return ResponseEntity.ok()
                    .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename*=UTF-8''" + encodedFilename)
                    .header(HttpHeaders.CONTENT_TYPE, MediaType.APPLICATION_OCTET_STREAM_VALUE)
                    .body(resource);
                    
        } catch (Exception e) {
            e.printStackTrace();
            return ResponseEntity.internalServerError().build();
        }
    }
    
    // 上传头像
    @PostMapping("/avatar")
    public Map<String, Object> uploadAvatar(@RequestParam("file") MultipartFile file) {
        Map<String, Object> result = new HashMap<>();
        
        if (file.isEmpty()) {
            result.put("code", 400);
            result.put("message", "文件为空");
            return result;
        }
        
        try {
            // 设置头像保存目录
            String uploadDir = "/www/wwwroot/printshop/files/avatars/";
            File dir = new File(uploadDir);
            
            if (!dir.exists()) {
                uploadDir = System.getProperty("user.dir") + "/files/avatars/";
                dir = new File(uploadDir);
                if (!dir.exists()) {
                    dir.mkdirs();
                }
            }
            
            // 生成唯一文件名
            String originalFilename = file.getOriginalFilename();
            String suffix = ".jpg";  // 默认jpg格式
            if (originalFilename != null && originalFilename.contains(".")) {
                suffix = originalFilename.substring(originalFilename.lastIndexOf("."));
            }
            String filename = "avatar_" + System.currentTimeMillis() + suffix;
            
            // 保存文件
            File dest = new File(uploadDir + filename);
            file.transferTo(dest);
            
            result.put("code", 200);
            result.put("message", "上传成功");
            result.put("avatarUrl", "/api/files/avatars/" + filename);
        } catch (Exception e) {
            result.put("code", 500);
            result.put("message", "上传失败：" + e.getMessage());
        }
        
        return result;
    }

    // 上传店铺图片
    @PostMapping("/store-image")
    public Map<String, Object> uploadStoreImage(@RequestParam("file") MultipartFile file) {
        Map<String, Object> result = new HashMap<>();
        
        if (file.isEmpty()) {
            result.put("code", 400);
            result.put("message", "文件为空");
            return result;
        }
        
        try {
            // 设置店铺图片保存目录
            String uploadDir = "/www/wwwroot/printshop/files/stores/";
            File dir = new File(uploadDir);
            
            if (!dir.exists()) {
                uploadDir = System.getProperty("user.dir") + "/files/stores/";
                dir = new File(uploadDir);
                if (!dir.exists()) {
                    dir.mkdirs();
                }
            }
            
            // 生成唯一文件名
            String originalFilename = file.getOriginalFilename();
            String suffix = ".jpg";
            if (originalFilename != null && originalFilename.contains(".")) {
                suffix = originalFilename.substring(originalFilename.lastIndexOf("."));
            }
            String filename = "store_" + System.currentTimeMillis() + suffix;
            
            // 保存文件
            File dest = new File(uploadDir + filename);
            file.transferTo(dest);
            
            result.put("code", 200);
            result.put("message", "上传成功");
            result.put("imageUrl", "/api/files/stores/" + filename);
        } catch (Exception e) {
            result.put("code", 500);
            result.put("message", "上传失败：" + e.getMessage());
        }
        
        return result;
    }
}