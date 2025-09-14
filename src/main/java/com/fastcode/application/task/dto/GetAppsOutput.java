package com.fastcode.application.task.dto;

import java.util.Date;
import java.util.Map;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GetAppsOutput {
	
	private String artifactId;
	private String authMethod;
	private String authTable;
	private Date createdDate;
	private String description;
	private String destinationPath;
	private Boolean emailTemplates;
	private Boolean entityHistory;
	private String groupId;
	private Long id;
	private String jdbcPassword;
	private String jdbcUrl;
	private String jdbcUsername;
	private String name;
	private Boolean processAdminApp;
	private Boolean processManagement;
	private Boolean scheduler;
	private String schema;
	private Boolean upgrade;
	private Long userId;
	private Boolean userOnly;
	private Long taskId;
	private String stepName;
	private Map<String, Long> data;
}
