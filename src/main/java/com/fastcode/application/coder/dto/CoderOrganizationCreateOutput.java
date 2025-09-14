package com.fastcode.application.coder.dto;

import java.util.Date;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CoderOrganizationCreateOutput {

	String id;
	String name;
	String description;
//	Boolean default;
	int environment_count;
	int workspace_count;
	
//	"members": [],
    Date created_at;
	Date updated_at;
    int auto_off_threshold;
    int cpu_provisioning_rate;
    int memory_provisioning_rate;
    
}
