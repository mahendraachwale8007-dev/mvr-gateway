package com.mvr.gateway.service;

import com.mvr.gateway.client.*;
import com.mvr.shared.model.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class GatewayService {

    private final DriverClient driverClient;
    private final VehicleClient vehicleClient;
    private final LicenseClient licenseClient;
    private final ViolationClient violationClient;
    private final PolicyClient policyClient;
    private final ClaimsClient claimsClient;
    private final NotificationClient notificationClient;

    public DriverDTO getDriver(Long id) {
        return driverClient.getDriverById(id).getData();
    }

    public VehicleDTO getVehicle(Long id) {
        return vehicleClient.getVehicleById(id).getData();
    }

    public LicenseDTO getLicense(Long id) {
        return licenseClient.getLicenseById(id).getData();
    }

    public ViolationDTO getViolation(Long id) {
        return violationClient.getViolationById(id).getData();
    }

    public PolicyDTO getPolicy(Long id) {
        return policyClient.getPolicyById(id).getData();
    }

    public ClaimDTO getClaim(Long id) {
        return claimsClient.getClaimById(id).getData();
    }

    public Object getNotification(Long id) {
        return notificationClient.getNotificationById(id).getData();
    }
}

