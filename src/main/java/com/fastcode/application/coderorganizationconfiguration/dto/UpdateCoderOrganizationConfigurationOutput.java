package com.fastcode.application.coderorganizationconfiguration.dto;

import java.util.Date;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateCoderOrganizationConfigurationOutput {

	private Integer autoOffThreshold;
	private Integer cpuProvisioningRate;
	private Integer memoryProvisioningRate;
	private String description;
	private Long tenantId;

}