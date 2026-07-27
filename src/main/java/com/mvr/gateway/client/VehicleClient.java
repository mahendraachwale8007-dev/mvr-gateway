package com.mvr.gateway.client;

import com.mvr.common.dto.ResponseWrapper;
import com.mvr.shared.model.VehicleDTO;
import org.springframework.cloud.openfeign.FeignClient;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;

@FeignClient(name = "vehicle-service")
public interface VehicleClient {

    @GetMapping("/vehicles/{id}")
    ResponseWrapper<VehicleDTO> getVehicleById(@PathVariable("id") Long id);
}

