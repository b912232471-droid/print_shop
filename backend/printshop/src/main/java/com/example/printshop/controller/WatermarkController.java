package com.example.printshop.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.util.MultiValueMap;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestTemplate;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

@RestController
@RequestMapping("/api/watermark")
public class WatermarkController {

    private static final Logger log = LoggerFactory.getLogger(WatermarkController.class);

    private final RestTemplate restTemplate;
    private final ObjectMapper objectMapper;

    @Value("${watermark.app-id}")
    private String appId;

    @Value("${watermark.app-secret}")
    private String appSecret;

    @Value("${watermark.gateway}")
    private String gateway;

    @Value("${watermark.timeout-ms:20000}")
    private Integer timeoutMs;

    public WatermarkController(RestTemplate restTemplate, ObjectMapper objectMapper) {
        this.restTemplate = restTemplate;
        this.objectMapper = objectMapper;
    }

    @GetMapping("/parse")
    public ResponseEntity<?> parse(
            @RequestParam("url") String url,
            @RequestParam(value = "is_title", required = false) Integer isTitle,
            @RequestParam(value = "dm_id", required = false) String dmId) {

        String normalizedUrl = normalizeUrl(url);
        if (normalizedUrl == null || normalizedUrl.isBlank()) {
            return ResponseEntity.badRequest().body(Map.of(
                    "code", -3,
                    "message", "url 无效"
            ));
        }

        Map<String, String> params = new LinkedHashMap<>();
        params.put("url", normalizedUrl);
        if (isTitle != null) {
            params.put("is_title", String.valueOf(isTitle));
        }
        if (dmId != null && !dmId.isBlank()) {
            params.put("dm_id", dmId);
        }
        params.put("app_secret", appSecret);

        String query = buildQueryString(params);

        // Build URL with query params
        String endpoint = gateway + "/api/parse";
        String fullUrl = endpoint + "?" + query;

        HttpHeaders headers = new HttpHeaders();
        headers.setAccept(Collections.singletonList(MediaType.APPLICATION_JSON));

        HttpEntity<MultiValueMap<String, String>> entity = new HttpEntity<>(null, headers);

        try {
            log.info("[watermark] request -> {}?{}", endpoint, buildSafeQueryForLog(params));
            ResponseEntity<String> response = restTemplate.exchange(fullUrl, HttpMethod.GET, entity, String.class);
            log.info("[watermark] status {} body {}", response.getStatusCode(), response.getBody());
            // 转成 Map 让前端拿到 code/data/message
            Map<?, ?> body = objectMapper.readValue(response.getBody(), Map.class);
            return ResponseEntity.status(response.getStatusCode()).body(body);
        } catch (RestClientException ex) {
            Map<String, Object> err = new HashMap<>();
            err.put("code", -1);
            err.put("message", "watermark gateway error: " + ex.getMessage());
            log.error("[watermark] gateway error", ex);
            return ResponseEntity.ok(err); // 返回 200 避免小程序直接判失败
        } catch (Exception parseEx) {
            Map<String, Object> err = new HashMap<>();
            err.put("code", -2);
            err.put("message", "parse gateway response failed: " + parseEx.getMessage());
            log.error("[watermark] parse error", parseEx);
            return ResponseEntity.ok(err);
        }
    }

    private String buildQueryString(Map<String, String> params) {
        return params.entrySet().stream()
                .sorted(Map.Entry.comparingByKey())
                .map(e -> e.getKey() + "=" + urlEncode(e.getValue()))
                .reduce((a, b) -> a + "&" + b)
                .orElse("");
    }

    private String buildSafeQueryForLog(Map<String, String> params) {
        Map<String, String> safeParams = new LinkedHashMap<>(params);
        if (safeParams.containsKey("app_secret")) {
            safeParams.put("app_secret", "***");
        }
        return buildQueryString(safeParams);
    }

    /**
     * 与文档一致：使用 urlencode（application/x-www-form-urlencoded 语义）
     * 空格编码为 +，用于 query 和签名保持一致。
     */
    private String urlEncode(String value) {
        return URLEncoder.encode(value, StandardCharsets.UTF_8);
    }

    /**
     * 从文本中提取第一个 http/https 链接，去掉前后无关文字，避免包含空格/中文导致网关报错
     */
    private String normalizeUrl(String raw) {
        if (raw == null) return null;
        String trimmed = raw.trim();
        Pattern p = Pattern.compile("(https?://\\S+)", Pattern.CASE_INSENSITIVE);
        Matcher m = p.matcher(trimmed);
        if (m.find()) {
            String hit = m.group(1);
            // 去掉末尾的标点或中文空格
            return hit.replaceAll("[，。；、]+$", "");
        }
        return trimmed;
    }
}
