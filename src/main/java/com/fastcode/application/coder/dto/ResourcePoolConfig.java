package com.fastcode.application.coder.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ResourcePoolConfig {
	String cluster_address;
	String default_namespace;
	String storage_class;
	String cluster_domain_suffix;
    Boolean ssh_enabled;
}
