package com.fastcode.domain.model;

import javax.persistence.*;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.json.simple.JSONObject;

import java.util.*;

@Entity
@Table(name = "apps", schema = "sample")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class AppsEntity extends AbstractEntity {

//	@Basic
//	@Column(name = "is_default_auth_table", nullable = true)
//	private Boolean isDefaultAuthTable ;

	@Basic
	@Column(name = "schema", nullable = true, length =255)
	private String schema; 
	
	@Basic
	@Column(name = "groupId", nullable = false, length =255)
	private String groupId;
	
	@Basic
	@Column(name = "artifactId", nullable = false, length =255)
	private String artifactId;
	
	@Basic
	@Column(name = "destinationPath", nullable = false, length = 510)
	private String destinationPath;
	
	@Basic
	@Column(name = "auditTrail", nullable = true)
	private Boolean auditTrail = false;
	
	@Basic
	@Column(name = "upgrade", nullable = true)
	private Boolean upgrade = false;
	
	@Basic
	@Column(name = "createdDate", nullable = true)
	private Date createdDate;
	
	@Basic
	@Column(name = "description", nullable = true, length =500)
	private String description;
	
	@Basic
	@Column(name = "emailTemplateBuilder", nullable = true)
	private Boolean emailTemplateBuilder = false;
	
	@Basic
	@Column(name = "emailApi", nullable = true)
	private Boolean emailApi = false;
	
	@Basic
	@Column(name = "documentApi", nullable = true)
	private Boolean documentApi = false;
	
	@Basic
	@Column(name = "entityHistory", nullable = true)
	private Boolean entityHistory = false;
	
	@Id
	@EqualsAndHashCode.Include()
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "id", nullable = false)
	private Long id;
	
	@Basic
	@Column(name = "sourceBranch", nullable = true, length =255)
	private String sourceBranch;
	
	@Basic
	@Column(name = "generationType", nullable = true, length =255)
	private String generationType;
	
	@Basic
	@Column(name = "jdbcUsername", nullable = false, length =255)
	private String jdbcUsername;
	
	@Basic
	@Column(name = "hostName", nullable = false, length =255)
	private String hostName;
	
	@Basic
	@Column(name = "port", nullable = false)
	private String port;
	
	@Basic
	@Column(name = "databaseName", nullable = true, length =255)
	private String databaseName;
    
	@Basic
	@Column(name = "datasourceType", nullable = false, length =255)
	private String datasourceType;
	
	@Basic
	@Column(name = "serviceType", nullable = true, length =255)
	private String serviceType;
	
	@Basic
	@Column(name = "serviceValue", nullable = true, length =255)
	private String serviceValue;
	
	@Basic
	@Column(name = "scheduler", nullable = true)
	private Boolean scheduler = false;
	
	@Basic
	@Column(name = "reporting", nullable = true)
	private Boolean reporting = false;
	
	@Basic
	@Column(name = "encryption", nullable = true)
	private Boolean encryption = false;
	
	@Basic
	@Column(name = "registration", nullable = true)
	private Boolean registration = false;
	
	@Basic
	@Column(name = "name", nullable = false, length =255)
	private String name;
	
	@Basic
	@Column(name = "branchName", nullable = true, length =255)
	private String branchName;
	
	@Basic
	@Column(name = "isOnline", nullable = true)
	private Boolean isOnline= false;
	
	@Basic
	@Column(name = "repositoryName", nullable = true, length =255)
	private String repositoryName;
	
	@Basic
	@Column(name = "gitProvider", nullable = true, length =255)
	private String gitProvider;
	
	@Basic
	@Column(name = "gitCompany", nullable = true, length =255)
	private String gitCompany;
	
	@Basic
	@Column(name = "testCases", nullable = true)
	private Boolean testCases = false;
	
	@Basic
 	@Column(name = "processAdminApp", nullable = true)
	private Boolean processAdminApp;
	
	@Basic
 	@Column(name = "processManagement", nullable = true)
 	private Boolean processManagement;

	@Basic
 	@Column(name = "internationalization", nullable = true)
 	private Boolean internationalization;

	@Column(columnDefinition = "TEXT",name = "authenticationInfo", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject authenticationInfoObj;
	
	@Column(columnDefinition = "TEXT",name = "existingEntitiesList", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject existingEntitiesList;
	
	@Column(columnDefinition = "TEXT",name = "sortFieldMapping", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject sortFieldMappingObj;

	@Column(columnDefinition = "TEXT",name = "descriptiveFieldMapping", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject descriptiveFieldMappingObj;

	@Column(columnDefinition = "TEXT",name = "entitiesFieldsForFrontend", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject entitiesFieldsForFrontendObj;

	@Column(columnDefinition = "TEXT",name = "excludeEntities", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject excludeEntitiesObj;
	
	@Column(columnDefinition = "TEXT",name = "excludeEntitiesForBackend", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject excludeEntitiesForBackendObj;
	
	@Column(columnDefinition = "TEXT",name = "excludeEntitiesAppServiceForBackend", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject excludeEntitiesAppServiceForBackendObj;

	@Column(columnDefinition = "TEXT",name = "byteFieldsMapping", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject byteFieldsMappingObj;
	
	@Column(columnDefinition = "TEXT",name = "customPrimaryKeyMap", nullable = true)
	@Convert(converter= JSONObjectConverter.class)
	private JSONObject customPrimaryKeyMapObj;

	@ManyToOne
	@JoinColumn(name = "workspaceId")
	private WorkspaceEntity workspace;

	@ManyToOne
	@JoinColumn(name = "creatorId")
	private UserEntity user;
	
	@ManyToOne
	@JoinColumn(name = "tenantId")
	private OrganizationEntity organization;

	@OneToMany(mappedBy = "apps", cascade = CascadeType.ALL)
	private Set<TaskEntity> taskSet = new HashSet<TaskEntity>(); 

	@OneToMany(mappedBy = "application", cascade = CascadeType.ALL) 
	private Set<ApplicationuserEntity> applicationuserSet = new HashSet<ApplicationuserEntity>(); 
	
	public void addApplicationuser(ApplicationuserEntity applicationuser) {
		applicationuserSet.add(applicationuser);
		applicationuser.setApplication(this);
	}

	public void removeApplicationuser(ApplicationuserEntity applicationuser) {
		applicationuserSet.remove(applicationuser);
		applicationuser.setApplication(null);
	}
	
	public void addtask(TaskEntity task) {
		taskSet.add(task);
		task.setApps(this);
	}

	public void removeTask(TaskEntity task) {
		taskSet.remove(task);
		task.setApps(null);
	}
}





