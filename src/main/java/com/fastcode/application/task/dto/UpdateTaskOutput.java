package com.fastcode.application.task.dto;

import java.util.Map;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateTaskOutput {

	private String description;
	private Long id;
	private String status;
	private String type;
	private Long appId;
	private String appsDescriptiveField;
	private String stepName;
	private String subType;
	private Map<String, Long> data;
	private Map<String, Object> response;
}