package com.fastcode.application.apps.dto;

import java.util.Date;
import java.util.List;

import lombok.Getter;
import lombok.Setter;

import org.json.simple.JSONObject;

@Getter @Setter
public class FindAppsByIdOutput {

	private JSONObject authenticationInfoObj;
	private JSONObject descriptiveFieldMappingObj;
	private JSONObject sortFieldMappingObj;
	private JSONObject entitiesFieldsForFrontendObj;
	private JSONObject excludeEntitiesObj;
	private JSONObject excludeEntitiesForBackendObj;
	private JSONObject excludeEntitiesAppServiceForBackendObj;
	private JSONObject existingEntitiesList;
	private JSONObject byteFieldsMappingObj;
	private JSONObject customPrimaryKeyMapObj;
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
    private Long workspaceId;
    private String schema;
    private Long version;
    private Boolean processAdminApp;
 	private Boolean processManagement;
	private String generationType;
	private String hostName;
	private String port;
	private String databaseName;
	private String datasourceType;
	private String serviceType;
	private String serviceValue;
 	private Boolean internationalization;

}
