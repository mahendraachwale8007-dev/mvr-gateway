package com.mvr.gateway.client;

import com.mvr.common.dto.ResponseWrapper;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "notification-service")
public interface NotificationClient {

    @GetMapping("/notifications/{id}")
    ResponseWrapper<Object> getNotificationById(@PathVariable("id") Long id);
}

