package com.fastcode.application.coder.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CoderImageInput {
	int default_cpu_cores;
	int default_disk_gb;
	int default_memory_gb;
	String description;
	String org_id;
	String registry_id;
	String repository;
	String tag;
	String url;
}
