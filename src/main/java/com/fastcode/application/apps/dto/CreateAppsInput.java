package com.fastcode.application.apps.dto;

import java.util.Date;
import java.util.List;
import java.util.Map;

import javax.persistence.Temporal;
import javax.persistence.TemporalType;
import javax.validation.constraints.NotNull;
import javax.validation.constraints.Pattern;

import org.hibernate.validator.constraints.Length;

import com.fastcode.entitycodegen.FieldDetails;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateAppsInput {
	
	@NotNull(message = "workspaceId should not be null")
	private Long workspaceId;

	private String authenticationType;
	
	@Length(max = 255, message = "schema must be less than 255 characters")
	private String schema;

	@NotNull
	@Length(max = 255, message = "groupId must be less than 255 characters")
	@Pattern(regexp = "^(?:[*]*[a-zA-Z0-9.-]){4}[*a-zA-Z0-9.-]*$", message = "GroupId is not valid")
	private String groupId;

	@NotNull
	@Length(max = 255, message = "artifactId must be less than 255 characters")
	@Pattern(regexp = "^[a-zA-Z0-9]*$", message = "ArtifactId is not valid")
	private String artifactId;

	@Length(max = 50, message = "destinationPath must be less than 50 characters")
	private String destinationPath;
	
	private Boolean auditTrail;
	
	private Boolean encryption;

	private Boolean upgrade;

	private Boolean internationalization;

	private Date createdDate;
	
	@Temporal(TemporalType.DATE)
	private Date testDate;

	@Length(max = 500, message = "description must be less than 500 characters")
	private String description;

	private Boolean emailTemplateBuilder;
	
	private Boolean entityHistory;
	
	@NotNull
	@Length(max = 255, message = "jdbcUsername must be less than 255 characters")
	private String jdbcUsername;

	@NotNull
	@Length(max = 255, message = "jdbcPassword must be less than 255 characters")
	private String jdbcPassword;
	
	@Length(max = 255, message = "hostName must be less than 255 characters")
	private String hostName;
	
	private String port;
	
    @Length(max = 255, message = "databaseName must be less than 255 characters")
	private String databaseName;
    
	@Length(max = 255, message = "datasourceType must be less than 255 characters")
	@NotNull
	private String datasourceType;
	
	@Length(max = 255, message = "serviceType must be less than 255 characters")
	private String serviceType;
	
	@Length(max = 255, message = "serviceValue must be less than 255 characters")
	private String serviceValue;

	private Boolean jobsScheduler;
	
	private Boolean emailApi;
	
	private Boolean documentApi;
	
	private Boolean reporting;

	@NotNull
	@Length(max = 255, message = "App name must be less than 255 characters")
	private String name;

	private Long creatorId;
	
	private Boolean isOnline;
	
	private String branchName;
	
	@Length(max = 255 , message = "repositoryName must be less than 255 characters")
	private String repositoryName;
	
	@Length(max = 255 , message = "gitProvider must be less than 255 characters")
	private String gitProvider;

	@Length(max = 255 , message = "gitCompany must be less than 255 characters")
	private String gitCompany;
	
	private Boolean processAdminApp;
 	private Boolean processManagement;
 	
 	private Long appId;
 	private Long tenantId;
 	
 	private Map<String, List<FieldDetails>> customPrimaryKeyMap;
}
