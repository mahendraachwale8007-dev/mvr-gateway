package com.mvr.gateway.client;

import com.mvr.common.dto.ResponseWrapper;
import com.mvr.shared.model.PolicyDTO;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "policy-service")
public interface PolicyClient {

    @GetMapping("/policies/{id}")
    ResponseWrapper<PolicyDTO> getPolicyById(@PathVariable("id") Long id);
}

