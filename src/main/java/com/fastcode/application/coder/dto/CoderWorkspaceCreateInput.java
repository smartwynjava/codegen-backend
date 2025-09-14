package com.fastcode.application.coder.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CoderWorkspaceCreateInput {
	Boolean autostart_enabled;
	int cpu_cores;
	int disk_gb;
	int gpus;
	String image_id;
	String image_tag;
	int memory_gb;
	String name;
	String org_id;
	Boolean use_container_vm;
	String resource_pool_id;
}
