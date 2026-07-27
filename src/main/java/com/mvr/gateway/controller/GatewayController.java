package com.mvr.gateway.controller;

import com.mvr.common.dto.ResponseWrapper;
import com.mvr.gateway.service.GatewayService;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class GatewayController {

    private final GatewayService gatewayService;

    @GetMapping("/drivers/{id}")
    public ResponseWrapper<Object> getDriver(@PathVariable Long id) {
        return ResponseWrapper.ok(gatewayService.getDriver(id));
    }

    @GetMapping("/vehicles/{id}")
    public ResponseWrapper<Object> getVehicle(@PathVariable Long id) {
        return ResponseWrapper.ok(gatewayService.getVehicle(id));
    }

    @GetMapping("/licenses/{id}")
    public ResponseWrapper<Object> getLicense(@PathVariable Long id) {
        return ResponseWrapper.ok(gatewayService.getLicense(id));
    }

    @GetMapping("/violations/{id}")
    public ResponseWrapper<Object> getViolation(@PathVariable Long id) {
        return ResponseWrapper.ok(gatewayService.getViolation(id));
    }

    @GetMapping("/policies/{id}")
    public ResponseWrapper<Object> getPolicy(@PathVariable Long id) {
        return ResponseWrapper.ok(gatewayService.getPolicy(id));
    }

    @GetMapping("/claims/{id}")
    public ResponseWrapper<Object> getClaim(@PathVariable Long id) {
        return ResponseWrapper.ok(gatewayService.getClaim(id));
    }

    @GetMapping("/notifications/{id}")
    public ResponseWrapper<Object> getNotification(@PathVariable Long id) {
        return ResponseWrapper.ok(gatewayService.getNotification(id));
    }

    @GetMapping("/health")
    public String health() {
        return "UP";
    }
}

