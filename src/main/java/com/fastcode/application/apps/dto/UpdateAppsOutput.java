package com.fastcode.application.apps.dto;

import java.util.Date;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class UpdateAppsOutput {

	private String authenticationType;
	private String authTable;	
	private Boolean userOnly;
	private String groupId;
	private String artifactId;
	private String destinationPath;
	private Date createdDate;
	private String description;
	private Boolean emailTemplateBuilder;
	private Boolean emailApi;
    private Boolean documentApi;
	private Boolean entityHistory;
	private Long id;
	private String jdbcUrl;
	private String jdbcUsername;
	private String jdbcPassword;
	private Boolean scheduler;
	private Boolean reporting;
	private Boolean registration;
	private String name;
	private Long creatorId;
	private String branchName;
	private Boolean isOnline;
	private String repositoryName;
	private String gitProvider;
	private String gitCompany;
    private Boolean auditTrail;
    private Boolean encryption;
    private Boolean processAdminApp;
 	private Boolean taskApp;
 	private Boolean internationalization;
}