package com.mvr.gateway.client;

import com.mvr.common.dto.ResponseWrapper;
import com.mvr.shared.model.ViolationDTO;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "violation-service")
public interface ViolationClient {

    @GetMapping("/violations/{id}")
    ResponseWrapper<ViolationDTO> getViolationById(@PathVariable("id") Long id);
}

