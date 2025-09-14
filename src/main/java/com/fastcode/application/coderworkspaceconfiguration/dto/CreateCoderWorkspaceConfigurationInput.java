package com.fastcode.application.coderworkspaceconfiguration.dto;

import java.util.Date;

import javax.persistence.Basic;
import javax.persistence.Column;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;

import com.fastcode.domain.model.OrganizationEntity;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateCoderWorkspaceConfigurationInput {

	private Integer cpuCores;
	private Integer memoryGb;
	private Integer gpus;
	private Integer diskGb;
	private Boolean autostartEnabled;
	private Boolean useContainerVm;

	private Long tenantId;

}
