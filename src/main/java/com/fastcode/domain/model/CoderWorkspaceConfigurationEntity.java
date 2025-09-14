package com.fastcode.domain.model;

import javax.persistence.Basic;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.Table;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "coder_workspace_configuration", schema = "sample")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class CoderWorkspaceConfigurationEntity extends AbstractEntity {

	@Basic
	@Column(name = "cpu_cores")
	private Integer cpuCores;

	@Basic
	@Column(name = "memory_gb")
	private Integer memoryGb;

	@Basic
	@Column(name = "gpus")
	private Integer gpus;
	
	@Basic
	@Column(name = "disk_gb")
	private Integer diskGb;
	
	@Basic
	@Column(name = "auto_start_enabled")
	private Boolean autostartEnabled;
	
	@Basic
	@Column(name = "user_container_vm")
	private Boolean useContainerVm;

	@Id
	@Basic
	@Column(name = "tenantId")
	private Long tenantId;
	
	@ManyToOne
	@JoinColumn(name = "tenantId", insertable=false, updatable=false)
	private OrganizationEntity organization;
}
