package com.fastcode.application.coder.dto;

import java.util.List;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ResourcePoolRes {
	List<ResourcePool> kubernetes;
	List<Object> ec2;
	
}
