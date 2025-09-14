package com.fastcode.application.coder.dto;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Setter @Getter
public class CoderImageOutput {
	String created_at;
	int default_cpu_cores;
	int default_disk_gb;
	int default_memory_gb;
	CoderImageTag default_tag;
	Boolean deprecated;
	String description;
	String id;
	String organization_id;
	Registry registry;
	String repository;
	String updated_at;
	String url;
	List<String> user_ids;
	List<CoderWorkspaceOutput> workspaces;
}
