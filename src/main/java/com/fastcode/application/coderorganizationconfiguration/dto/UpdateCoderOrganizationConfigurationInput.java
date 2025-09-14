package com.fastcode.application.coderorganizationconfiguration.dto;

import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateCoderOrganizationConfigurationInput {

	private Integer autoOffThreshold;
	private Integer cpuProvisioningRate;
	private Integer memoryProvisioningRate;
	private String description;
	private Long tenantId;
	private Long version;


}
