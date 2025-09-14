package com.fastcode.application.coderworkspaceconfiguration.dto;

import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateCoderWorkspaceConfigurationInput {

	private Integer cpuCores;
	private Integer memoryGb;
	private Integer gpus;
	private Integer diskGb;
	private Boolean autostartEnabled;
	private Boolean useContainerVm;

	private Long tenantId;
	private Long version;


}
