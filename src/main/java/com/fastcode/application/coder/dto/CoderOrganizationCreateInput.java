package com.fastcode.application.coder.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CoderOrganizationCreateInput {

	private int auto_off_threshold;
	private int cpu_provisioning_rate;
//	private Boolean default;
	private String description;
	private int memory_provisioning_rate;
	private String name;
}
