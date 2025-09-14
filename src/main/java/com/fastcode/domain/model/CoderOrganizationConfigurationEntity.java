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
@Table(name = "coder_organization_configuration", schema = "sample")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class CoderOrganizationConfigurationEntity extends AbstractEntity {
	@Basic
	@Column(name = "auto_off_threshold")
	private Integer autoOffThreshold;

	@Basic
	@Column(name = "cpu_provisioning_rate")
	private Integer cpuProvisioningRate;

	@Basic
	@Column(name = "memory_provisioning_rate")
	private Integer memoryProvisioningRate;
	
	@Basic
	@Column(name = "description")
	private String description;

	@Id
	@Basic
	@Column(name = "tenantId")
	private Long tenantId;
	
	@ManyToOne
	@JoinColumn(name = "tenantId", insertable=false, updatable=false)
	private OrganizationEntity organization;
}
