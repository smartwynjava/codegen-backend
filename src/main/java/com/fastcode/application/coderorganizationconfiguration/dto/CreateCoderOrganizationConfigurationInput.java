package com.fastcode.application.coderorganizationconfiguration.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateCoderOrganizationConfigurationInput {

	private Integer autoOffThreshold;
	private Integer cpuProvisioningRate;
	private Integer memoryProvisioningRate;
	private String description;
	private Long tenantId;

}
