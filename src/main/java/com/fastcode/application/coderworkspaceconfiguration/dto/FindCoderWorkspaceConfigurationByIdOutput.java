package com.fastcode.application.coderworkspaceconfiguration.dto;

import java.util.Date;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindCoderWorkspaceConfigurationByIdOutput {

	private Integer cpuCores;
	private Integer memoryGb;
	private Integer gpus;
	private Integer diskGb;
	private Boolean autostartEnabled;
	private Boolean useContainerVm;

	private Long tenantId;
	private Long version;

}
