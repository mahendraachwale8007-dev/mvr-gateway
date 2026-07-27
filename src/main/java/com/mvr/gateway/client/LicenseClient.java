package com.mvr.gateway.client;

import com.mvr.common.dto.ResponseWrapper;
import com.mvr.shared.model.LicenseDTO;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "license-service")
public interface LicenseClient {

    @GetMapping("/licenses/{id}")
    ResponseWrapper<LicenseDTO> getLicenseById(@PathVariable("id") Long id);
}

