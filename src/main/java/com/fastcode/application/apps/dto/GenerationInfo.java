package com.fastcode.application.apps.dto;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import javax.validation.constraints.NotNull;

import org.hibernate.validator.constraints.Length;

import com.fastcode.entitycodegen.AuthenticationInfo;
import com.fastcode.entitycodegen.FieldDetails;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GenerationInfo {

	private Long appId;
	private Long tenantId;
	private Long workspaceId;
	private String name;
	private String description;
	private String groupId;
	private String artifactId;
	private String schema;
	private String generationType;
	private String jdbcUsername;

	@NotNull
	private String jdbcPassword;
	private String destinationPath;
	private AuthenticationInfo authenticationInfo;
	private Map<String, String> descriptiveFieldMapping;
	private Map<String, String> sortFieldMapping;
	private Map<String, Map<String, Map<String, Object>>> entitiesFieldsForFrontend;
	private Map<String, Map<String, ByteMappingEnum>> byteFieldsMapping;
	private Map<String, List<FieldDetails>> customPrimaryKeyMap;
	private List<String> excludeEntitiesForFrontendComponent = new ArrayList<>();
	private List<String> excludeEntitiesForBackend = new ArrayList<>();
	private List<String> excludeEntitiesAppServiceForBackend = new ArrayList<>();
	private List<String> excludeEntitiesAudit = new ArrayList<>();
	private Map<String, String> existingEntities;
	private List<String> deletedEntities = new ArrayList<>();
	private List<String> newEntities = new ArrayList<>();
	private Boolean entityHistory = false;
	private Boolean auditTrail = false;
	private Boolean encryption = true;
	private Boolean upgrade = false;
	private Boolean scheduler = false;
	private Boolean registration = false;
	private Boolean emailTemplateBuilder = false;
	private Boolean emailApi = false;
    private Boolean documentApi = false;
	private Boolean reporting = false;
	private Boolean isOnline = false;
	private String branchName;
	private Boolean testCases = true;
	private Boolean processManagement = false;
	private Boolean processAdminApp = false;
	private Boolean internationalization = false;

	@Length(max = 255, message = "hostName must be less than 255 characters")
	private String hostName;

	private String port;

	@Length(max = 255, message = "databaseName must be less than 255 characters")
	private String databaseName;

	@Length(max = 255, message = "datasourceType must be less than 255 characters")
	private String datasourceType;

	@Length(max = 255, message = "serviceType must be less than 255 characters")
	private String serviceType;

	@Length(max = 255, message = "serviceValue must be less than 255 characters")
	private String serviceValue;
}
