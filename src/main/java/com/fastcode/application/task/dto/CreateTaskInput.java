package com.fastcode.application.task.dto;

import java.util.Map;

import org.hibernate.validator.constraints.Length;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateTaskInput {

	@Length(max = 2147483647, message = "description must be less than 2147483647 characters")
	private String description;

	@Length(max = 2147483647, message = "status must be less than 2147483647 characters")
	private String status;

	@Length(max = 2147483647, message = "type must be less than 2147483647 characters")
	private String type;

	private Long appId;
	private Long tenantId;
	private String stepName;
	private Map<String, Long> data;
	private Map<String, Object> response;
}
