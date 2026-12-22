package com.example.app.controller;

import com.example.app.dto.ApiResponse;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/v1/health")
public class HealthController {

    private final String appName;

    public HealthController(@Value("${spring.application.name:app}") String appName) {
        this.appName = appName;
    }

    @GetMapping
    public ResponseEntity<ApiResponse<Map<String, String>>> health() {
        Map<String, String> payload = Map.of(
                "status", "UP",
                "service", appName
        );
        return ResponseEntity.ok(ApiResponse.ok("Service is running", payload));
    }
}
