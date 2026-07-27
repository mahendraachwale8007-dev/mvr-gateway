package com.mvr.gateway.client;

import com.mvr.common.dto.ResponseWrapper;
import com.mvr.shared.model.ClaimDTO;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "claims-service")
public interface ClaimsClient {

    @GetMapping("/claims/{id}")
    ResponseWrapper<ClaimDTO> getClaimById(@PathVariable("id") Long id);
}

