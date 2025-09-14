package com.fastcode.application.coder.dto;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ResourcePool {
	String id;
	String name;
	String status;
    Boolean built_in;
    List<String> org_whitelist;
	String envproxy_access_url;
	String devurl_host;
	String error_message;
	String cordon_reason;
	ResourcePoolConfig config;
}
