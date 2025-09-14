package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.domain.irepository.IAppsRepository;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.entitycodegen.*;

import java.io.File;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Collections;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import org.apache.commons.lang3.StringUtils;

@SuppressWarnings("unchecked")
@Component
public class CodeGenerator {

	private static String TEMPLATE_FOLDER = "/templates";
	private static String FRONTEND_TEMPLATE_FOLDER = "/templates/frontendComponent";
	private static String FRONTEND_EXTENDED_TEMPLATE_FOLDER = "/templates/frontendComponentExtended";
	private static String SAMPLE_SCHEMA = "timesheet";

	@Autowired
	private LiquibaseChangeLogModifier liquibaseChangeLogModifier;

	@Autowired
	private CommandUtils commandUtils;

	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;

	@Autowired
	private EntityGeneratorUtils entityGeneratorUtils;

	@Autowired
	private UniqueIndexes uniqueIndexes;

	@Autowired
	private Environment env;

	@Autowired
	private FolderContentReader contentReader;

	@Autowired 
	private AuthenticationClassesTemplateGenerator authGenerator;

	@Autowired 
	private IAppsRepository _appsRepository;

	//Build root map with all information required for templates
	public Map<String, Object> buildEntityInfo(String className,String packageName,
			EntityDetails details, GenerationInfo info, Map<String, String> authPrimaryKeys) {

		AuthenticationType authType = info.getAuthenticationInfo().getAuthenticationType();
		String customAuthTable = info.getAuthenticationInfo().getAuthenticationTable();
		Boolean userOnly = info.getAuthenticationInfo().getUserOnly();
		Boolean includeSharing = Boolean.parseBoolean(env.getProperty("fastCode.reporting.includeSharing").toString());

		Map<String, Object> root = new HashMap<>();
		//String className = entityName.substring(entityName.lastIndexOf(".") + 1);
		String entityClassName = className;
		String instanceName = className.substring(0, 1).toLowerCase() + className.substring(1);
		String moduleName = codeGeneratorUtils.camelCaseToKebabCase(className);

		root.put(INCLUDE_SHARING, includeSharing);
		root.put(CONNECTION_STRING_INFO, entityGeneratorUtils.parseConnectionString(info));

		if(info.getDatasourceType().equalsIgnoreCase("mysql")) {
			root.put(SCHEMA, info.getDatabaseName());
		}
		else if(info.getDatasourceType().equalsIgnoreCase("h2")) {
			root.put(SCHEMA, SAMPLE_SCHEMA);
		}
		else {
			root.put(SCHEMA, info.getSchema());
		}

		root.put(ENUM_DETAILS, details.getEnumDetailsMap());
		//		Map<String,String> tempValues = new HashedMap();
		//		for(EnumDetails ed : details.getEnumDetailsMap().values()) {
		//			root.put(ENUM_NAME, ed.getEnumName());
		////			root.put(ENUM_VALUES, ed.getEnumValues());
		//			tempValues=
		//		}

		root.put(MODULE_NAME, moduleName);
		root.put(ENTITY_CLASS_NAME, entityClassName);
		root.put(CLASS_NAME, className);
		root.put(PACKAGE_NAME, packageName);
		root.put(TABLE_NAME, details.getEntityTableName());
		root.put(EXTENDED_PACKAGE_NAME, packageName.concat(".extended"));
		root.put(INSTANCE_NAME, instanceName);
		root.put(REPORTING_MODULE, info.getReporting());
		root.put(EMAIL_MODULE, info.getEmailTemplateBuilder());
		root.put(PROCESS_MANAGEMENT, info.getProcessManagement());
		root.put(HISTORY, info.getEntityHistory());
		root.put(COMPOSITE_KEY_CLASSES,details.getCompositeKeyClasses());
		root.put(ID_CLASS, details.getIdClass());
		if(details.getIdClass() !=null) {
			root.put(ID_CLASS_NAME, details.getIdClass().substring(0, details.getIdClass().length()-2));
		}
		root.put(DESCRIPTIVE_FIELD,details.getEntitiesDescriptiveFieldMap());
		root.put(SORT_FIELDS,details.getSortFieldsMap());
		root.put(AUTHENTICATION_FIELDS,details.getAuthenticationFieldsMap());
		root.put(REGISTRATION_MODULE, info.getRegistration());
		root.put("AllFields", details.getAllFieldsMap());
		root.put("AllRelationship", details.getAllRelationsMap());
		List<String> authFieldsList = new ArrayList<String>();
		if(details.getAuthenticationFieldsMap() !=null) {
			for(Map.Entry<String,FieldDetails> entry : details.getAuthenticationFieldsMap().entrySet())
			{
				authFieldsList.add(entry.getValue().getFieldName());
			}
		}
		root.put(AUTHENTICATION_FIELDS_NAMES,authFieldsList);

		root.put(I_ENTITY, "I" + className);
		root.put(I_ENTITY_FILE, "i" + moduleName);
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(USER_ONLY, userOnly);
		root.put("IsUsers", info.getAuthenticationInfo().getIsUsers());
		root.put(AUTHENTICATION_TYPE, authType.getName());
		root.put(API_PATH, className.substring(0, 1).toLowerCase() + className.substring(1));
		root.put(FRONTEND_URL_PATH, className.toLowerCase());
		root.put(EXCLUDE_ENTITIES, info.getExcludeEntitiesForFrontendComponent());
		root.put(EXCLUDE_ENTITIES_AUDIT, info.getExcludeEntitiesAudit());

		List<String> displayFields;
		List<String> createUpdateFields;
		if(info.getEntitiesFieldsForFrontend() != null && info.getEntitiesFieldsForFrontend().containsKey(className)) {
			displayFields = info.getEntitiesFieldsForFrontend().get(className)
					.entrySet()
					.stream()
					.filter(e -> (Boolean)e.getValue().get("display"))
					.sorted((p1, p2) -> {
						int n1 = p1.getValue().get("listOrder") != null ? (int)(p1.getValue().get("listOrder")) : -1;
						int n2 = p2.getValue().get("listOrder") != null ? (int)(p2.getValue().get("listOrder")) : -1;
						return n1 > n2 ? 1 : -1;
					})
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
			createUpdateFields = info.getEntitiesFieldsForFrontend().get(className)
					.entrySet()
					.stream()
					.filter(e -> (Boolean)e.getValue().get("create_update"))
					.sorted((p1, p2) -> {
						int n1 = p1.getValue().get("createOrder") != null ? (int)(p1.getValue().get("createOrder")) : -1;
						int n2 = p2.getValue().get("createOrder") != null ? (int)(p2.getValue().get("createOrder")) : -1;
						return n1 > n2 ? 1 : -1;
					})
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
		}
		else {
			displayFields = details.getFieldsMap()
					.entrySet()
					.stream()
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
			createUpdateFields = details.getFieldsMap()
					.entrySet()
					.stream()
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
		}
		root.put(DISPLAY_FIELDS, displayFields);
		root.put(CREATE_UPDATE_FIELDS, createUpdateFields);

		if(customAuthTable != null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, customAuthTable);
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);	
		}	

		if((customAuthTable != null && customAuthTable.equals(className)) && (authType.equals(AuthenticationType.OIDC) || authType.equals(AuthenticationType.LDAP))) {
			root.put(EXCLUDE_USER_NEW, true);
		}
		else {
			root.put(EXCLUDE_USER_NEW, false);
		}

		root.put("AuthPrimaryKeys", authPrimaryKeys);
		root.put(PRIMARY_KEYS, details.getPrimaryKeys());

		for(Map.Entry<String,FieldDetails> d : details.getFieldsMap().entrySet()) {
			d.getValue().setFieldLabel(
					StringUtils.join(StringUtils.splitByCharacterTypeCamelCase(d.getValue().getFieldName()), ' ')
					);
		}

		Map<String, FieldDetails> sortedMap = new TreeMap<String, FieldDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedMap.putAll(details.getFieldsMap());

		Map<String, RelationDetails> sortedRelationsMap = new TreeMap<String, RelationDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedRelationsMap.putAll(details.getRelationsMap());

		root.put(FIELDS, sortedMap);
		root.put(RELATIONSHIP, sortedRelationsMap);
		root.put(EXCLUDE_APPSERVICE_CODE, checkIfExcludedEntityIsOneSide(sortedRelationsMap, info.getExcludeEntitiesForBackend()));
		root.put(EXCLUDE_CONTROLLER_CODE, checkIfExcludedEntityIsManySide(sortedRelationsMap, info.getExcludeEntitiesForBackend()));
		root.put(BACKEND_EXCLUDED_ENTITY_LIST, info.getExcludeEntitiesForBackend());

		Map<String, FieldDetails> fileFieldsMap = sortedMap.entrySet()
				.stream()
				.filter(e -> e.getValue().getFieldType().equalsIgnoreCase("byte[]"))
				.collect(Collectors.toMap(e -> e.getKey(), e -> e.getValue()));
		root.put("FileFieldsMap", fileFieldsMap);

		if(customAuthTable == null) {
			customAuthTable = USER;	
		}
		root.put("IncludeNewComponent", !((className.equals(customAuthTable) || ((className.equals("Role") || className.equalsIgnoreCase(customAuthTable+"role")) && !info.getAuthenticationInfo().getIsUsers())) && (authType.equals(AuthenticationType.OIDC) || authType.equals(AuthenticationType.LDAP))));

		List<String> authEntities = codeGeneratorUtils.getAuthEntitiesList(customAuthTable, info.getAuthenticationInfo().getAuthenticationType(), info.getAuthenticationInfo().getUserOnly());		
		root.put(AUTH_ENTITY_LIST, authEntities);

		List<String> authHelperEntities = codeGeneratorUtils.getAuthHelperEntitiesList(customAuthTable);		
		root.put(AUTH_HELPER_ENTITY_LIST, authHelperEntities);

		//		root.put(SUPPORTED_TYPES, codeGeneratorUtils.getSupportedTypesList());
		root.put(NUMERIC_TYPES, codeGeneratorUtils.getNumericTypesList());
		root.put(DATE_TYPES, codeGeneratorUtils.getDateTypesList());
		root.put(ENUM_TYPES, codeGeneratorUtils.getEnumTypes(details.getEnumDetailsMap()));


		List<String> reportingEntities = new ArrayList<String>();
		reportingEntities.add("dashboard");
		reportingEntities.add("dashboardversion");
		reportingEntities.add("report");
		reportingEntities.add("reportversion");

		root.put(REPORTING_ENTITIES, reportingEntities);

		return root;
	}

	//Method to generate all required modules for list of entities
	public void generateAllModulesForEntities(GenerationInfo info,Map<String,EntityDetails> details,String packageName, String clientRootFolder)
	{
		// generate all modules for each entity
		String authTable = info.getAuthenticationInfo().getAuthenticationTable();
		if(authTable ==null) {
			authTable = "User";
		}
		List<String> authHelperEntities = codeGeneratorUtils.getAuthHelperEntitiesList(authTable);
		EntityDetails authDetails = details.get(authTable);
		Map<String, String> authFieldMap = new TreeMap<String, String>(String.CASE_INSENSITIVE_ORDER);
		if(authDetails != null) {
			authFieldMap.putAll(entityGeneratorUtils.getPrimaryKeysFromMap(authDetails.getFieldsMap()));
		}
		for(Map.Entry<String,EntityDetails> entry : details.entrySet()) {
			//		entityNames.add(entry.getKey());
			if(!(authHelperEntities.contains(entry.getKey().toLowerCase()))) {
				generate(entry.getKey(), info, entry.getValue(), packageName, clientRootFolder, authFieldMap, details);
				if(!info.getUpgrade()) {
					generateExtended(entry.getKey(), info, entry.getValue(), packageName, clientRootFolder, authFieldMap, details);
				}
			}

			if(info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.DATABASE)) {
				if (entry.getKey().equalsIgnoreCase("Tokenverification")) {
					generateTokenVerificationCode(entry.getKey(), info, details.get(authTable), packageName,authFieldMap);
				}
			}

			if (entry.getKey().equalsIgnoreCase(authTable + "preference")) {
				generateUserpreferenceCode(entry.getKey(), info, entry.getValue(), packageName);
			}

			if(entry.getKey().equalsIgnoreCase("JwtEntity")) {
				generateJwtEntityCode(entry.getKey(), info, entry.getValue(), packageName);			
			}
		}

		String backendAppFolder = info.getArtifactId() + MAIN_JAVA_PATH;
		String destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/");

		if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
			Map<String, Object> root = authGenerator.buildBackendRootMap(packageName, info.getSchema(), info.getAuthenticationInfo(), details, info.getEntityHistory(), info.getProcessManagement(), info.getReporting(), info.getRegistration(), info);
			generatePasswordControllerFiles(root, destFolder,info.getAuthenticationInfo().getAuthenticationType());

			generateSecurityFiles(root, destFolder, info.getAuthenticationInfo().getAuthenticationType());
		}

		generateCors(destFolder, packageName);

		//		if(info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.LDAP)) {
		//			try {
		//				FileUtils.copyFile(new File("src/main/resources/templates/backendTemplates/ldapJar/ldapimport-0.0.1-SNAPSHOT.jar"), new File(info.getDestinationPath() +"/"+ info.getName() + "/ldapimport-0.0.1-SNAPSHOT.jar"));
		//			} catch (IOException e) {
		//				e.printStackTrace();
		//			}
		//		}
		String backendTestFolder = info.getArtifactId() + "/src/test/java";
		destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendTestFolder + "/" + packageName.replace(".", "/") + "/security";
		generateCorsTest(destFolder, packageName);
	}

	//Method to generate all required modules for list of entities
	public void generateExtendedModulesForEntities(GenerationInfo info, Map<String,EntityDetails> details,String packageName, String clientRootFolder)
	{
		// generate all modules for each entity
		String authTable = info.getAuthenticationInfo().getAuthenticationTable();
		if(authTable ==null) {
			authTable = "User";
		}
		List<String> authHelperEntities = codeGeneratorUtils.getAuthHelperEntitiesList(authTable);
		List<String> authEntities = codeGeneratorUtils.getAuthEntitiesList(authTable, info.getAuthenticationInfo().getAuthenticationType(), info.getAuthenticationInfo().getUserOnly());
		EntityDetails authDetails = details.get(authTable);
		Map<String, String> authFieldMap = new TreeMap<String, String>(String.CASE_INSENSITIVE_ORDER);
		if(authDetails != null) {
			authFieldMap.putAll(entityGeneratorUtils.getPrimaryKeysFromMap(authDetails.getFieldsMap()));
		}

		for(Map.Entry<String,EntityDetails> entry : details.entrySet()) {
			//		entityNames.add(entry.getKey());
			if(!(authHelperEntities.contains(entry.getKey().toLowerCase())) && !(authEntities.contains(entry.getKey().toLowerCase()))) {
				if(!info.getExistingEntities().keySet().contains(entry.getKey())) {
					generateExtended(entry.getKey(), info, entry.getValue(), packageName, clientRootFolder, authFieldMap, details);
				}
			}
		}
	}

	public void generateCors(String destFolder, String packageName) {
		String destFolderBackend = destFolder.concat("/security");

		new File(destFolderBackend).mkdirs();

		Map<String, Object> root = new HashMap<String, Object>();
		root.put(PACKAGE_NAME, packageName);

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/authenticationTemplates/security/CorsConfig.java.ftl", "CorsConfig.java");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);
	}

	public void generateCorsTest(String destFolder, String packageName) {
		new File(destFolder).mkdirs();

		Map<String, Object> root = new HashMap<String, Object>();
		root.put(PACKAGE_NAME, packageName);

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/corsTest/CorsConfigTest.java.ftl", "CorsConfigTest.java");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolder,TEMPLATE_FOLDER);
	}

	public void generateSecurityFiles(Map<String, Object> root,String destPath, AuthenticationType authType) {
		String destFolderBackend = destPath.concat("/security");

		new File(destFolderBackend).mkdirs();
		Map<String, Object> backEndTemplate = new HashMap<>();

		backEndTemplate.put("backendTemplates/authenticationTemplates/security/JWTAppService.java.ftl", "JWTAppService.java");
		if(!authType.equals(AuthenticationType.OIDC)) {
			backEndTemplate.put("backendTemplates/authenticationTemplates/security/JWTAuthenticationFilter.java.ftl", "JWTAuthenticationFilter.java");
		}

		backEndTemplate.put("backendTemplates/authenticationTemplates/security/JWTAuthorizationFilter.java.ftl", "JWTAuthorizationFilter.java");
		backEndTemplate.put("backendTemplates/authenticationTemplates/security/LoginUserInput.java.ftl", "LoginUserInput.java");
		backEndTemplate.put("backendTemplates/authenticationTemplates/security/SecurityConfig.java.ftl", "SecurityConfig.java");
		backEndTemplate.put("backendTemplates/authenticationTemplates/security/SecurityConstants.java.ftl", "SecurityConstants.java");
		backEndTemplate.put("backendTemplates/authenticationTemplates/security/SecurityUtils.java.ftl", "SecurityUtils.java");

		if(authType.equals(AuthenticationType.DATABASE)) {
			backEndTemplate.put("backendTemplates/authenticationTemplates/security/UserDetailsServiceImpl.java.ftl", "UserDetailsServiceImpl.java");
		}

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);
	}

	// Generate all components of the desired application
	public void generateAll(GenerationInfo info, Map<String,EntityDetails> details, String basePackage, String packageName, String clientRootFolder, AppsEntity appEntity) {

		//to generate all modules for list of entities
		generateAllModulesForEntities(info, details, packageName, clientRootFolder);
		//		String mainExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/extended";
		//		new File(mainExtendedFolder).mkdirs();
		//		contentReader.copyFileFromJar(".gitkeep", mainExtendedFolder + "/.gitkeep");
		contentReader.copyFileFromJar("keystore.p12", info.getDestinationPath() + "/" + info.getName() + "/" + info.getArtifactId() + RESOURCES_PATH +"/keystore.p12");

		if(info.getDatasourceType().equalsIgnoreCase("h2")) {
			copySampleSchemaFiles(info.getDestinationPath() + "/" + info.getName());
		}
		else {
			copyCustomerSchemaFiles(info.getDestinationPath() + "/" + info.getName());
		}
		Map<String,Object> propertyInfo = getInfoForApplicationPropertiesFile(info, packageName);
		//generate configuration files for backend
		generateApplicationProperties(propertyInfo, basePackage + RESOURCES_PATH);
		generateLiquibaseFolder(basePackage, info, details);
		if(info.getDocumentApi() || info.getEmailApi()) {
			generateMainClass(packageName, basePackage, propertyInfo, info.getArtifactId());
		}

		if(info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.DATABASE)) {
			generateBeanConfig(packageName, info.getArtifactId(), info.getDestinationPath()+"/"+ info.getName(), info.getAuthenticationInfo(), details, info.getExcludeEntitiesAudit());
		}

		//		if(info.getEmailApi())
		//		{
		//			String backendAppFolder = info.getArtifactId() + MAIN_JAVA_PATH;
		//			String destFolder = info.getDestinationPath() +"/"+ info.getName()+"/"+ backendAppFolder + "/" + packageName.replace(".", "/");
		//
		//			Map<String,Object> root = new HashMap<>();
		//			destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/")+ "/addons/emailapi";	
		//			root.put(EMAIL, false);
		//			root.put(REGISTRATION_MODULE, info.getRegistration());
		//			root.put(PACKAGE_NAME, packageName.concat(".addons.emailapi"));
		//			root.put(ENTITY_PACKAGE, packageName);
		//			root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		//			root.put(DOCMGMT_PACKAGE_NAME, packageName.concat(".addons.docmgmt"));
		//			root.put(EMAIL_API, info.getEmailApi());
		//			root.put(DB_NAME, info.getDatasourceType());
		//			root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType());
		//
		//			generateEmailFile(destFolder, root, info.getAuthenticationInfo().getAuthenticationType());
		//		}

		if(info.getEntityHistory()) {
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getEntityHistory() && appEntity.getEntityHistory()))) {
				if(info.getGenerationType().equalsIgnoreCase("all"))
				{
					String appFolderPath = basePackage + "Client/src/app/admin/";
					generateEntityHistoryComponent(info, appFolderPath, details); //to generate entity History Component
				}
			}

			//addhistoryComponentsToAppModule(appFolderPath); // edit app module to add history components
			//addhistoryComponentsToAppRoutingModule(appFolderPath, authenticationInfo.getAuthenticationType(), processManagement); // edit routing module to add history components
		}
		if(info.getEntityHistory() || (info.getAuditTrail() && !info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)))
		{
			if(!info.getUpgrade() || (info.getUpgrade() && !((info.getEntityHistory() && appEntity.getEntityHistory()) || (info.getAuditTrail() && appEntity.getAuditTrail())))) {
				generateAuditorController(details, packageName, info.getArtifactId(), info.getDestinationPath() +"/"+ info.getName(), info.getAuthenticationInfo(), info.getEmailTemplateBuilder(), info.getScheduler(),info.getAuditTrail(), info.getEntityHistory(), info.getExcludeEntitiesAudit()); // generate audit controller to maintain history of entities
			}
			else if(!info.getUpgrade()) {
				generateAuditorController(details, packageName, info.getArtifactId(), info.getDestinationPath() +"/"+ info.getName(), info.getAuthenticationInfo(), info.getEmailTemplateBuilder(), info.getScheduler(),info.getAuditTrail(), info.getEntityHistory(), info.getExcludeEntitiesAudit()); // generate audit controller to maintain history of entities

			}

		}

		//		if(info.getTestCases()) {
		//			modifyMainTestClass(basePackage + "/src/test/java", packageName);
		//		}
		//		modifyMainClass(basePackage + "/src/main/java",packageName);
		//String path = info.getDestinationPath()+"/"+ info.getName() +"/"+ info.getArtifactId() + MAIN_JAVA_PATH + "/" + packageName.replace(".", "/");
		//	generateSanatizerCode(path + "/security/sanitization", packageName);
		//		generateEncryptionCode(path + "/security/encryption", packageName);
	}

	public void copyCustomerSchemaFiles(String destPath) {
		contentReader.copyFileFromJar("templates/customerSchemaFiles/AppDockerfile", destPath + "/AppDockerfile");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/docker-compose.yml", destPath + "/docker-compose.yml");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/install.ps1", destPath + "/install.ps1");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/install.sh", destPath + "/install.sh");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/README.txt", destPath + "/README.txt");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/UIDockerfile", destPath + "/UIDockerfile");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/ReportsDockerfile", destPath + "/ReportsDockerfile");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/server.crt", destPath + "/server.crt");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/server.key", destPath + "/server.key");
		contentReader.copyFileFromJar("templates/customerSchemaFiles/docker-compose-reports.yml", destPath + "/docker-compose-reports.yml");
	}

	public void copySampleSchemaFiles(String destPath) {
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/AppDockerfile", destPath + "/AppDockerfile");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/docker-compose.yml", destPath + "/docker-compose.yml");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/DBDockerfile", destPath + "/DBDockerfile");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/create_db.sh", destPath + "/create_db.sh");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/UIDockerfile", destPath + "/UIDockerfile");
		//contentReader.copyFileFromJar("templates/sampleSchemaFiles/dvdrental.sql", destPath + "/dvdrental.sql");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/timesheet.sql", destPath + "/timesheet.sql");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/README.txt", destPath + "/README.txt");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/ReportsDockerfile", destPath + "/ReportsDockerfile");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/server.crt", destPath + "/server.crt");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/server.key", destPath + "/server.key");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/docker-compose-reports.yml", destPath + "/docker-compose-reports.yml");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/install.ps1", destPath + "/install.ps1");
		contentReader.copyFileFromJar("templates/sampleSchemaFiles/install.sh", destPath + "/install.sh");
	}

	//generate bean configuration file
	public void generateBeanConfig(String packageName,String backEndRootFolder, String destPath, AuthenticationInfo authenticationInfo, Map<String,EntityDetails> details, List<String> excludeEntitiesAudit){

		String backendAppFolder = backEndRootFolder + MAIN_JAVA_PATH;

		Map<String, Object> root = getInfoForAuditControllerAndBeanConfig(details, packageName, authenticationInfo,false,false,false,false,excludeEntitiesAudit);
		Map<String, Object> template = new HashMap<>();
		template.put("backendTemplates/BeanConfig.java.ftl", "BeanConfig.java");
		String destFolder = destPath + "/" + backendAppFolder + "/" + packageName.replace(".", "/") + "/security";
		new File(destFolder).mkdirs();
		codeGeneratorUtils.generateFiles(template, root, destFolder,TEMPLATE_FOLDER);

	}

	//generate main class
	public void generateMainClass(String packageName, String backEndRootFolder,Map<String, Object> root, String appName){

		String backendAppFolder = backEndRootFolder + MAIN_JAVA_PATH + "/" + packageName.replace(".", "/");

		Map<String, Object> template = new HashMap<>();
		template.put("backendTemplates/backendBaseProject/src/main/java/MainApplication.java.ftl", StringUtils.capitalize(appName.toLowerCase())+"Application.java");

		codeGeneratorUtils.generateFiles(template, root, backendAppFolder,TEMPLATE_FOLDER);

	}

	// build root map for application properties
	public Map<String,Object> getInfoForApplicationPropertiesFile(GenerationInfo info, String packageName){

		Map<String,Object> propertyInfo = new HashMap<String,Object>();

		propertyInfo.put(CONNECTION_STRING_INFO, entityGeneratorUtils.parseConnectionString(info));
		propertyInfo.put(APP_NAME, StringUtils.capitalize(info.getArtifactId().toLowerCase()));
		if(info.getDatasourceType().equalsIgnoreCase("mysql")) {
			propertyInfo.put(SCHEMA, info.getDatabaseName());
		}
		else {
			propertyInfo.put(SCHEMA, info.getSchema());
		}
		propertyInfo.put(PROCESS_MANAGEMENT, info.getProcessManagement());
		propertyInfo.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType().getName());
		propertyInfo.put(AUTHENTICATION_TABLE, info.getAuthenticationInfo().getAuthenticationTable());
		propertyInfo.put(USER_ONLY, info.getAuthenticationInfo().getIsUsers());
		propertyInfo.put(PROPERTIES, info.getAuthenticationInfo().getProperties());
		propertyInfo.put(PACKAGE_PATH, packageName.replace(".", "/"));
		propertyInfo.put(PACKAGE_NAME, packageName);
		propertyInfo.put(HISTORY, info.getEntityHistory());
		propertyInfo.put(EMAIL, info.getEmailTemplateBuilder());
		propertyInfo.put(EMAIL_API, info.getEmailApi());
		propertyInfo.put(DOCUMENT_API, info.getDocumentApi());
		propertyInfo.put(SCHEDULER, info.getScheduler());
		propertyInfo.put(REGISTRATION_MODULE, info.getRegistration());
		propertyInfo.put(DATASOURCE_TYPE,info.getDatasourceType());
		if(info.getEmailTemplateBuilder()) {
			propertyInfo.put(MJML_TEMP_PATH, "emailBuilderFiles");
		}
		return propertyInfo;
	}

	// generate audit controller required to maintain history 
	public void generateAuditorController(Map<String, EntityDetails> details,String packageName,String backEndRootFolder, String destPath,AuthenticationInfo authenticationInfo,
			Boolean email, Boolean scheduler, Boolean auditTrail, Boolean history, List<String> excludeEntitiesAudit) {

		String backendAppFolder = backEndRootFolder + MAIN_JAVA_PATH;

		Map<String, Object> root = getInfoForAuditControllerAndBeanConfig(details, packageName, authenticationInfo, email, scheduler, auditTrail, history, excludeEntitiesAudit);
		Map<String, Object> template = new HashMap<>();
		template.put("backendTemplates/AuditController.java.ftl", "AuditController.java");

		String destFolder = destPath + "/" + backendAppFolder + "/" + packageName.replace(".", "/") + "/addons/entityaudit/restcontrollers";
		new File(destFolder).mkdirs();
		new CodeGeneratorUtils().generateFiles(template, root, destFolder,TEMPLATE_FOLDER);
	}

	// build root map for bean configuration and audit controller
	public Map<String,Object> getInfoForAuditControllerAndBeanConfig(Map<String, EntityDetails> details,String packageName, AuthenticationInfo authenticationInfo, Boolean email,
			Boolean scheduler, Boolean auditTrail,Boolean history, List<String> excludeEntitiesAudit) {

		AuthenticationType authenticationType = authenticationInfo.getAuthenticationType();
		String customAuthTable = authenticationInfo.getAuthenticationTable();
		Boolean userOnly = authenticationInfo.getUserOnly();

		Map<String, Object> entitiesMap = new HashMap<String,Object>();

		//set details for each entity in root map
		for(Map.Entry<String,EntityDetails> entry : details.entrySet())
		{

			if(!excludeEntitiesAudit.stream().anyMatch(entry.getKey()::equalsIgnoreCase)) {
				Map<String, String> entityMap = new HashMap<String,String>();

				String key = entry.getKey();
				String name = key.substring(key.lastIndexOf('.') + 1);
				entityMap.put(ENTITY, name);
				//	entityMap.put(ENTITY, name + "Entity");
				entityMap.put(IMPORT_PACKAGE, packageName + ".domain.core." +name.toLowerCase() +"."+ name);
				entityMap.put(REQUEST_MAPPING , "/" + name.toLowerCase());
				entityMap.put(METHOD , "get" + name + "Changes");

				entitiesMap.put(name, entityMap);
			}
		}

		Map<String, Object> root = new HashMap<>();
		root.put(ENTITIES_MAP, entitiesMap);
		root.put(AUDIT_TRAIL, auditTrail);
		root.put(HISTORY, history);
		root.put(PACKAGE_NAME, packageName);
		root.put(AUTHENTICATION_TYPE, authenticationType.getName());
		root.put(USER_ONLY, userOnly); 
		root.put(EMAIL, email);
		root.put(SCHEDULER, scheduler);
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));

		if(customAuthTable!=null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, customAuthTable);
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			customAuthTable = USER;
		}

		List<String> authEntities = codeGeneratorUtils.getAuthEntitiesList(customAuthTable, authenticationInfo.getAuthenticationType(), authenticationInfo.getUserOnly());		
		List<String> authHelperEntities = codeGeneratorUtils.getAuthHelperEntitiesList(customAuthTable);

		root.put(AUTH_ENTITY_LIST, authEntities);
		root.put(AUTH_HELPER_ENTITY_LIST, authHelperEntities);

		return root;
	}

	public void generateTokenVerificationCode(String entityName, GenerationInfo info, EntityDetails details, String packageName, Map<String,String> authPrimaryKeys) {
		Map<String, Object> root = buildEntityInfo(entityName,packageName,details,info, authPrimaryKeys);

		String backendAppFolder = info.getArtifactId() + MAIN_JAVA_PATH;
		String destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/");

		generateTokenVerificationApplicationFiles(root, destFolder);
		generateTokenVerificationDomainFiles(root, destFolder);
	}

	public void generateJwtEntityCode(String entityName, GenerationInfo info, EntityDetails details, String packageName) {
		Map<String, Object> root = buildEntityInfo(entityName,packageName,details,info, null);

		String backendAppFolder = info.getArtifactId() + MAIN_JAVA_PATH;
		String destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/");

		generateJwtDomainFiles(root, destFolder);
	}

	public void generateJwtDomainFiles(Map<String, Object> root, String destPath) {
		//String className = root.get(CLASS_NAME).toString();
		String destFolderBackend = destPath.concat("/domain/core/authorization/jwtentity/");

		new File(destFolderBackend).mkdirs();
		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/authenticationTemplates/domain/irepository/IJwtRepository.java.ftl", "IJwtRepository.java");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);

	}

	public void generateUserpreferenceCode(String entityName, GenerationInfo info, EntityDetails details, String packageName) {
		Map<String, Object> root = buildEntityInfo(entityName,packageName,details,info,null);

		String backendAppFolder = info.getArtifactId() + MAIN_JAVA_PATH;
		String destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/");

		generateUserpreferenceDomainFiles(root, destFolder);
	}

	public void generateTokenVerificationApplicationFiles(Map<String, Object> root, String destPath) {
		String className = root.get(CLASS_NAME).toString();
		String destFolderBackend = destPath.concat("/application/core/authorization/").concat(className.toLowerCase());

		new File(destFolderBackend).mkdirs();
		Map<String, Object> backEndTemplate = new HashMap<>();

		backEndTemplate.put("backendTemplates/authenticationTemplates/application/authorization/tokenverification/ITokenVerificationAppService.java.ftl", "ITokenVerificationAppService.java");
		backEndTemplate.put("backendTemplates/authenticationTemplates/application/authorization/tokenverification/TokenVerificationAppService.java.ftl", "TokenVerificationAppService.java");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);
	}

	public void generatePasswordControllerFiles(Map<String, Object> root, String destPath, AuthenticationType authType) {
		String destFolderBackend = destPath.concat("/restcontrollers/core");

		new File(destFolderBackend).mkdirs();
		Map<String, Object> backEndTemplate = new HashMap<>();
		if(authType.equals(AuthenticationType.DATABASE)) {
			backEndTemplate.put("backendTemplates/authenticationTemplates/restcontrollers/PasswordController.java.ftl","PasswordController.java");
		}

		if(!authType.equals(AuthenticationType.NONE)) {
			backEndTemplate.put("backendTemplates/authenticationTemplates/restcontrollers/AuthenticationController.java.ftl","AuthenticationController.java");
		}

		if(!backEndTemplate.isEmpty()) {
			codeGeneratorUtils.generateFiles(backEndTemplate, root,destFolderBackend,TEMPLATE_FOLDER);
		}

		//	backEndTemplate.put("backendTemplates/authenticationTemplates/restcontrollers/PasswordController.java.ftl", "PasswordController.java");
		//	codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);
	}

	public void generateUserpreferenceDomainFiles(Map<String, Object> root, String destPath) {
		String className = root.get(CLASS_NAME).toString();
		String destFolderBackend = destPath.concat("/domain/core/authorization/").concat(className.toLowerCase());

		new File(destFolderBackend).mkdirs();
		Map<String, Object> backEndTemplate = new HashMap<>();

		backEndTemplate.put("backendTemplates/authenticationTemplates/domain/authorization/userpreference/IUserpreferenceManager.java.ftl", "I" + className + "Manager.java");
		backEndTemplate.put("backendTemplates/authenticationTemplates/domain/authorization/userpreference/UserpreferenceManager.java.ftl", className + "Manager.java");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);
		backEndTemplate = new HashMap<>();

		//	destFolderBackend = destPath.concat("/domain/irepository/");
		backEndTemplate.put("backendTemplates/authenticationTemplates/domain/irepository/IUserpreferenceRepository.java.ftl", "I" + className + "Repository.java");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);

	}

	public void generateTokenVerificationDomainFiles(Map<String, Object> root, String destPath) {
		String className = root.get(CLASS_NAME).toString();
		String destFolderBackend = destPath.concat("/domain/core/authorization/").concat(className.toLowerCase());

		new File(destFolderBackend).mkdirs();
		Map<String, Object> backEndTemplate = new HashMap<>();

		backEndTemplate.put("backendTemplates/authenticationTemplates/domain/authorization/tokenverification/ITokenVerificationManager.java.ftl", "ITokenVerificationManager.java");
		backEndTemplate.put("backendTemplates/authenticationTemplates/domain/authorization/tokenverification/TokenVerificationManager.java.ftl", "TokenVerificationManager.java");


		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);
		backEndTemplate = new HashMap<>();
		//	destFolderBackend = destPath.concat("/domain/irepository/");

		backEndTemplate.put("backendTemplates/authenticationTemplates/domain/irepository/ITokenverificationRepository.java.ftl", "ITokenverificationRepository.java");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolderBackend,TEMPLATE_FOLDER);

	}

	// generate all required code and layers against single entity
	public void generate(String entityName, GenerationInfo info, EntityDetails details, String packageName, String clientRootFolder, 
			Map<String,String> authPrimaryKeys,Map<String,EntityDetails> detailsMap)
	{
		String backendAppFolder = info.getArtifactId() + MAIN_JAVA_PATH;
		String destFolder="";

		Map<String, Object> root = buildEntityInfo(entityName, packageName, details, info, authPrimaryKeys);
		if(info.getGenerationType().equalsIgnoreCase("all"))
		{
			//if (info.getExcludeEntitiesForBackend() == null || !info.getExcludeEntitiesForBackend().contains(root.get(CLASS_NAME).toString())) {
			Map<String, Object> uiTemplate2DestMapping = getUITemplates(info, root.get(MODULE_NAME).toString(), root.get(CLASS_NAME).toString(), false, (boolean)root.get(EXCLUDE_APPSERVICE_CODE));
			String clientAppFolder = clientRootFolder + "/src/app/entities";
			if(((List<String>) root.get(AUTH_ENTITY_LIST) ).contains(entityName.toLowerCase())){
				clientAppFolder = clientRootFolder + "/src/app/admin/user-management";
			}

			if(uiTemplate2DestMapping.size() > 0) {
				destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ clientAppFolder + "/" + root.get(MODULE_NAME).toString();
				new File(destFolder).mkdirs();
				codeGeneratorUtils.generateFiles(uiTemplate2DestMapping, root, destFolder, FRONTEND_TEMPLATE_FOLDER);
			}
			if(!info.getUpgrade()) {
				uiTemplate2DestMapping = getUITemplates(info, root.get(MODULE_NAME).toString(), root.get(CLASS_NAME).toString(), true, (boolean) root.get(EXCLUDE_APPSERVICE_CODE));
				if(uiTemplate2DestMapping.size() > 0) {
					clientAppFolder = clientRootFolder + "/src/app/extended/entities";
					if(((List<String>) root.get(AUTH_ENTITY_LIST) ).contains(entityName.toLowerCase())){
						clientAppFolder = clientRootFolder + "/src/app/extended/admin/user-management";
					}
					destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ clientAppFolder + "/" + root.get(MODULE_NAME).toString();
					new File(destFolder).mkdirs();
					codeGeneratorUtils.generateFiles(uiTemplate2DestMapping, root, destFolder, FRONTEND_EXTENDED_TEMPLATE_FOLDER);
				}
			}
			//	}
		}

		destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/");
		generateBackendFiles(root, destFolder, info.getAuthenticationInfo(), info.getExcludeEntitiesForBackend(), info.getExcludeEntitiesAppServiceForBackend());
		//	generateAuthenticationAndPasswordController(root, destFolder, info.getAuthenticationInfo().getAuthenticationType());


		if(!info.getUpgrade()) {
			generateExtendedBackendFiles(root, destFolder, info.getAuthenticationInfo(), info.getExcludeEntitiesForBackend(), info.getExcludeEntitiesAppServiceForBackend());
		}
		if(info.getTestCases()) {
			String testDest = info.getDestinationPath() +"/"+ info.getName() + "/" + info.getArtifactId() + "/src/test/java" + "/" + packageName.replace(".", "/");

			Map<String, EntityDetails> map = new HashMap<String, EntityDetails>();
			String authTable = info.getAuthenticationInfo().getAuthenticationTable();
			if(authTable == null)
			{
				authTable = "User";
			}

			root.put("DetailsMap", getRelationsHierarchy(detailsMap, entityName, details,map,authTable ));
			//	if(info.getExcludeEntitiesForBackend() == null || !info.getExcludeEntitiesForBackend().contains(root.get(CLASS_NAME).toString())) {
			generateBackendUnitAndIntegrationTestFiles(root, testDest, info.getAuthenticationInfo(),info.getExcludeEntitiesForBackend(), info.getExcludeEntitiesAppServiceForBackend());
			if(!info.getUpgrade()) {
				generateBackendUnitAndIntegrationExtendedTestFiles(root, testDest, info.getAuthenticationInfo(), info.getExcludeEntitiesForBackend(), info.getExcludeEntitiesAppServiceForBackend());
			}
			//	}
		}
		if (info.getExcludeEntitiesForBackend() == null || !info.getExcludeEntitiesForBackend().contains(entityName)) {
			generateRelationDto(details, root, destFolder,root.get(CLASS_NAME).toString(),info.getAuthenticationInfo());
		} else if(info.getExcludeEntitiesForBackend().contains(root.get(CLASS_NAME).toString()) && !info.getExcludeEntitiesAppServiceForBackend().contains(root.get(CLASS_NAME).toString())) {	
			generateRelationDto(details, root, destFolder,root.get(CLASS_NAME).toString(),info.getAuthenticationInfo());
		}
		//		if(!info.getEmailTemplateBuilder() && info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.DATABASE))
		//		{
		//			destFolder = info.getDestinationPath() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/")+ "/emailbuilder";	
		//			root.put(EMAIL, false);
		//			root.put(REGISTRATION_MODULE, info.getRegistration());
		//			root.put(PACKAGE_NAME, packageName.concat(".emailbuilder"));
		//			generateEmailFile(destFolder, root);
		//		}
	}

	// generate extended code and layers against single entity
	public void generateExtended(String entityName, GenerationInfo info, EntityDetails details, String packageName, String clientRootFolder, 
			Map<String,String> authPrimaryKeys,Map<String,EntityDetails> detailsMap)
	{
		String backendAppFolder = info.getArtifactId() + MAIN_JAVA_PATH;
		String destFolder="";

		Map<String, Object> root = buildEntityInfo(entityName, packageName, details, info, authPrimaryKeys);
		if(info.getGenerationType().equalsIgnoreCase("all"))
		{
			Map<String, Object> uiTemplate2DestMapping = getUITemplates(info, root.get(MODULE_NAME).toString(), root.get(CLASS_NAME).toString(), true, (boolean) root.get(EXCLUDE_APPSERVICE_CODE));
			String clientAppFolder = clientRootFolder + "/src/app/extended/entities";
			if(((List<String>) root.get(AUTH_ENTITY_LIST) ).contains(entityName.toLowerCase())){
				clientAppFolder = clientRootFolder + "/src/app/extended/admin/user-management";
			}
			destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ clientAppFolder + "/" + root.get(MODULE_NAME).toString();
			new File(destFolder).mkdirs();

			codeGeneratorUtils.generateFiles(uiTemplate2DestMapping, root, destFolder, FRONTEND_EXTENDED_TEMPLATE_FOLDER);

		}

		destFolder = info.getDestinationPath() +"/"+ info.getName() +"/"+ backendAppFolder + "/" + packageName.replace(".", "/");
		generateExtendedBackendFiles(root, destFolder, info.getAuthenticationInfo(), info.getExcludeEntitiesForBackend(), info.getExcludeEntitiesAppServiceForBackend());

		if(info.getTestCases()) {
			String testDest = info.getDestinationPath() +"/"+ info.getName() + "/" + info.getArtifactId() + "/src/test/java" + "/" + packageName.replace(".", "/");

			Map<String, EntityDetails> map = new HashMap<String, EntityDetails>();
			String authTable = info.getAuthenticationInfo().getAuthenticationTable();
			if(authTable == null)
			{
				authTable = "User";
			}

			root.put("DetailsMap", getRelationsHierarchy(detailsMap, entityName, details,map,authTable ));
			//	if (info.getExcludeEntitiesForBackend() == null || !info.getExcludeEntitiesForBackend().contains(root.get(CLASS_NAME).toString())) {
			generateBackendUnitAndIntegrationExtendedTestFiles(root, testDest, info.getAuthenticationInfo(), info.getExcludeEntitiesForBackend(), info.getExcludeEntitiesAppServiceForBackend());
			//	}
		}

	}

	public Map<String, EntityDetails> getRelationsHierarchy(Map<String, EntityDetails> detailsMap, String className, EntityDetails details,Map<String, EntityDetails> map, String authTable) {

		for(Map.Entry<String, RelationDetails> re : details.getRelationsMap().entrySet()) {

			for(Map.Entry<String, EntityDetails>  entry : detailsMap.entrySet()) {
				if(re.getValue().geteName().equals(entry.getKey()) ) {
					for (Map.Entry<String,RelationDetails> dd : entry.getValue().getRelationsMap().entrySet()) {
						if((dd.getValue().getRelation().equals("OneToOne") && dd.getValue().getIsParent())  || dd.getValue().getRelation().equals("OneToMany") ) {
							if(!map.containsKey(entry.getKey())) {
								map.put(entry.getKey(), entry.getValue());
								getRelationsHierarchy(detailsMap, entry.getKey(), entry.getValue(), map, authTable);
							}

						}

					}

				}
			}
		}

		if(className.equals(authTable+ "role") || className.equals(authTable+ "permission") )
		{
			if(!map.containsKey(authTable)) {
				map.put(authTable, detailsMap.get(authTable));
			}
		}

		return map;

	}

	//	public void generateAuthenticationAndPasswordController(Map<String,Object> root,  String destPath, AuthenticationType authType) {
	//		Map<String, Object> backEndTemplate = new HashMap<>();
	//
	//		if(authType.equals(AuthenticationType.DATABASE)) {
	//			backEndTemplate.put("backendTemplates/authenticationTemplates/restcontrollers/PasswordController.java.ftl","PasswordController.java");
	//		}
	//
	//		if(!authType.equals(AuthenticationType.NONE)) {
	//			backEndTemplate.put("backendTemplates/authenticationTemplates/restcontrollers/AuthenticationController.java.ftl","AuthenticationController.java");
	//		}
	//		
	//		if(!backEndTemplate.isEmpty()) {
	//			codeGeneratorUtils.generateFiles(backEndTemplate, root,destPath + "/restcontrollers/core",TEMPLATE_FOLDER);
	//		}
	//	}
	public void generateEmailFile(String destFolder, Map<String,Object> root, AuthenticationType authType)
	{
		Map<String, Object> backEndTemplate = new HashMap<>();
		if(root.get(EMAIL_API).toString().equals("true") || authType.equals(AuthenticationType.DATABASE)) {

			//	backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/MailConfiguration.java.ftl", "MailConfiguration.java");
			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/application/mail/IEmailService.java.ftl", "/application/mail/IEmailService.java");
			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/application/mail/EmailService.java.ftl", "/application/mail/EmailService.java");

		}

		if(root.get(EMAIL_API).toString().equals("true"))
		{
			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/restcontrollers/MailController.java.ftl", "/restcontrollers/MailController.java");
			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/application/email/dto/CreateEmailInput.java.ftl", "/application/mail/dto/CreateEmailInput.java");

			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/domain/emailattachments/EmailAttachments.java.ftl", "/domain/emailattachments/EmailAttachments.java");
			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/domain/emailattachments/EmailAttachmentsRepository.java.ftl", "/domain/emailattachments/EmailAttachmentsRepository.java");
			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/domain/emailhistory/EmailHistory.java.ftl", "/domain/emailhistory/EmailHistory.java");
			backEndTemplate.put("backendTemplates/emailTemplates/emailbuilder/domain/emailhistory/EmailHistoryRepository.java.ftl", "/domain/emailhistory/EmailHistoryRepository.java");
		}

		if(!backEndTemplate.isEmpty()) {
			codeGeneratorUtils.generateFiles(backEndTemplate, root, destFolder,TEMPLATE_FOLDER);
		}
	}

	// generate frontend entity history component 
	public void generateEntityHistoryComponent(GenerationInfo info, String destFolder, Map<String,EntityDetails> details){
		String authenticationTable = info.getAuthenticationInfo().getAuthenticationTable();
		Map<String, Object> root = new HashMap<>();

		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType());
		if(authenticationTable != null) {
			root.put(AUTHENTICATION_TABLE, authenticationTable);
			EntityDetails authTableDetails = details.get(authenticationTable);
			Map<String, FieldDetails> descFieldMap = authTableDetails.getEntitiesDescriptiveFieldMap();
			FieldDetails authTableDescField = descFieldMap.get(authenticationTable);
			Map<String, FieldDetails> authFieldMap = authTableDetails.getAuthenticationFieldsMap();

			if(authTableDescField !=null)
				root.put(DESCRIPTIVE_FIELD_NAME, authTableDescField.getFieldName());
			else
				root.put(DESCRIPTIVE_FIELD_NAME, authFieldMap.get("UserName").getFieldName());

			root.put(USER_NAME_FIELD,authFieldMap.get("UserName").getFieldName());

			String moduleName = codeGeneratorUtils.camelCaseToKebabCase(authenticationTable);

			root.put(MODULE_NAME, moduleName);
			root.put(FIELDS, authTableDetails.getFieldsMap());
			root.put(IS_CUSTOM_USER, true);

			root.put(FIELDS, authTableDetails.getFieldsMap());
			root.put(AUTHENTICATION_FIELDS, authTableDetails.getAuthenticationFieldsMap());
			root.put(DESCRIPTIVE_FIELD, authTableDetails.getEntitiesDescriptiveFieldMap());
			root.put(PRIMARY_KEYS, authTableDetails.getPrimaryKeys());
			root.put(RELATIONSHIP, authTableDetails.getRelationsMap());
			root.put(DESCRIPTIVE_FIELD, authTableDetails.getEntitiesDescriptiveFieldMap());

		}
		else {
			root.put(USER_NAME_FIELD,"userName");
			root.put(DESCRIPTIVE_FIELD_NAME,"userName");
			root.put(AUTHENTICATION_TABLE, USER);
			root.put(MODULE_NAME, USER.toLowerCase());
			root.put(IS_CUSTOM_USER, false);
		}	

		root.put(NUMERIC_TYPES, codeGeneratorUtils.getNumericTypesList());
		root.put(DATE_TYPES, codeGeneratorUtils.getDateTypesList());

		new File(destFolder + "/entity-history").mkdirs();
		new CodeGeneratorUtils().generateFiles(getEntityHistoryTemplates(info), root, destFolder + "/entity-history",TEMPLATE_FOLDER);

		//	new File(destFolder + "/manage-entity-history").mkdirs();
		//	new CodeGeneratorUtils().generateFiles(getManageEntityHistoryTemplates(), root, destFolder + "/manage-entity-history",TEMPLATE_FOLDER);

	}

	// templates for front-end entity history component
	public Map<String, Object> getEntityHistoryTemplates(GenerationInfo info) {

		Map<String, Object> template = new HashMap<>();
		template.put("entityHistory/entity-history/entity-history.component.html.ftl", "entity-history.component.html");
		template.put("entityHistory/entity-history/entity-history.component.scss.ftl", "entity-history.component.scss");
		template.put("entityHistory/entity-history/entity-history.component.ts.ftl", "entity-history.component.ts");
		template.put("entityHistory/entity-history/entity-history.service.ts.ftl", "entity-history.service.ts");
		template.put("entityHistory/entity-history/entityHistory.ts.ftl", "entityHistory.ts");
		if(info.getTestCases()) {
			template.put("entityHistory/entity-history/entity-history.component.spec.ts.ftl", "entity-history.component.spec.ts");	
		}

		return template;
	}

	public void generateExtendedBackendFiles(Map<String, Object> root, String destPath, AuthenticationInfo authenticationInfo, List<String> excludeEntitiesForBackend, List<String> excludeEntitiesAppServiceForBackend) {

		//	root.put(EXTENDED_PACKAGE_NAME, root.get(PACKAGE_NAME).toString().concat(".extended"));

		String className = root.get(CLASS_NAME).toString();
		String authSchema = authenticationInfo.getAuthenticationTable();

		if(!className.equalsIgnoreCase("File")) {

			if(authSchema == null) {
				authSchema = "User";
			}
			AuthenticationType authType = authenticationInfo.getAuthenticationType();
			Boolean isAuthorizationSchema = className.equalsIgnoreCase(authSchema) || className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission") || className.equalsIgnoreCase("Rolepermission") || className.equalsIgnoreCase(authSchema + "permission") || className.equalsIgnoreCase(authSchema + "role");

			String destFolderBackend = destPath + "/domain/extended/" + className.toLowerCase();
			if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
			{
				destFolderBackend = destPath + "/domain/extended/authorization/" + className.toLowerCase();
			}
			new File(destFolderBackend).mkdirs();
			if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
				codeGeneratorUtils.generateFiles(getRepositoryExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
			}
			if (excludeEntitiesForBackend == null || !excludeEntitiesForBackend.contains(className)) {

				destFolderBackend = destPath.concat("/application/extended/").concat(className.toLowerCase());

				if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
				{
					destFolderBackend = destPath.concat("/application/extended/authorization/").concat(className.toLowerCase());
				}
				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {

					codeGeneratorUtils.generateFiles(getApplicationExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
				}
				destFolderBackend = destPath + "/restcontrollers/extended";
				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {

					codeGeneratorUtils.generateFiles(getControllerExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
				}
			}
			else if(excludeEntitiesForBackend.contains(className) && !excludeEntitiesAppServiceForBackend.contains(className)) {	
				destFolderBackend = destPath.concat("/application/extended/").concat(className.toLowerCase());

				if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
				{
					destFolderBackend = destPath.concat("/application/extended/authorization/").concat(className.toLowerCase());
				}
				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {

					codeGeneratorUtils.generateFiles(getApplicationExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
				}

			}
		}

	}

	public void generateBackendFiles(Map<String, Object> root, String destPath, AuthenticationInfo authenticationInfo, List<String> excludeEntitiesForBackend, List<String> excludeEntitiesAppServiceForBackend) {
		String className = root.get(CLASS_NAME).toString();
		String authSchema = authenticationInfo.getAuthenticationTable();
		if(authSchema == null) {
			authSchema = "User";
		}

		AuthenticationType authType = authenticationInfo.getAuthenticationType();

		Boolean isAuthorizationSchema = className.equalsIgnoreCase(authSchema) || className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission") || className.equalsIgnoreCase("Rolepermission") || className.equalsIgnoreCase(authSchema + "permission") || className.equalsIgnoreCase(authSchema + "role");
		String destFolderBackend = destPath + "/domain/core/" + className.toLowerCase();

		if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
		{
			destFolderBackend = destPath + "/domain/core/authorization/" + className.toLowerCase();
		}
		
		if(className.equalsIgnoreCase("File")) {
			destFolderBackend = destPath.concat("/addons/docmgmt/domain/").concat(className.toLowerCase());
		}

		new File(destFolderBackend).mkdirs();
		if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
			codeGeneratorUtils.generateFiles(getRepositoryTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
		}

		if (excludeEntitiesForBackend == null || !excludeEntitiesForBackend.contains(className)) {
			destFolderBackend = destPath.concat("/application/core/").concat(className.toLowerCase());

			if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
			{
				destFolderBackend = destPath.concat("/application/core/authorization/").concat(className.toLowerCase());
			}
			if(className.equalsIgnoreCase("File")) {
				destFolderBackend = destPath.concat("/addons/docmgmt/application/").concat(className.toLowerCase());
			}
			new File(destFolderBackend).mkdirs();
			if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
				codeGeneratorUtils.generateFiles(getApplicationTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
			}

			destFolderBackend = destPath.concat("/application/core/").concat(className.toLowerCase()).concat("/dto");
			if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
			{
				destFolderBackend = destPath + "/application/core/authorization/" + className.toLowerCase() + "/dto";
			}
			if(className.equalsIgnoreCase("File")) {
				destFolderBackend = destPath.concat("/addons/docmgmt/application/").concat(className.toLowerCase()).concat("/dto");
			}

			new File(destFolderBackend).mkdirs();
			Map<String,FieldDetails> authFields = (Map<String,FieldDetails>) root.get("AuthenticationFields");
			if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
				codeGeneratorUtils.generateFiles(getDtos(className,authenticationInfo,authFields,(boolean)root.get(EXCLUDE_APPSERVICE_CODE) ), root, destFolderBackend,TEMPLATE_FOLDER);
			}

			destFolderBackend = destPath + "/restcontrollers/core";
			if(className.equalsIgnoreCase("File")) {
				destFolderBackend = destPath.concat("/addons/docmgmt/restcontrollers");
			}

			new File(destFolderBackend).mkdirs();
			if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
				codeGeneratorUtils.generateFiles(getControllerTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
			}
		}
		else if(excludeEntitiesForBackend.contains(className) && !excludeEntitiesAppServiceForBackend.contains(className)) {	
			destFolderBackend = destPath.concat("/application/core/").concat(className.toLowerCase());

			if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
			{
				destFolderBackend = destPath.concat("/application/core/authorization/").concat(className.toLowerCase());
			}
			if(className.equalsIgnoreCase("File")) {
				destFolderBackend = destPath.concat("/addons/docmgmt/application/").concat(className.toLowerCase());
			}
			new File(destFolderBackend).mkdirs();
			if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
				codeGeneratorUtils.generateFiles(getApplicationTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
			}

			destFolderBackend = destPath.concat("/application/core/").concat(className.toLowerCase()).concat("/dto");
			if(!authType.equals(AuthenticationType.NONE) && isAuthorizationSchema)
			{
				destFolderBackend = destPath + "/application/core/authorization/" + className.toLowerCase() + "/dto";
			}
			if(className.equalsIgnoreCase("File")) {
				destFolderBackend = destPath.concat("/addons/docmgmt/application/").concat(className.toLowerCase()).concat("/dto");
			}
			new File(destFolderBackend).mkdirs();
			Map<String,FieldDetails> authFields = (Map<String,FieldDetails>) root.get("AuthenticationFields");
			if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
				codeGeneratorUtils.generateFiles(getDtos(className,authenticationInfo,authFields,false), root, destFolderBackend,TEMPLATE_FOLDER);
			}

		}

	}

	public boolean checkIfExcludedEntityIsOneSide (Map<String, RelationDetails> relationsMap, List<String> excludedEntityList) {
		for(Map.Entry<String, RelationDetails> re : relationsMap.entrySet()) {

			if(re.getValue().getRelation().equals(MANY_TO_ONE) && excludedEntityList.contains(re.getValue().getcName())) { 
				return true;
			}
		}

		return false;
	}

	public boolean checkIfExcludedEntityIsManySide(Map<String, RelationDetails> relationsMap, List<String> excludedEntityList) {
		for(Map.Entry<String, RelationDetails> re : relationsMap.entrySet()) {

			if(re.getValue().getRelation().equals(ONE_TO_MANY) && excludedEntityList.contains(re.getValue().geteName())) { 
				return true;
			}
		}

		return false;
	}

	public void generateBackendUnitAndIntegrationTestFiles(Map<String, Object> root, String destPath, AuthenticationInfo authenticationInfo, List<String> excludeEntitiesForBackend, List<String> excludeEntitiesAppServiceForBackend) {
		String className = root.get(CLASS_NAME).toString();
		String authSchema = authenticationInfo.getAuthenticationTable();
		if(authSchema == null) {
			authSchema = "User";
		}
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		Boolean userOnly = authenticationInfo.getUserOnly();
		if(!className.equalsIgnoreCase("File")) {
			if (excludeEntitiesForBackend == null || !excludeEntitiesForBackend.contains(className)) {	

				String destFolderBackend = destPath + "/restcontrollers/core";

				codeGeneratorUtils.generateFiles(getConfigurationTemplates(), root, destPath,TEMPLATE_FOLDER);

				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
					codeGeneratorUtils.generateFiles(getControllerTestTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
				}

				destFolderBackend = destPath + "/application/core/" + className.toLowerCase();
				Boolean isAuthorizationSchema = className.equalsIgnoreCase(authSchema) || className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission") || className.equalsIgnoreCase("Rolepermission") || className.equalsIgnoreCase(authSchema + "permission") || className.equalsIgnoreCase(authSchema + "role");

				if((!authType.equals(AuthenticationType.NONE) && (authType.equals(AuthenticationType.DATABASE) || authType.equals(AuthenticationType.LDAP) )) && isAuthorizationSchema)
				{
					destFolderBackend = destPath + "/application/core/authorization/" + className.toLowerCase();
				}
				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
					codeGeneratorUtils.generateFiles(getApplicationTestTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);

				}
			}
			else if(excludeEntitiesForBackend.contains(className) && !excludeEntitiesAppServiceForBackend.contains(className)) {	
				String destFolderBackend = destPath + "/application/core/" + className.toLowerCase();
				Boolean isAuthorizationSchema = className.equalsIgnoreCase(authSchema) || className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission") || className.equalsIgnoreCase("Rolepermission") || className.equalsIgnoreCase(authSchema + "permission") || className.equalsIgnoreCase(authSchema + "role");

				if((!authType.equals(AuthenticationType.NONE) && (authType.equals(AuthenticationType.DATABASE) || authType.equals(AuthenticationType.LDAP) )) && isAuthorizationSchema)
				{
					destFolderBackend = destPath + "/application/core/authorization/" + className.toLowerCase();
				}
				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
					codeGeneratorUtils.generateFiles(getApplicationTestTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);

				}
			}
		}


	}

	public void generateBackendUnitAndIntegrationExtendedTestFiles(Map<String, Object> root, String destPath, AuthenticationInfo authenticationInfo, List<String> excludeEntitiesForBackend, List<String> excludeEntitiesAppServiceForBackend) {
		String className = root.get(CLASS_NAME).toString();
		String authSchema = authenticationInfo.getAuthenticationTable();
		if(authSchema == null) {
			authSchema = "User";
		}
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		Boolean userOnly = authenticationInfo.getUserOnly();

		if(!className.equalsIgnoreCase("File")) {

			if (excludeEntitiesForBackend == null || !excludeEntitiesForBackend.contains(className)) {	
				String destFolderBackend = destPath + "/restcontrollers/extended";
				Boolean isAuthorizationSchema = className.equalsIgnoreCase(authSchema) || className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission") || className.equalsIgnoreCase("Rolepermission") || className.equalsIgnoreCase(authSchema + "permission") || className.equalsIgnoreCase(authSchema + "role");

				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {

					codeGeneratorUtils.generateFiles(getControllerTestExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
				}
				destFolderBackend = destPath + "/application/extended/" + className.toLowerCase();

				if((!authType.equals(AuthenticationType.NONE) && (authType.equals(AuthenticationType.DATABASE) || authType.equals(AuthenticationType.LDAP) )) && isAuthorizationSchema)
				{
					destFolderBackend = destPath + "/application/extended/authorization/" + className.toLowerCase();
				}
				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
					codeGeneratorUtils.generateFiles(getApplicationTestExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
				}
			}
			else if(excludeEntitiesForBackend.contains(className) && !excludeEntitiesAppServiceForBackend.contains(className)) {	
				String destFolderBackend = destPath + "/application/extended/" + className.toLowerCase();
				Boolean isAuthorizationSchema = className.equalsIgnoreCase(authSchema) || className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission") || className.equalsIgnoreCase("Rolepermission") || className.equalsIgnoreCase(authSchema + "permission") || className.equalsIgnoreCase(authSchema + "role");

				if((!authType.equals(AuthenticationType.NONE) && (authType.equals(AuthenticationType.DATABASE) || authType.equals(AuthenticationType.LDAP) )) && isAuthorizationSchema)
				{
					destFolderBackend = destPath + "/application/extended/authorization/" + className.toLowerCase();
				}
				new File(destFolderBackend).mkdirs();
				if(!(authType == AuthenticationType.LDAP && !authenticationInfo.getUserOnly() && className.equalsIgnoreCase(authSchema + "role"))) {
					codeGeneratorUtils.generateFiles(getApplicationTestExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);
				}
			}
		}

		//		destFolderBackend = destPath + "/domain/extended/" + className.toLowerCase();
		//		if((authType.equals(AuthenticationType.DATABASE) || userOnly ) && isAuthorizationSchema)
		//		{
		//			destFolderBackend = destPath + "/domain/extended/authorization/" + className.toLowerCase();
		//		}
		//		new File(destFolderBackend).mkdirs();
		//		codeGeneratorUtils.generateFiles(getDomainTestExtendedTemplates(className), root, destFolderBackend,TEMPLATE_FOLDER);

	}

	//add checks for getUITemplate method call
	public Map<String, Object> getUITemplates(GenerationInfo info, String moduleName, String className, boolean isExtented, boolean includeAppServiceCode) {
		AuthenticationType authType = info.getAuthenticationInfo().getAuthenticationType();
		String customAuthTable = info.getAuthenticationInfo().getAuthenticationTable();
		if(customAuthTable == null) {
			customAuthTable = USER;
		}

		Map<String, Object> uiTemplate = new HashMap<>();

		String newCompName = "/" + NEW_COMPONENT_DIR + "/" + moduleName + "-new.component";
		String detailsCompName = "/" + DETAILS_COMPONENT_DIR + "/" + moduleName + "-details.component";
		String listCompName = "/" + LIST_COMPONENT_DIR + "/" + moduleName + "-list.component";

		if (info.getExcludeEntitiesForBackend() == null || !info.getExcludeEntitiesForBackend().contains(className)) {

			if(!isExtented) {
				uiTemplate.put("iitem.ts.ftl", "i" + moduleName + ".ts");
			}

			uiTemplate.put("index.ts.ftl", "index.ts");
			uiTemplate.put("item.service.ts.ftl", moduleName + ".service.ts");
			if(info.getExcludeEntitiesForFrontendComponent() == null || (info.getExcludeEntitiesForFrontendComponent() != null && !info.getExcludeEntitiesForFrontendComponent().contains(className))) {
				uiTemplate.put("item-list.component.ts.ftl", listCompName + ".ts");
				uiTemplate.put("item-list.component.html.ftl", listCompName + ".html");
				uiTemplate.put("item-list.component.scss.ftl", listCompName + ".scss");

				uiTemplate.put("item.module.ts.ftl", moduleName + ".module.ts");
				uiTemplate.put("item.route.ts.ftl", moduleName + ".route.ts");
				if(info.getTestCases()) {
					uiTemplate.put("item-list.component.spec.ts.ftl", listCompName + ".spec.ts");	
				}
				// should not create new component if entity is custom user and auth type is either ldap or oidc
				if(!((className.equals(customAuthTable) || ((className.equals("Role") || className.equalsIgnoreCase(customAuthTable+"role")) && !info.getAuthenticationInfo().getIsUsers())) && (authType.equals(AuthenticationType.OIDC) || authType.equals(AuthenticationType.LDAP)))) {
					uiTemplate.put("item-new.component.ts.ftl", newCompName + ".ts");
					uiTemplate.put("item-new.component.html.ftl", newCompName + ".html");
					uiTemplate.put("item-new.component.scss.ftl", newCompName + ".scss");
					if(info.getTestCases()) {
						uiTemplate.put("item-new.component.spec.ts.ftl", newCompName + ".spec.ts");			
					}
				}

				uiTemplate.put("item-details.component.ts.ftl", detailsCompName + ".ts");
				uiTemplate.put("item-details.component.html.ftl", detailsCompName + ".html");
				uiTemplate.put("item-details.component.scss.ftl", detailsCompName + ".scss");
				if(info.getTestCases()) {
					uiTemplate.put("item-details.component.spec.ts.ftl", detailsCompName + ".spec.ts");	
				}
			}
		}

		return uiTemplate;
	}

	public Map<String, Object> getApplicationTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();

		backEndTemplate.put("backendTemplates/iappService.java.ftl", "I" + className + "AppService.java");
		backEndTemplate.put("backendTemplates/appService.java.ftl", className + "AppService.java");
		backEndTemplate.put("backendTemplates/imapper.java.ftl", "I"+ className + "Mapper.java");

		return backEndTemplate;
	}

	public Map<String, Object> getApplicationExtendedTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();

		backEndTemplate.put("backendTemplates/extended/application/iappServiceExtended.java.ftl", "I" + className + "AppServiceExtended.java");
		backEndTemplate.put("backendTemplates/extended/application/appServiceExtended.java.ftl", className + "AppServiceExtended.java");
		backEndTemplate.put("backendTemplates/extended/application/imapperExtended.java.ftl", "I"+ className + "MapperExtended.java");

		return backEndTemplate;
	}

	public Map<String, Object> getApplicationTestTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/appServiceTest.java.ftl", className + "AppServiceTest.java");

		return backEndTemplate;
	}

	public Map<String, Object> getConfigurationTemplates() {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/testcase/DatabaseContainerConfig.java.ftl", "DatabaseContainerConfig.java");
		backEndTemplate.put("backendTemplates/testcase/DatasourceConfig.java.ftl", "DatasourceConfig.java");
		backEndTemplate.put("backendTemplates/testcase/TestConstants.java.ftl", "TestConstants.java");

		return backEndTemplate;
	}

	public Map<String, Object> getApplicationTestExtendedTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/extendedTestClasses/appServiceTestExtended.java.ftl", className + "AppServiceTestExtended.java");

		return backEndTemplate;
	}

	public Map<String, Object> getRepositoryTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/irepository.java.ftl", "I" + className + "Repository.java");

		return backEndTemplate;
	}

	public Map<String, Object> getControllerTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/controller.java.ftl", className + "Controller.java");

		return backEndTemplate;
	}

	public Map<String, Object> getRepositoryExtendedTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/extended/domain/irepositoryExtended.java.ftl", "I" + className + "RepositoryExtended.java");

		return backEndTemplate;
	}

	public Map<String, Object> getControllerExtendedTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/extended/restcontrollers/controllerExtended.java.ftl", className + "ControllerExtended.java");

		return backEndTemplate;
	}

	public Map<String, Object> getControllerTestTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/ControllerTest.java.ftl", className + "ControllerTest.java");
		return backEndTemplate;
	}

	public Map<String, Object> getControllerTestExtendedTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/extendedTestClasses/controllerTestExtended.java.ftl", className + "ControllerTestExtended.java");
		return backEndTemplate;
	}


	public Map<String, Object> getDomainTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/manager.java.ftl", className + "Manager.java");
		backEndTemplate.put("backendTemplates/imanager.java.ftl", "I" + className + "Manager.java");

		return backEndTemplate;
	}

	public Map<String, Object> getDomainExtendedTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/extended/domain/managerExtended.java.ftl", className + "ManagerExtended.java");
		backEndTemplate.put("backendTemplates/extended/domain/imanagerExtended.java.ftl", "I" + className + "ManagerExtended.java");

		return backEndTemplate;
	}

	public Map<String, Object> getDomainTestTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/managerTest.java.ftl", className + "ManagerTest.java");
		return backEndTemplate;
	}

	public Map<String, Object> getDomainTestExtendedTemplates(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/extendedTestClasses/managerTestExtended.java.ftl", className + "ManagerTestExtended.java");
		return backEndTemplate;
	}

	public Map<String, Object> getDtos(String className,AuthenticationInfo authenticationInfo,Map<String,FieldDetails> authFields, boolean includeOutputDtoOnly) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		if(includeOutputDtoOnly) {
			backEndTemplate.put("backendTemplates/Dto/findByIdOutput.java.ftl", "Find" + className + "ByIdOutput.java");

		} else {
			String authSchema = authenticationInfo.getAuthenticationTable();
			if(authSchema == null) {
				authSchema = "User";
			}
			AuthenticationType authType = authenticationInfo.getAuthenticationType();
			Boolean userOnly = authenticationInfo.getUserOnly();

			backEndTemplate.put("backendTemplates/Dto/createInput.java.ftl", "Create" + className + "Input.java");
			backEndTemplate.put("backendTemplates/Dto/createOutput.java.ftl", "Create" + className + "Output.java");
			backEndTemplate.put("backendTemplates/Dto/updateInput.java.ftl", "Update" + className + "Input.java");
			backEndTemplate.put("backendTemplates/Dto/updateOutput.java.ftl", "Update" + className + "Output.java");
			backEndTemplate.put("backendTemplates/Dto/findByIdOutput.java.ftl", "Find" + className + "ByIdOutput.java");
			if(className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission")) {
				backEndTemplate.put("backendTemplates/Dto/findByNameOutput.java.ftl", "Find" + className + "ByNameOutput.java");

			}

			if((authType.equals(AuthenticationType.DATABASE) || authType.equals(AuthenticationType.LDAP)) && 
					authSchema !=null && className.equalsIgnoreCase(authSchema))  
			{

				if(authFields !=null && authFields.containsKey("UserName")) {
					backEndTemplate.put("backendTemplates/Dto/customUserDto/userDto/FindCustomUserByNameOutput.java.ftl", "Find"+ authSchema +"By"+authFields.get("UserName").getFieldName().substring(0, 1).toUpperCase() + authFields.get("UserName").getFieldName().substring(1)+"Output.java");
				}
				else
					backEndTemplate.put("backendTemplates/authenticationTemplates/application/authorization/user/dto/FindUserByNameOutput.java.ftl", "Find"+ authSchema +"ByNameOutput.java");

				backEndTemplate.put("backendTemplates/authenticationTemplates/application/authorization/user/dto/GetRoleOutput.java.ftl", "GetRoleOutput.java");
				backEndTemplate.put("backendTemplates/Dto/customUserDto/userDto/CustomUserProfile.java.ftl", authSchema +"Profile.java");
				backEndTemplate.put("backendTemplates/Dto/customUserDto/userDto/ForgotPasswordInput.java.ftl", "ForgotPasswordInput.java");
				//	backEndTemplate.put("backendTemplates/authenticationTemplates/application/authorization/user/dto/LoginUserInput.java.ftl", "LoginUserInput.java");
				backEndTemplate.put("backendTemplates/Dto/customUserDto/userDto/FindCustomUserWithAllFieldsByIdOutput.java.ftl", "Find"+ authSchema +"WithAllFieldsByIdOutput.java");
			}
			if(authType.equals(AuthenticationType.DATABASE) && authSchema !=null && className.equalsIgnoreCase(authSchema))
			{
				backEndTemplate.put("backendTemplates/authenticationTemplates/application/authorization/user/dto/UpdatePasswordInput.java.ftl", "UpdatePasswordInput.java");
				backEndTemplate.put("backendTemplates/authenticationTemplates/application/authorization/user/dto/ResetPasswordInput.java.ftl", "ResetPasswordInput.java");
			}
		}
		return backEndTemplate;
	}

	public void generateRelationDto(EntityDetails details,Map<String,Object> root, String destPath,String entityName,AuthenticationInfo authenticationInfo)
	{
		String destFolder = destPath + "/application/core/" + root.get(CLASS_NAME).toString().toLowerCase() + "/dto";
		String authTable = authenticationInfo.getAuthenticationTable();
		if(authTable == null) {
			authTable = "User";
		}
		Boolean isAuthorization = root.get(CLASS_NAME).toString().equalsIgnoreCase(authTable) || root.get(CLASS_NAME).toString().equalsIgnoreCase("Role") || root.get(CLASS_NAME).toString().equalsIgnoreCase("Permission")
				|| root.get(CLASS_NAME).toString().equalsIgnoreCase("Rolepermission") || root.get(CLASS_NAME).toString().equalsIgnoreCase(authTable+"role") || root.get(CLASS_NAME).toString().equalsIgnoreCase(authTable+"permission"); 
		if((!authenticationInfo.getAuthenticationType().equals(AuthenticationType.NONE)) && isAuthorization )
		{
			destFolder = destPath + "/application/core/authorization/" + root.get(CLASS_NAME).toString().toLowerCase() + "/dto";
		}

		Map<String,RelationDetails> relationDetails = details.getRelationsMap();

		for (Map.Entry<String, RelationDetails> entry : relationDetails.entrySet()) {
			if(entry.getValue().getRelation().equals(MANY_TO_ONE) || (entry.getValue().getRelation().equals(ONE_TO_ONE) ))
			{

				root.put("RelationEntityFields", entry.getValue().getfDetails());
				root.put("RelationEntityName", entry.getValue().geteName());

				Map<String, Object> template = new HashMap<>();
				template.put("backendTemplates/Dto/getOutput.java.ftl", "Get"+ entry.getValue().geteName() + "Output.java");
				new File(destFolder).mkdirs();
				codeGeneratorUtils.generateFiles(template, root, destFolder,TEMPLATE_FOLDER);
			}
		}
	}

	public List<Integer> getFilesCountList(Collection<File> filesList, String fileName, String replaceTo) {
		List<Integer> filesCountList = new ArrayList<Integer>();
		for(File f : filesList) {
			String path = f.getPath();
			if(path.contains(fileName)) {
				String s = f.getName().replace(fileName, "");
				s=s.replace(replaceTo, "");
				filesCountList.add(Integer.parseInt(s));
			}
		}

		Collections.sort(filesCountList);

		return filesCountList;
	}

	public void generateUpdateExistingLiquibase(String destPath, GenerationInfo info, Map<String,EntityDetails> details)
	{
		String basePath = destPath;
		destPath = destPath + RESOURCES_PATH;
		AppsEntity app = _appsRepository.findById(info.getAppId()).get();
		String dataPath = destPath + "/db/data";
		destPath = destPath + "/db/changelog";

		Collection<File> existingFiles = contentReader.getFilesFromFileSystem(new File(destPath));
		List<Integer> filesCountList = getFilesCountList(existingFiles, "db.addVersionToExistingTables_", ".xml");

		Map<String, Object> root = new HashMap<>();
		Map<String, Object> backEndTemplate = new HashMap<>();

		AuthenticationType authType = info.getAuthenticationInfo().getAuthenticationType();

		root.put(SCHEDULER, info.getScheduler());
		root.put(REPORTING_MODULE, info.getReporting());
		root.put(DATASOURCE_TYPE, info.getDatasourceType());
		root.put(EMAIL_API, info.getEmailApi());
		root.put(EMAIL, info.getEmailTemplateBuilder());
		root.put(DOCUMENT_API, info.getDocumentApi());
		root.put(REGISTRATION_MODULE, info.getRegistration());
		root.put(AUTHENTICATION_TYPE, authType.getName());
		root.put(UPGRADE, info.getUpgrade());
		root.put("IsUsers", info.getAuthenticationInfo().getIsUsers());
		root.put(USER_ONLY,info.getAuthenticationInfo().getUserOnly());

		root.put("Prev"+SCHEDULER, app.getScheduler());
		root.put("Prev"+REPORTING_MODULE, app.getReporting());
		root.put("Prev"+EMAIL_API, app.getEmailApi());
		root.put("Prev"+DOCUMENT_API, app.getDocumentApi());
		root.put("Prev"+EMAIL, info.getEmailTemplateBuilder());

		if(info.getDatasourceType().equalsIgnoreCase("mysql")) {
			root.put(SCHEMA_NAME, info.getDatabaseName());
		}
		else if(info.getDatasourceType().equalsIgnoreCase("h2")) {
			root.put(SCHEMA_NAME, SAMPLE_SCHEMA);
		}
		else {
			root.put(SCHEMA_NAME, info.getSchema());
		}

		String authTable = info.getAuthenticationInfo().getAuthenticationTable();
		if(authTable ==null) {
			authTable = "User";
		}

		if(info.getAuthenticationInfo().getAuthenticationTable() != null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, authTable);
			root.put(AUTH_HELPER_ENTITY_LIST, codeGeneratorUtils.getAuthHelperEntitiesList(authTable));
			Map<String, FieldDetails> authFieldsMap = details.get(authTable).getAuthenticationFieldsMap();
			root.put(AUTHENTICATION_FIELDS,authFieldsMap);
			if(info.getDatasourceType().equalsIgnoreCase("mysql")) {
				Map<String, String> connectionProps = entityGeneratorUtils.parseConnectionString(info);
				List<String> primaryKeyColumns = uniqueIndexes.getPrimryIndexesWithColumns(connectionProps, details.get(authTable).getEntityTableName());
				if(primaryKeyColumns !=null) {
					root.put("PkColumn",primaryKeyColumns);
				}
			}
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			root.put(AUTH_HELPER_ENTITY_LIST, codeGeneratorUtils.getAuthHelperEntitiesList(USER));
		}

		if(!authType.equals(AuthenticationType.NONE)) {
			root.put(TABLE_NAME,details.get(authTable).getEntityTableName());
			root.put(FIELDS,details.get(authTable).getAllFieldsMap());
			root.put(PRIMARY_KEYS,details.get(authTable).getPrimaryKeys());
			if(authType.equals(AuthenticationType.LDAP) && info.getAuthenticationInfo().getFieldsInfo() != null) {

				for(Map.Entry<String, List<FieldInfo>> entry : info.getAuthenticationInfo().getFieldsInfo().entrySet())
				{
					if(entry.getKey().equalsIgnoreCase("User")) {
						root.put("UserFieldsInfo", entry.getValue());
					}
					if(entry.getKey().equalsIgnoreCase("Role")) {
						root.put("RoleFieldsInfo", entry.getValue());
					}
				}
			}
		}

		List<String> authHelperEntities = codeGeneratorUtils.getAuthHelperEntitiesList(authTable);
		List<String> authEntities = codeGeneratorUtils.getAuthEntitiesList(authTable, info.getAuthenticationInfo().getAuthenticationType(), info.getAuthenticationInfo().getUserOnly());

		List<String> entities = new ArrayList<String>();
		Map<String,String> newEntities = new HashMap<>();
		Map<String, EnumDetails> enumDetailsMap = new HashMap<>();

		for(Map.Entry<String,EntityDetails> entry : details.entrySet())
		{
			enumDetailsMap= entry.getValue().getEnumDetailsMap();
			if(!(authHelperEntities.contains(entry.getKey().toLowerCase())) && !(authEntities.contains(entry.getKey().toLowerCase()))) {

				if(!info.getExistingEntities().keySet().contains(entry.getKey())) {
					String tableName =entry.getValue().getEntityTableName();
					if(tableName !=null) {
						tableName = tableName.replace("\\\"", "");
						entities.add(tableName);
						newEntities.put(entry.getKey(),tableName);
					}
				}
			}
		}

		root.put(ENUM_DETAILS, enumDetailsMap);

		Map<String,String> entitiesList = new HashMap<>();
		for(Map.Entry<String,String> entry : newEntities.entrySet())
		{
			String key = entry.getKey();
			String name = key.substring(key.lastIndexOf('.') + 1);

			entitiesList.put("read " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_READ");
			entitiesList.put("create " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_CREATE");
			entitiesList.put("delete " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_DELETE");
			entitiesList.put("update " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_UPDATE");

		}

		if(app.getReporting() == false && info.getReporting() == true) {
			entitiesList.put("create reportdashboard","REPORTDASHBOARDENTITY_CREATE");
			entitiesList.put("read reportdashboard","REPORTDASHBOARDENTITY_READ");
			entitiesList.put("delete reportdashboard","REPORTDASHBOARDENTITY_DELETE");
			entitiesList.put("update reportdashboard","REPORTDASHBOARDENTITY_UPDATE");
			entitiesList.put("create report","REPORTENTITY_CREATE");
			entitiesList.put("read report","REPORTENTITY_READ");
			entitiesList.put("delete report","REPORTENTITY_DELETE");
			entitiesList.put("update report","REPORTENTITY_UPDATE");
			entitiesList.put("create dashboard","DASHBOARDENTITY_CREATE");
			entitiesList.put("read dashboard","DASHBOARDENTITY_READ");
			entitiesList.put("delete dashboard","DASHBOARDENTITY_DELETE");
			entitiesList.put("update dashboard","DASHBOARDENTITY_UPDATE");
		}

		if(app.getScheduler() == false && info.getScheduler() == true) {
			entitiesList.put("create jobDetails","JOBDETAILSENTITY_CREATE");
			entitiesList.put("read jobDetails","JOBDETAILSENTITY_READ");
			entitiesList.put("delete jobDetails","JOBDETAILSENTITY_DELETE");
			entitiesList.put("update jobDetails","JOBDETAILSENTITY_UPDATE");
			entitiesList.put("create triggerDetails","TRIGGERDETAILSENTITY_CREATE");
			entitiesList.put("read triggerDetails","TRIGGERDETAILSENTITY_READ");
			entitiesList.put("delete triggerDetails","TRIGGERDETAILSENTITY_DELETE");
			entitiesList.put("update triggerDetails","TRIGGERDETAILSENTITY_UPDATE");
		}

		if(app.getEntityHistory() == false && info.getEntityHistory() == true) {
			entitiesList.put("entity history","ENTITYHISTORY");
		}

		if(app.getAuditTrail() == false && info.getAuditTrail() == true) {
			entitiesList.put("audit trail","AUDITTRAIL");
		}

		if(app.getEmailApi() == false && info.getEmailApi() == true) {
			entitiesList.put("send email","SENDEMAIL");
		}

		if(app.getDocumentApi() == false && info.getDocumentApi() == true) {
			entitiesList.put("create file","FILEENTITY_CREATE");
			entitiesList.put("read file","FILEENTITY_READ");
			entitiesList.put("delete file","FILEENTITY_DELETE");
			entitiesList.put("update file","FILEENTITY_UPDATE");
			entitiesList.put("lock file","FILE_LOCK");
			entitiesList.put("unlock file","FILE_UNLOCK");
			entitiesList.put("create version","VERSION_CREATE");
			entitiesList.put("read version","VERSION_READ");
		}

		root.put(TABLE_NAME_LIST, entities);
		root.put(ENTITIES_LIST, entitiesList);
		List<String> deleteEntityList = new ArrayList<String>();
		if(info.getDeletedEntities() !=null) {
			for(String name : info.getDeletedEntities()) {
				deleteEntityList.add(StringUtils.capitalize(name) + "ENTITY_READ");
				deleteEntityList.add(StringUtils.capitalize(name) + "ENTITY_CREATE");
				deleteEntityList.add(StringUtils.capitalize(name) + "ENTITY_DELETE");
				deleteEntityList.add(StringUtils.capitalize(name) + "ENTITY_UPDATE");
			}
		}

		if(app.getReporting() == true && info.getReporting() == false) {
			deleteEntityList.add("REPORTDASHBOARDENTITY_CREATE");
			deleteEntityList.add("REPORTDASHBOARDENTITY_READ");
			deleteEntityList.add("REPORTDASHBOARDENTITY_DELETE");
			deleteEntityList.add("REPORTDASHBOARDENTITY_UPDATE");
			deleteEntityList.add("REPORTENTITY_CREATE");
			deleteEntityList.add("REPORTENTITY_READ");
			deleteEntityList.add("REPORTENTITY_DELETE");
			deleteEntityList.add("REPORTENTITY_UPDATE");
			deleteEntityList.add("DASHBOARDENTITY_CREATE");
			deleteEntityList.add("DASHBOARDENTITY_READ");
			deleteEntityList.add("DASHBOARDENTITY_DELETE");
			deleteEntityList.add("DASHBOARDENTITY_UPDATE");

			backEndTemplate.put("backendTemplates/liquibase/drop/db.dropReportingTables.xml.ftl", "db.dropReportingTables.xml");

		}

		if(app.getScheduler() == true && info.getScheduler() == false) {
			deleteEntityList.add("JOBDETAILSENTITY_CREATE");
			deleteEntityList.add("JOBDETAILSENTITY_READ");
			deleteEntityList.add("JOBDETAILSENTITY_DELETE");
			deleteEntityList.add("JOBDETAILSENTITY_UPDATE");
			deleteEntityList.add("TRIGGERDETAILSENTITY_CREATE");
			deleteEntityList.add("TRIGGERDETAILSENTITY_READ");
			deleteEntityList.add("TRIGGERDETAILSENTITY_DELETE");
			deleteEntityList.add("TRIGGERDETAILSENTITY_UPDATE");

			backEndTemplate.put("backendTemplates/liquibase/drop/db.dropQuartzTables.xml.ftl", "db.dropQuartzTables.xml");

		}

		if(app.getEntityHistory() == true && info.getEntityHistory() == false) {
			deleteEntityList.add("ENTITYHISTORY");
		}

		if(app.getAuditTrail() == true && info.getAuditTrail() == false) {
			deleteEntityList.add("AUDITTRAIL");
		}

		if(app.getEmailApi() == true && info.getEmailApi() == false) {
			deleteEntityList.add("SENDEMAIL");

			backEndTemplate.put("backendTemplates/liquibase/drop/db.dropEmailApi.xml.ftl", "db.dropEmailApi.xml");

		}

		if(app.getDocumentApi() == true && info.getDocumentApi() == false) {
			deleteEntityList.add("FILEENTITY_CREATE");
			deleteEntityList.add("FILEENTITY_READ");
			deleteEntityList.add("FILEENTITY_DELETE");
			deleteEntityList.add("FILEENTITY_UPDATE");
			deleteEntityList.add("FILE_LOCK");
			deleteEntityList.add("FILE_UNLOCK");
			deleteEntityList.add("VERSION_CREATE");
			deleteEntityList.add("VERSION_READ");

			backEndTemplate.put("backendTemplates/liquibase/drop/db.dropDocumentApi.xml.ftl", "db.dropDocumentApi.xml");
		}

		root.put("DeleteEntitiesList", deleteEntityList);
		List<Integer> testChangeLogVersionCountList = new ArrayList<>();
		int count = filesCountList.get(filesCountList.size()-1);
		if(!newEntities.isEmpty()) {
			count++;
			filesCountList.add(count);
			backEndTemplate.put("backendTemplates/liquibase/db.updateExistingTables.xml.ftl", "db.addVersionToExistingTables_"+count+".xml");
		}

		if(filesCountList.isEmpty()) {
			testChangeLogVersionCountList.add(1);
		}
		else {
			testChangeLogVersionCountList = filesCountList;
		}
		root.put("FileCount", count);
		root.put("FileCountList", filesCountList);
		root.put("TestChangelogVersionCountList", testChangeLogVersionCountList);

		if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
			Collection<File> existingPermissionFiles =	contentReader.getFilesFromFileSystem(new File(dataPath));
			List<Integer> permissionFilesCountList = getFilesCountList(existingPermissionFiles, "permission_", ".csv");
			Map<String, Object> permissionTemplate = new HashMap<String, Object>();

			if(!permissionFilesCountList.isEmpty()) {

				int permissionCount = permissionFilesCountList.get(permissionFilesCountList.size()-1);

				if(!entitiesList.isEmpty()) {
					permissionCount++;
					permissionFilesCountList.add(permissionCount);
					permissionTemplate.put("backendTemplates/liquibase/data/permission.csv.ftl", "permission_"+permissionCount+".csv");
				}
			}
			root.put("PermissionFilesCountList", permissionFilesCountList);
			codeGeneratorUtils.generateFiles(permissionTemplate, root, dataPath,TEMPLATE_FOLDER);
		}

		Map<String, String> newList = new HashMap<String,String>(info.getExistingEntities());
		newList.putAll(newEntities);
		info.setExistingEntities(newList);

		backEndTemplate.put("backendTemplates/liquibase/db.changelog-master.xml.ftl", "db.changelog-master.xml");
		backEndTemplate.put("backendTemplates/liquibase/db.data.xml.ftl", "db.data.xml");

		codeGeneratorUtils.generateFiles(backEndTemplate, root, destPath,TEMPLATE_FOLDER);
		codeGeneratorUtils.generateFiles(getLiquibaseTestFiles(info.getDatasourceType()), root, destPath+"/test",TEMPLATE_FOLDER);

		if(!info.getDatasourceType().equalsIgnoreCase("h2")) {
			generateDatabaseChangeLog(destPath, basePath);
		}

	}

	public Map<String, Object> getLiquibaseTestFiles(String database) {
		Map<String, Object> backEndTemplate = new HashMap<>();

		backEndTemplate.put("backendTemplates/liquibase/test/db.changelog-testmaster.xml.ftl", "db.changelog-testmaster.xml");
		if(database.equalsIgnoreCase("postgresql")) {
			backEndTemplate.put("backendTemplates/liquibase/test/db.enums.xml.ftl", "db.enums.xml");
		}
		return backEndTemplate;
	}

	public void generateLiquibaseFolder(String basePath, GenerationInfo info, Map<String,EntityDetails> details)
	{
		String dataDestPath = basePath  + RESOURCES_PATH +  "/db/data";

		String destPath = basePath + RESOURCES_PATH + "/db/changelog";
		new File(destPath).mkdirs();
		AuthenticationType authType = info.getAuthenticationInfo().getAuthenticationType();

		String customAuthTable = info.getAuthenticationInfo().getAuthenticationTable();
		if(customAuthTable == null) {
			customAuthTable = USER;
		}

		Map<String,String> entitiesList = new HashMap<>();
		Map<String,String> defaultRolePermissions = new HashMap<>();

		Map<String, EnumDetails> enumDetailsMap = new HashMap<>();
		for(Map.Entry<String,EntityDetails> entry : details.entrySet())
		{
			enumDetailsMap= entry.getValue().getEnumDetailsMap();
			String key = entry.getKey();
			String name = key.substring(key.lastIndexOf('.') + 1);
			if(authType.equals(AuthenticationType.LDAP) && info.getAuthenticationInfo().getUserOnly()) {
				defaultRolePermissions.put("read " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_READ");
			}
			if((name.equalsIgnoreCase(customAuthTable) || ((name.equalsIgnoreCase("Role") || name.equalsIgnoreCase(customAuthTable + "role")) && !info.getAuthenticationInfo().getIsUsers())) && (authType.equals(AuthenticationType.LDAP)) || authType.equals(AuthenticationType.OIDC)) {
				entitiesList.put("read " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_READ");
			}
			else {
				entitiesList.put("read " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_READ");
				entitiesList.put("create " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_CREATE");
				entitiesList.put("delete " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_DELETE");
				entitiesList.put("update " + name.toLowerCase(), StringUtils.capitalize(name) + "ENTITY_UPDATE");
			}
		}

		if(!authType.equals(AuthenticationType.NONE) && info.getReporting()) {
			entitiesList.put("create reportdashboard","REPORTDASHBOARDENTITY_CREATE");
			entitiesList.put("read reportdashboard","REPORTDASHBOARDENTITY_READ");
			entitiesList.put("delete reportdashboard","REPORTDASHBOARDENTITY_DELETE");
			entitiesList.put("update reportdashboard","REPORTDASHBOARDENTITY_UPDATE");
			entitiesList.put("create report","REPORTENTITY_CREATE");
			entitiesList.put("read report","REPORTENTITY_READ");
			entitiesList.put("delete report","REPORTENTITY_DELETE");
			entitiesList.put("update report","REPORTENTITY_UPDATE");
			entitiesList.put("create dashboard","DASHBOARDENTITY_CREATE");
			entitiesList.put("read dashboard","DASHBOARDENTITY_READ");
			entitiesList.put("delete dashboard","DASHBOARDENTITY_DELETE");
			entitiesList.put("update dashboard","DASHBOARDENTITY_UPDATE");
		}

		if(info.getScheduler()) {
			entitiesList.put("create jobDetails","JOBDETAILSENTITY_CREATE");
			entitiesList.put("read jobDetails","JOBDETAILSENTITY_READ");
			entitiesList.put("delete jobDetails","JOBDETAILSENTITY_DELETE");
			entitiesList.put("update jobDetails","JOBDETAILSENTITY_UPDATE");
			entitiesList.put("create triggerDetails","TRIGGERDETAILSENTITY_CREATE");
			entitiesList.put("read triggerDetails","TRIGGERDETAILSENTITY_READ");
			entitiesList.put("delete triggerDetails","TRIGGERDETAILSENTITY_DELETE");
			entitiesList.put("update triggerDetails","TRIGGERDETAILSENTITY_UPDATE");
		}

		if(info.getEntityHistory()) {
			entitiesList.put("entity history","ENTITYHISTORY");
		}

		if(info.getAuditTrail()) {
			entitiesList.put("audit trail","AUDITTRAIL");
		}

		if(info.getEmailApi()) {
			entitiesList.put("send email","SENDEMAIL");
		}

		if(info.getDocumentApi()) {
			entitiesList.put("create file","FILEENTITY_CREATE");
			entitiesList.put("read file","FILEENTITY_READ");
			entitiesList.put("delete file","FILEENTITY_DELETE");
			entitiesList.put("update file","FILEENTITY_UPDATE");
			entitiesList.put("lock file","FILE_LOCK");
			entitiesList.put("unlock file","FILE_UNLOCK");
			entitiesList.put("create version","VERSION_CREATE");
			entitiesList.put("read version","VERSION_READ");
		}

		if(info.getEmailTemplateBuilder()) {
			entitiesList.put("create email","EMAILENTITY_CREATE");
			entitiesList.put("read email","EMAILENTITY_READ");
			entitiesList.put("delete email","EMAILENTITY_DELETE");
			entitiesList.put("update email","EMAILENTITY_UPDATE");
			entitiesList.put("create emailVariable","EMAILVARIABLEENTITY_CREATE");
			entitiesList.put("read emailVariable","EMAILVARIABLEENTITY_READ");
			entitiesList.put("delete emailVariable","EMAILVARIABLEENTITY_DELETE");
			entitiesList.put("update emailVariable","EMAILVARIABLEENTITY_UPDATE");
			entitiesList.put("create dataSource","DATASOURCEENTITY_CREATE");
			entitiesList.put("read dataSource","DATASOURCEENTITY_READ");
			entitiesList.put("delete dataSource","DATASOURCEENTITY_DELETE");
			entitiesList.put("update dataSource","DATASOURCEENTITY_UPDATE");
			entitiesList.put("read emailCategories", "EMAILCATEGORIES_READ");
			entitiesList.put("read emailVariableTypes", "EMAILVARIABLETYPES_READ");
			entitiesList.put("read json to html", "JSON_TO_HTML");
			entitiesList.put("read master entity read", "MASTERENTITY_READ");
		}

		Map<String, Object> backEndTemplate = new HashMap<>();
		Map<String, Object> root = new HashMap<>();

		EntityDetails fileDetails = details.get("File");
		if(fileDetails != null) {
			root.put(GENERATE_FILE_ENTITY, false);
		}
		else {
			root.put(GENERATE_FILE_ENTITY, true);	
		}
		root.put(ENTITIES_LIST, entitiesList);
		root.put(ENUM_DETAILS, enumDetailsMap);
		//		for(EnumDetails ed : enumDetailsMap.values()) {
		//			root.put(ENUM_NAME, ed.getEnumName());
		//			root.put(ENUM_VALUES, ed.getEnumValues());
		//		}

		root.put(EMAIL_MODULE, info.getEmailTemplateBuilder());
		root.put(EMAIL, info.getEmailTemplateBuilder());
		root.put(SCHEDULER, info.getScheduler());
		root.put(AUDIT_TRAIL, info.getAuditTrail());
		root.put(HISTORY, info.getEntityHistory());
		root.put(REPORTING_MODULE, info.getReporting());
		Boolean includeSharing = Boolean.parseBoolean(env.getProperty("fastCode.reporting.includeSharing").toString());

		root.put(INCLUDE_SHARING, includeSharing);
		root.put(UPGRADE, info.getUpgrade());
		root.put(DATASOURCE_TYPE, info.getDatasourceType());
		if(info.getDatasourceType().equalsIgnoreCase("mysql")) {
			root.put(SCHEMA_NAME, info.getDatabaseName());
		}
		else if(info.getDatasourceType().equalsIgnoreCase("h2")) {
			root.put(SCHEMA_NAME, SAMPLE_SCHEMA);
		}
		else {
			root.put(SCHEMA_NAME, info.getSchema());
		}
		root.put(REGISTRATION_MODULE, info.getRegistration());
		root.put("IsUsers", info.getAuthenticationInfo().getIsUsers());

		root.put("Count", entitiesList.size());
		root.put("DefaultRolePermissionsCount", defaultRolePermissions.size());
		List<Integer> fileCountList = new ArrayList<Integer>();
		fileCountList.add(1);
		if(!info.getUpgrade()) {
			root.put("FileCountList", fileCountList);
			root.put("PermissionFilesCountList", fileCountList);
			root.put("TestChangelogVersionCountList", fileCountList);

		}
		if(info.getAuthenticationInfo().getAuthenticationTable() != null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, customAuthTable);
			root.put(AUTH_HELPER_ENTITY_LIST, codeGeneratorUtils.getAuthHelperEntitiesList(customAuthTable));
			Map<String, FieldDetails> authFieldsMap = details.get(customAuthTable).getAuthenticationFieldsMap();
			root.put(AUTHENTICATION_FIELDS,authFieldsMap);
			if(info.getDatasourceType().equalsIgnoreCase("mysql")) {
				Map<String, String> connectionProps = entityGeneratorUtils.parseConnectionString(info);
				List<String> primaryKeyColumns = uniqueIndexes.getPrimryIndexesWithColumns(connectionProps, details.get(customAuthTable).getEntityTableName());
				if(primaryKeyColumns !=null) {
					root.put("PkColumn",primaryKeyColumns);
				}
			}
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			root.put(AUTH_HELPER_ENTITY_LIST, codeGeneratorUtils.getAuthHelperEntitiesList(USER));
		}


		if(!authType.equals(AuthenticationType.NONE)) {
			root.put(TABLE_NAME,details.get(customAuthTable).getEntityTableName());
			root.put(FIELDS,details.get(customAuthTable).getAllFieldsMap());
			root.put(PRIMARY_KEYS,details.get(customAuthTable).getPrimaryKeys());
			if(authType.equals(AuthenticationType.LDAP) && info.getAuthenticationInfo().getFieldsInfo() != null) {

				for(Map.Entry<String, List<FieldInfo>> entry : info.getAuthenticationInfo().getFieldsInfo().entrySet())
				{
					if(entry.getKey().equalsIgnoreCase("User")) {
						root.put("UserFieldsInfo", entry.getValue());
					}
					if(entry.getKey().equalsIgnoreCase("Role")) {
						root.put("RoleFieldsInfo", entry.getValue());
					}
				}
			}
		}

		root.put(AUTHENTICATION_TYPE, authType.getName());

		List<String> entities = new ArrayList<String>();
		for(Map.Entry<String,EntityDetails> entry : details.entrySet())
		{
			String tableName =entry.getValue().getEntityTableName();
			if(tableName !=null) {
				entities.add(tableName.replace("\\\"", ""));
			}
		}

		root.put(TABLE_NAME_LIST, entities);
		root.put(EMAIL_API, info.getEmailApi());
		root.put(DOCUMENT_API, info.getDocumentApi());
		root.put(USER_ONLY, info.getAuthenticationInfo().getUserOnly());
		root.put(EMAIL_MODULE, info.getEmailTemplateBuilder());

		//		if(info.getDatasourceType().equalsIgnoreCase("h2")) {
		//			backEndTemplate.put("backendTemplates/liquibase/" + info.getSchema() + "/db.sample.xml.ftl", "db.sample.xml");
		//			Map<String, Object> dataTemplates = getTemplatesByPath(TEMPLATE_FOLDER + "/backendTemplates/liquibase/" + info.getSchema() + "/data");
		//			Map<String, Object> filteredTemplates = new HashMap<String, Object>();
		//			if(!authType.equals(AuthenticationType.LDAP)) {
		//				for(Map.Entry<String, Object> entry : dataTemplates.entrySet()) {
		//					if(!(entry.getKey().toLowerCase().contains("ldaprolehistory") || entry.getKey().toLowerCase().contains("ldapuserhistory"))) {
		//						filteredTemplates.put(entry.getKey(), entry.getValue());
		//					}
		//				}
		//			}
		//			else {
		//				if(info.getAuthenticationInfo().getIsUsers()) {
		//					for(Map.Entry<String, Object> entry : dataTemplates.entrySet()) {
		//						if(!entry.getKey().toLowerCase().contains("ldaprolehistory")) {
		//							filteredTemplates.put(entry.getKey(), entry.getValue());
		//						}
		//					}
		//				}
		//				else {
		//					filteredTemplates = dataTemplates;
		//				}
		//			}
		//			codeGeneratorUtils.generateFiles(filteredTemplates, root, dataDestPath, TEMPLATE_FOLDER + "/backendTemplates/liquibase/" + info.getSchema() + "/data");
		//		}

		Map<String, Object> dataTemplates = new HashMap<String, Object>();

		if(!info.getUpgrade()) {
			backEndTemplate.put("backendTemplates/liquibase/db.data.xml.ftl", "db.data.xml");
			if(!authType.equals(AuthenticationType.NONE)) {
				//	Map<String, Object> dataTemplates = getTemplatesByPath(TEMPLATE_FOLDER + "/backendTemplates/liquibase/data");
				if(!(authType == AuthenticationType.LDAP && !info.getAuthenticationInfo().getUserOnly() )) {
					dataTemplates.put("userrole.csv.ftl","userrole.csv");	
					dataTemplates.put("user.csv.ftl","user.csv");
					dataTemplates.put("userpreference.csv.ftl","userpreference.csv");
				}
				dataTemplates.put("rolepermission.csv.ftl","rolepermission.csv");

				dataTemplates.put("permission.csv.ftl","permission_1.csv");
				dataTemplates.put("role.csv.ftl","role.csv");

				//Map<String, Object> filteredTemplates = new HashMap<String, Object>();
				//				if(authType.equals(AuthenticationType.LDAP)) {
				//					dataTemplates.put("ldapuserhistory.csv.ftl","ldapuserhistory.csv");
				//
				//					if(!info.getAuthenticationInfo().getIsUsers()) {
				//						dataTemplates.put("ldaprolehistory.csv.ftl","ldaprolehistory.csv");
				//					}
				//				}


				//					for(Map.Entry<String, Object> entry : dataTemplates.entrySet()) {
				//						if(!(entry.getKey().toLowerCase().contains("ldaprolehistory") || entry.getKey().toLowerCase().contains("ldapuserhistory"))) {
				//							if(entry.getValue().toString().contains("/permission.csv")) {
				//								filteredTemplates.put(entry.getKey(), entry.getValue().toString().replace("permission.csv", "permission_1.csv"));
				//							}
				//							else {
				//								filteredTemplates.put(entry.getKey(), entry.getValue());
				//							}
				//						}
				//					}

				//				else {
				//					if(info.getAuthenticationInfo().getIsUsers()) {
				//						for(Map.Entry<String, Object> entry : dataTemplates.entrySet()) {
				//							if(!entry.getKey().toLowerCase().contains("ldaprolehistory")) {
				//								filteredTemplates.put(entry.getKey(), entry.getValue());
				//							}
				//						}
				//					}
				//					else {
				//						filteredTemplates = dataTemplates;
				//					}
				//				}
			}
		}

		if(info.getEmailTemplateBuilder()) {
			dataTemplates.put("emailVariableType.csv.ftl", "emailVariableType.csv");
			dataTemplates.put("emailMasterEntity.csv.ftl", "emailMasterEntity.csv");
		}
		codeGeneratorUtils.generateFiles(dataTemplates, root, dataDestPath, TEMPLATE_FOLDER + "/backendTemplates/liquibase/data");


		//		if(authType.equals(AuthenticationType.LDAP)) {
		//			backEndTemplate.put("backendTemplates/liquibase/db.ldapTables.xml.ftl", "db.ldapTables.xml");
		//		}
		if(!info.getUpgrade()) {
			backEndTemplate.put("backendTemplates/liquibase/db.changelog-master.xml.ftl", "db.changelog-master.xml");
			backEndTemplate.put("backendTemplates/liquibase/db.initialTables.xml.ftl", "db.initialTables.xml");
			backEndTemplate.put("backendTemplates/liquibase/db.updateExistingTables.xml.ftl", "db.addVersionToExistingTables_1.xml");
			if(info.getDatasourceType().equalsIgnoreCase("h2")) {
				backEndTemplate.put("backendTemplates/liquibase/db.timesheetTables.xml.ftl", "db.timesheetTables.xml");
				backEndTemplate.put("backendTemplates/liquibase/db.timesheetTablesTest.xml.ftl", "/test/db.schemaChangeLog.xml");
			}
		}
		if(info.getScheduler())
			backEndTemplate.put("backendTemplates/liquibase/db.quartzTables.xml.ftl", "db.quartzTables.xml");
		if(info.getReporting())
		{
			backEndTemplate.put("backendTemplates/liquibase/db.reportingTables.xml.ftl", "db.reportingTables.xml");
		}
		if(info.getEmailApi())
		{
			backEndTemplate.put("backendTemplates/liquibase/db.emailApi.xml.ftl", "db.emailApi.xml");
		}
		if(info.getDocumentApi() || info.getEmailApi())
		{
			backEndTemplate.put("backendTemplates/liquibase/db.documentApi.xml.ftl", "db.documentApi.xml");	
		}

		//		if(info.getDatasourceType().equalsIgnoreCase("h2")) {
		//			root.put(TIMESHEET_PERMISSIONS, getExtraPermissionsForSampleApp());
		//			root.put(EMPLOYEE_PERMISSIONS, getExtraPermissionsForEmployee());
		//			root.put(MANAGER_PERMISSIONS, getExtraPermissionsForManager());
		//			root.put(ADMIN_PERMISSIONS, getExtraPermissionsForAdmin());
		//			root.put(USERS, getExtraUsersForSampleApp());
		//			root.put(USER_PREFERENCE, getDefaultUserpreferenceForSampleApp());
		//			root.put(ROLES, getExtraRolesForSampleApp());
		//			root.put(EMPLOYEES, getExtraEmployees());
		//			root.put(MANAGERS, getExtraManagers());
		//			root.put("employees1Tasks", getEmployee1Tasks());
		//			root.put("employees2Tasks", getEmployee2Tasks());
		//			
		//			backEndTemplate.put("backendTemplates/liquibase/db.timesheetData.xml.ftl", "db.timesheetData.xml");
		//		}


		codeGeneratorUtils.generateFiles(backEndTemplate, root, destPath,TEMPLATE_FOLDER);
		if(!info.getUpgrade()) {
			codeGeneratorUtils.generateFiles(getLiquibaseTestFiles(info.getDatasourceType()), root, destPath+"/test",TEMPLATE_FOLDER);

			if(!info.getDatasourceType().equalsIgnoreCase("h2")) {
				generateDatabaseChangeLog(destPath, basePath);
			}
		}
	}

	private void generateDatabaseChangeLog(String destPath, String basePath) {
		System.out.println("dest path " + destPath);
		System.out.println("base path " + basePath);
		String filePath = destPath+"/test/db.schemaChangeLog.xml";
		if(new File(filePath).exists()) {
			new File(filePath).delete();
		}
		//org.liquibase:liquibase-maven-plugin
		String cmd = "mvn org.liquibase:liquibase-maven-plugin:generateChangeLog -Dliquibase.outputChangeLogFile="+filePath; // -Dliquibase.url=jdbc:postgresql://localhost:5432/demo?currentSchema=typestest -Dliquibase.username=postgres -Dliquibase.password=fastcode -Dliquibase.driver=org.postgresql.Driver -Dliquibase.defaultSchemaName=typestest";
		commandUtils.runProcess(cmd, basePath+"/");

		liquibaseChangeLogModifier.updateLiquibaseChangLog(filePath);
	}

	private List<Long> getEmployee1Tasks(){
		List<Long> tasks = new ArrayList<Long>();
		tasks.add(1L);
		tasks.add(2L);
		tasks.add(5L);
		tasks.add(6L);
		return tasks;
	}

	private List<Long> getEmployee2Tasks(){
		List<Long> tasks = new ArrayList<Long>();
		tasks.add(3L);
		tasks.add(4L);
		tasks.add(7L);
		tasks.add(8L);
		return tasks;
	}

	private List<Map<String,Object>> getExtraRolesForSampleApp() {
		List<Map<String,Object>> roles = new ArrayList<Map<String,Object>>();

		Map<String,Object> role = new HashMap<String,Object>();
		role.put("displayName", "Employee");
		role.put("name", "ROLE_Employee");
		roles.add(role);

		Map<String,Object> role2 = new HashMap<String,Object>();
		role2.put("displayName", "Manager");
		role2.put("name", "ROLE_Manager");
		roles.add(role2);

		Map<String,Object> role3 = new HashMap<String,Object>();
		role3.put("displayName", "Developer");
		role3.put("name", "ROLE_Developer");
		roles.add(role3);

		return roles;
	}

	private List<Map<String,Object>> getExtraPermissionsForSampleApp() {
		List<Map<String,Object>> permissions = new ArrayList<Map<String,Object>>();

		Map<String,Object> permission = new HashMap<String,Object>();
		permission.put("displayName", "Set reminder for email notifications");
		permission.put("name", "SET_REMINDER");
		permissions.add(permission);

		Map<String,Object> permission2 = new HashMap<String,Object>();
		permission2.put("displayName", "Create timesheetDetails in bulk");
		permission2.put("name", "CREATE_TIMESHEETDETAILS_BULK");
		permissions.add(permission2);

		Map<String,Object> permission3 = new HashMap<String,Object>();
		permission3.put("displayName", "Show entities");
		permission3.put("name", "SHOW_ENTITIES");
		permissions.add(permission3);

		Map<String,Object> permission4 = new HashMap<String,Object>();
		permission4.put("displayName", "Find by date timesheetdetails");
		permission4.put("name", "FIND_BY_DATE_TIMESHEETDETAILS");
		permissions.add(permission4);

		Map<String,Object> permission5 = new HashMap<String,Object>();
		permission5.put("displayName", "Read timesheet with timesheetdetails");
		permission5.put("name", "READ_TIMESHEET_WITH_DETAILS");
		permissions.add(permission5);

		Map<String,Object> permission6 = new HashMap<String,Object>();
		permission6.put("displayName", "Submit timesheet");
		permission6.put("name", "SUBMIT_TIMESHEET");
		permissions.add(permission6);

		Map<String,Object> permission7 = new HashMap<String,Object>();
		permission7.put("displayName", "Change timesheet status");
		permission7.put("name", "CHANGE_TIMESHEET_STATUS");
		permissions.add(permission7);

		return permissions;
	}

	private List<String> getExtraPermissionsForEmployee() {
		List<String> permissions = new ArrayList<String>();

		permissions.add("SET_REMINDER");
		permissions.add("CREATE_TIMESHEETDETAILS_BULK");
		permissions.add("FIND_BY_DATE_TIMESHEETDETAILS");
		permissions.add("READ_TIMESHEET_WITH_DETAILS");
		permissions.add("SUBMIT_TIMESHEET");
		permissions.add("TIMEOFFTYPEENTITY_READ");
		permissions.add("TIMESHEETENTITY_CREATE");

		return permissions;
	}

	private List<String> getExtraPermissionsForManager() {
		List<String> permissions = new ArrayList<String>();

		permissions.add("CHANGE_TIMESHEET_STATUS");
		permissions.add("TIMESHEETENTITY_READ");

		return permissions;
	}

	private List<String> getExtraPermissionsForAdmin() {
		List<String> permissions = new ArrayList<String>();

		permissions.add("SHOW_ENTITIES");

		return permissions;
	}

	private List<String> getExtraPermissionsForDeveloper() {
		List<String> permissions = new ArrayList<String>();

		permissions.add("SHOW_ENTITIES");
		permissions.add("TIMESHEETSTATUSENTITY_CREATE");
		permissions.add("TIMESHEETSTATUSENTITY_READ");
		permissions.add("TIMESHEETSTATUSENTITY_UPDATE");
		permissions.add("TIMESHEETSTATUSENTITY_DELETE");
		permissions.add("TIMEOFFTYPEENTITY_CREATE");
		permissions.add("TIMESHEETENTITY_READ");
		permissions.add("TIMESHEETENTITY_UPDATE");
		permissions.add("TIMESHEETENTITY_DELETE");

		return permissions;
	}

	private List<String> getExtraEmployees() {
		List<String> employees = new ArrayList<String>();

		employees.add("employee1");
		employees.add("employee2");

		return employees;
	}

	private List<String> getExtraManagers() {
		List<String> managers = new ArrayList<String>();

		managers.add("manager");

		return managers;
	}

	private List<Map<String,Object>> getExtraUsersForSampleApp() {
		List<Map<String,Object>> users = new ArrayList<Map<String,Object>>();

		Map<String,Object> user = new HashMap<String,Object>();
		user.put("firstname","employee1");
		user.put("lastname","employee1");
		user.put("username","employee1");
		user.put("emailaddress","employee1@demo.com");
		user.put("isactive", true);
		user.put("password","$2a$10$W1bzIA9LUG21QvDZdiwUx.vnTFk/IIFd9paofhrGNj6dxS.c2px8W");
		user.put("join_date", new Date());
		users.add(user);

		Map<String,Object> user2 = new HashMap<String,Object>();
		user2.put("firstname","employee2");
		user2.put("lastname","employee2");
		user2.put("username","employee2");
		user2.put("emailaddress","employee2@demo.com");
		user2.put("isactive", true);
		user2.put("password","$2a$10$W1bzIA9LUG21QvDZdiwUx.vnTFk/IIFd9paofhrGNj6dxS.c2px8W");
		user2.put("join_date", new Date());
		users.add(user2);

		Map<String,Object> user3 = new HashMap<String,Object>();
		user3.put("firstname","manager");
		user3.put("lastname","manager");
		user3.put("username","manager");
		user3.put("emailaddress","manager@demo.com");
		user3.put("isactive", true);
		user3.put("password","$2a$10$W1bzIA9LUG21QvDZdiwUx.vnTFk/IIFd9paofhrGNj6dxS.c2px8W");
		user3.put("join_date", new Date());
		users.add(user3);

		Map<String,Object> user4 = new HashMap<String,Object>();
		user4.put("firstname","developer");
		user4.put("lastname","developer");
		user4.put("username","developer");
		user4.put("emailaddress","developer@demo.com");
		user4.put("isactive", true);
		user4.put("password","$2a$10$W1bzIA9LUG21QvDZdiwUx.vnTFk/IIFd9paofhrGNj6dxS.c2px8W");
		user4.put("join_date", new Date());
		users.add(user4);

		return users;
	}


	private Map<String,Object> getDefaultUserpreferenceForSampleApp() {

		Map<String,Object> userpreference = new HashMap<String,Object>();

		userpreference.put("language", "en");
		userpreference.put("theme", "default-theme");

		return userpreference;
	}


	public void generateApplicationProperties(Map<String, Object> root, String destPath)
	{
		Map<String, Object> backEndTemplate = new HashMap<>();
		//	backEndTemplate.put("backendTemplates/application.properties.ftl", "application.properties");
		backEndTemplate.put("backendTemplates/logback-spring.xml.ftl", "logback-spring.xml");
		backEndTemplate.put("backendTemplates/application-dev.properties.ftl", "application-dev.properties");
		backEndTemplate.put("backendTemplates/application.properties.ftl", "application.properties");
		backEndTemplate.put("backendTemplates/application-prod.properties.ftl", "application-prod.properties");

		if(!root.get(AUTHENTICATION_TYPE).equals(AuthenticationType.NONE)) {
			//		backEndTemplate.put("backendTemplates/application-bootstrap.properties.ftl", "application-bootstrap.properties");	
		}

		backEndTemplate.put("backendTemplates/liquibase.properties.ftl", "liquibase.properties");
		//	backEndTemplate.put("backendTemplates/application-local.properties.ftl", "application-local.properties");
		backEndTemplate.put("backendTemplates/application-test.properties.ftl", "application-test.properties");
		new File(destPath).mkdirs();
		codeGeneratorUtils.generateFiles(backEndTemplate, root, destPath,TEMPLATE_FOLDER);
	}

	//	public void modifyMainClass(String destPath,String appName)
	//	{
	//
	//		StringBuilder sourceBuilder=new StringBuilder();
	//		sourceBuilder.setLength(0);
	//
	//		sourceBuilder.append("import org.springframework.data.jpa.repository.config.EnableJpaRepositories;\n");
	//		sourceBuilder.append("\n@EnableJpaRepositories(basePackages = {\""+appName+"\"})");
	//
	//		String packageName = appName.replace(".", "/");
	//		String className = appName.substring(appName.lastIndexOf('.') + 1);
	//		className = className.substring(0, 1).toUpperCase() + className.substring(1) + "Application.java";
	//		String data = " ";
	//		try {
	//			data = FileUtils.readFileToString(new File(destPath + "/" + packageName + "/" + className),StandardCharsets.UTF_8);
	//
	//			StringBuilder builder=new StringBuilder();
	//
	//			builder.append(data);
	//			int index = builder.lastIndexOf("@");
	//			builder.insert(index - 1 , sourceBuilder.toString());
	//
	//			File fileName = new File(destPath + "/" + packageName + "/" + className);
	//			try (PrintWriter writer = new PrintWriter(fileName)) {
	//				writer.println(builder.toString());
	//			} catch (FileNotFoundException e) {
	//				logHelper.getLogger().error("File Not Found Exception : ", e.getMessage());
	//			}
	//
	//		} catch (Exception e) {
	//			logHelper.getLogger().error("Unable to read File : ", e.getMessage());
	//		}
	//	}

	//	public void modifyMainTestClass(String destPath,String appName)
	//	{
	//		StringBuilder sourceBuilder=new StringBuilder();
	//		sourceBuilder.setLength(0);
	//
	//		sourceBuilder.append("import org.springframework.test.context.ActiveProfiles;\n");
	//		sourceBuilder.append("\n@ActiveProfiles(\"test\")");
	//
	//		String packageName = appName.replace(".", "/");
	//		String className = appName.substring(appName.lastIndexOf('.') + 1);
	//		className = className.substring(0, 1).toUpperCase() + className.substring(1) + "ApplicationTests.java";
	//		String data = " ";
	//		try {
	//			data = FileUtils.readFileToString(new File(destPath + "/" + packageName + "/" + className),StandardCharsets.UTF_8);
	//
	//			StringBuilder builder=new StringBuilder();
	//
	//			builder.append(data);
	//			int index = builder.indexOf("@");
	//			builder.insert(index - 1 , sourceBuilder.toString());
	//
	//
	//			File fileName = new File(destPath + "/" + packageName + "/" + className);
	//
	//			try (PrintWriter writer = new PrintWriter(fileName)) {
	//				writer.println(builder.toString());
	//			} catch (FileNotFoundException e) {
	//				logHelper.getLogger().error("File Not Found Exception : ", e.getMessage());
	//			}
	//
	//		} catch (Exception e) {
	//			logHelper.getLogger().error("Unable to read File : ", e.getMessage());
	//		}
	//	}

	public void generateSanatizerCode(String destination, String packageName)
	{
		Map<String, Object> root = new HashMap<>();

		root.put(PACKAGE_NAME, packageName.concat(".security.sanitization"));
		codeGeneratorUtils.generateFiles(getTemplatesByPath(TEMPLATE_FOLDER.concat("/backendTemplates/sanitization")), root, destination,TEMPLATE_FOLDER.concat("/backendTemplates/sanitization"));

	}

	private Map<String, Object> getTemplatesByPath(String path) {
		List<String> filesList = contentReader.getFilesFromFolder(path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + path,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + path,"");
			templates.put(p, p.substring(0, p.lastIndexOf('.')));

		}

		return templates;
	}

	public void generateEncryptionCode(String destination, String packageName)
	{
		Map<String, Object> root = new HashMap<>();

		root.put(PACKAGE_NAME, packageName.concat(".security.encryption"));
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		codeGeneratorUtils.generateFiles(getTemplatesByPath(TEMPLATE_FOLDER.concat("/backendTemplates/encryption")), root, destination,TEMPLATE_FOLDER.concat("/backendTemplates/encryption"));

	}


}
