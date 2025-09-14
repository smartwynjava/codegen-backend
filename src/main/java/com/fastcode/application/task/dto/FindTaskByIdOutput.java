package com.fastcode.application.task.dto;

import java.util.Map;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindTaskByIdOutput {

	private String description;
	private Long id;
	private String status;
	private String type;
	private Long appId;
	private String appsDescriptiveField;
	private Long version;
	private String stepName;
	private Map<String, Long> dataObj;
	private Map<String, Object> responseObj;
}
