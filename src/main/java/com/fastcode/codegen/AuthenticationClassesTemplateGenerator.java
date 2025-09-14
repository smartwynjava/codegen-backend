package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;
import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.entitycodegen.AuthenticationInfo;
import com.fastcode.entitycodegen.AuthenticationType;
import com.fastcode.entitycodegen.EntityDetails;

@Component
public class AuthenticationClassesTemplateGenerator {

	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;
	
	@Autowired
	private Environment env;

	private static final String USER_PREFERENCE = "userpreference";
	private static final String USER_PERMISSION = "userpermission";
	private static final String USER_ROLE = "userrole";
	private static final String BACKEND_TEMPLATE_FOLDER = "/templates/backendTemplates";
	private static final String REGISTRATION_TEMPLATE_FOLDER = "/templates/backendTemplates/registration";
	private static final String AUTHORIZATION_TEMPLATE_FOLDER = "/templates/backendTemplates/authenticationTemplates";
	private static final String FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER = "/templates/frontendAuthorization";
	private static final String FRONTEND_REGISTRATION_TEMPLATE_FOLDER = "/templates/frontendRegistrationTemplates";
	private static final String FRONTEND_REGISTRATION_EXTENDED_FOLDER = "/templates/frontendRegistrationExtended";
	private static final String AUTHORIZATION_TEST_TEMPLATE_FOLDER = "/templates/backendTemplates/authenticationTestTemplates";

	public void generateAutheticationClasses(GenerationInfo info, String packageName, Map<String, EntityDetails> details, AppsEntity appEntity) {

		final String backendAppFolder = info.getDestinationPath() +"/"+ info.getName() + "/" + packageName.substring(packageName.lastIndexOf('.') + 1) + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/");
//		final String backendTestFolder = info.getDestinationPath() +"/"+ info.getName() + "/" + packageName.substring(packageName.lastIndexOf('.') + 1) + "/src/test/java/" + packageName.replace(".", "/");

		Map<String, Object> root = buildBackendRootMap(packageName,info.getSchema(), info.getAuthenticationInfo(), details,info.getEntityHistory(),info.getProcessManagement(), info.getReporting(), info.getRegistration(), info);
//        if(!info.getUpgrade()) {
//		generateBackendFiles(info.getAuthenticationInfo(),root,backendAppFolder,backendTestFolder, info.getTestCases(), info.getRegistration(), info.getUpgrade());
//        }
		if(info.getGenerationType().equalsIgnoreCase("all")) {
			generateFrontendAuthorization(info, packageName, root);
		}

	//	generateAppStartupRunner(details, backendAppFolder,root,info.getEmailTemplateBuilder(),info.getScheduler(),info.getAuditTrail(),info.getProcessManagement(),info.getReporting());
		
		if(info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.DATABASE) && info.getRegistration()) {
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getRegistration() && appEntity.getRegistration()))) {
			generateRegistartionController(root,backendAppFolder);
			if(!info.getGenerationType().equalsIgnoreCase("backend")) {
				generateFrontendRegistrationCode(info.getDestinationPath() +"/"+ info.getName(), packageName, root, info.getUpgrade());
			}
			}
		}
		
		//	generateAppStartupRunner(details, backendAppFolder,root,info.getEmailTemplateBuilder(),info.getScheduler(),info.getAuditTrail()); 
	}

	public void generateBackendFiles(AuthenticationInfo authenticationInfo, Map<String, Object> root,String backendAppFolder, String backendTestFolder, Boolean testCases, Boolean registration, Boolean upgrade)
	{

		String authSchema = authenticationInfo.getAuthenticationTable();
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		Boolean userOnly = authenticationInfo.getUserOnly(); 

		Map<String, Object> templates = new HashMap<>();
		Map<String, Object> testTemplates = new HashMap<>();

		if(authType.equals(AuthenticationType.DATABASE) || (!authType.equals(AuthenticationType.DATABASE) && userOnly))
		{
			templates=getBackendAuthorizationFiles(AUTHORIZATION_TEMPLATE_FOLDER, authSchema, authType, registration, upgrade);
			if(testCases) {
				testTemplates=getBackendAuthorizationTestFiles(AUTHORIZATION_TEST_TEMPLATE_FOLDER,authSchema, upgrade);
			}
		}
		else
		{
			templates = getAuthenticationTemplatesForUserGroupCase(AUTHORIZATION_TEMPLATE_FOLDER, authSchema, authType, registration, upgrade);
			if(testCases) {
				testTemplates=getAuthenticationTemplatesForUserGroupCase(AUTHORIZATION_TEST_TEMPLATE_FOLDER, authSchema, authType, registration,upgrade);
			}
		}

		codeGeneratorUtils.generateFiles(templates, root, backendAppFolder,AUTHORIZATION_TEMPLATE_FOLDER);
		if(testCases) {
			codeGeneratorUtils.generateFiles(testTemplates, root, backendTestFolder,AUTHORIZATION_TEST_TEMPLATE_FOLDER);
		}
	}

	public Map<String,Object> buildBackendRootMap(String packageName,String schemaName,AuthenticationInfo authenticationInfo,Map<String,EntityDetails> details, 
			Boolean history, Boolean processManagement, Boolean reporting, Boolean registration, GenerationInfo info)
	{
		String authSchema = authenticationInfo.getAuthenticationTable();
		Boolean includeSharing = Boolean.parseBoolean(env.getProperty("fastCode.reporting.includeSharing").toString()); 


		Map<String, Object> root = new HashMap<>();
		root.put(PACKAGE_NAME, packageName);
		root.put(EXTENDED_PACKAGE_NAME, packageName.concat(".extended"));
        root.put(REPORTING_MODULE, reporting);
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(USER_ONLY, authenticationInfo.getUserOnly());
		root.put(AUTHENTICATION_TYPE, authenticationInfo.getAuthenticationType().getName());
		root.put(SCHEMA_NAME, schemaName);
		root.put(HISTORY, history);
		root.put(PROCESS_MANAGEMENT, processManagement);
		root.put(REGISTRATION_MODULE, registration);
		root.put(INCLUDE_SHARING, includeSharing);
		root.put(NUMERIC_TYPES, codeGeneratorUtils.getNumericTypesList());
		root.put(DATE_TYPES, codeGeneratorUtils.getDateTypesList());
		if(authSchema !=null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, authSchema);
			root.put(MODULE_NAME, codeGeneratorUtils.camelCaseToKebabCase(authenticationInfo.getAuthenticationTable()));
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			root.put(MODULE_NAME, USER.toLowerCase());
			authSchema = USER;
		}

		EntityDetails entityDetails = details.get(authSchema);

		if(entityDetails!=null)
		{
			root.put(CLASS_NAME,authSchema);
			root.put(ID_CLASS,authSchema.concat("Id"));
			root.put(COMPOSITE_KEY_CLASSES,entityDetails.getCompositeKeyClasses());
			root.put(FIELDS, entityDetails.getFieldsMap());
			root.put(AUTHENTICATION_FIELDS, entityDetails.getAuthenticationFieldsMap());
			root.put(DESCRIPTIVE_FIELD, entityDetails.getEntitiesDescriptiveFieldMap());
			root.put(PRIMARY_KEYS, entityDetails.getPrimaryKeys());
			root.put(RELATIONSHIP, entityDetails.getRelationsMap());
			root.put("AuthPrimaryKeys", entityDetails.getPrimaryKeys());
			
			List<String> displayFields;
			List<String> createUpdateFields;
			if(info.getEntitiesFieldsForFrontend() != null && info.getEntitiesFieldsForFrontend().containsKey(authSchema)) {
				displayFields = info.getEntitiesFieldsForFrontend().get(authSchema)
						.entrySet()
						.stream()
						.filter(e -> (Boolean)e.getValue().get("display"))
						.map(e -> (e.getKey()))
						.collect(Collectors.toList());
				createUpdateFields = info.getEntitiesFieldsForFrontend().get(authSchema)
						.entrySet()
						.stream()
						.filter(e -> (Boolean)e.getValue().get("create_update"))
						.map(e -> (e.getKey()))
						.collect(Collectors.toList());
			}
			else {
				displayFields = entityDetails.getFieldsMap()
						.entrySet()
						.stream()
						.map(e -> (e.getKey()))
						.collect(Collectors.toList());
				createUpdateFields = entityDetails.getFieldsMap()
						.entrySet()
						.stream()
						.map(e -> (e.getKey()))
						.collect(Collectors.toList());
			}
			root.put(DISPLAY_FIELDS, displayFields);
			root.put(CREATE_UPDATE_FIELDS, createUpdateFields);
		}

		return root;  
	}

	public Map<String, Object> getAuthenticationTemplatesForUserGroupCase(String templatePath, String authTable, AuthenticationType authenticationType, Boolean registration, Boolean upgrade) {
		List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(templatePath);
		filesList = codeGeneratorUtils.replaceFileNames(filesList, templatePath);

		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String outputFileName = filePath.substring(0, filePath.lastIndexOf('.'));

			if(authTable == null) {
			if(!(shouldIncludePasswordFiles(authenticationType, outputFileName) || (!authenticationType.equals(AuthenticationType.DATABASE) && outputFileName.contains("tokenverification")) ||
					(authenticationType.equals(AuthenticationType.OIDC) && (outputFileName.contains("IJwtRepository") || outputFileName.contains("JWTAppService")))))
			{
				Boolean includeTemplates = outputFileName.contains("UserDetailsServiceImpl") || outputFileName.contains("PasswordController");

				if(!((outputFileName.toLowerCase().contains(USER_PERMISSION) || outputFileName.toLowerCase().contains(USER_ROLE)) && !outputFileName.toLowerCase().contains(USER_PREFERENCE))  && !includeTemplates)
				{ 	
					if(!(outputFileName.contains("JWTAuthentication") && authenticationType.equals(AuthenticationType.OIDC)))
					{
						if(!(filePath.contains("extended") && upgrade))
						templates.put(filePath, outputFileName);
					}
				}
			}
			}
			else
			{
				if(!(shouldIncludePasswordFiles(authenticationType, outputFileName) || (!authenticationType.equals(AuthenticationType.DATABASE) && outputFileName.contains("tokenverification")) ||
						(authenticationType.equals(AuthenticationType.OIDC) && (outputFileName.contains("IJwtRepository") || outputFileName.contains("JWTAppService")))))
				{
					Boolean includeTemplates = outputFileName.contains("UserDetailsServiceImpl") || outputFileName.contains("PasswordController");

					if(outputFileName.toLowerCase().contains(USER_PREFERENCE))
					{
						outputFileName = outputFileName.replace(USER, authTable);
						outputFileName = outputFileName.replace(USER.toLowerCase(), authTable.toLowerCase());
					}

					if(!(outputFileName.toLowerCase().contains(USER.toLowerCase()) && !(outputFileName.contains("LoginUser")  || outputFileName.toLowerCase().contains(authTable.toLowerCase().concat("preference"))))  && !includeTemplates)
					{ 	
						if(!((outputFileName.contains("JWTAuthentication") || outputFileName.contains("LoginUser")) && authenticationType.equals(AuthenticationType.OIDC)))
						{
							if(!(filePath.contains("extended") && upgrade))
							templates.put(filePath, outputFileName);
						}
					}
					
				}
			}
	
		}

		return templates;
	}

	public Boolean shouldIncludePasswordFiles(AuthenticationType authType, String outputFileName)
	{
		Boolean shouldIncludePasswordFiles = (authType.equals(AuthenticationType.OIDC) || authType.equals(AuthenticationType.LDAP)) && (outputFileName.contains("UpdatePasswordInput")
				|| outputFileName.contains("ResetPasswordInput") || outputFileName.contains("PasswordController"));

		return shouldIncludePasswordFiles;
	}

	public Map<String, Object> getBackendAuthorizationFiles(String templatePath, String authTable, AuthenticationType authType, Boolean registration, Boolean upgrade) {
		List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(templatePath);
		filesList = codeGeneratorUtils.replaceFileNames(filesList, templatePath);

		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String outputFileName = filePath.substring(0, filePath.lastIndexOf('.'));
			if(!(shouldIncludePasswordFiles(authType, outputFileName) || (!authType.equals(AuthenticationType.DATABASE) && (outputFileName.contains("tokenverification") || outputFileName.contains("PasswordController"))) ||
					(authType.equals(AuthenticationType.OIDC) && (outputFileName.contains("IJwtRepository") || outputFileName.contains("JWTAppService")))))

			{
				if(authTable==null)
				{ 
					if(shouldIncludeTemplatesIfDefaultUser(outputFileName, authType) || outputFileName.toLowerCase().contains(USER_PREFERENCE))
					{
						if(!(filePath.contains("extended") && upgrade))
							templates.put(filePath, outputFileName);
					}
				}
				else  
				{ 
					if((outputFileName.toLowerCase().contains(USER_PREFERENCE) || outputFileName.toLowerCase().contains(USER_PERMISSION) || outputFileName.toLowerCase().contains(USER_ROLE)))
					{
						outputFileName = outputFileName.replace(USER, authTable);
						outputFileName = outputFileName.replace(USER.toLowerCase(), authTable.toLowerCase());
					}

					if(shouldIncludeTemplatesIfCustomUser(outputFileName, authType, authTable))
					{
						if(outputFileName.contains("GetCU"))
						{
							outputFileName = outputFileName.replace("CU", authTable);
						}
						if(!(filePath.contains("extended") && upgrade))
							templates.put(filePath, outputFileName);
					}
				}
			}
		}

		return templates;
	}

	public Boolean shouldIncludeTemplatesIfDefaultUser(String outputFileName, AuthenticationType authType)
	{
		Boolean isUserRelationDto = outputFileName.contains("GetCU");
		Boolean isDatabaseUserImplClass = outputFileName.contains("UserDetailsServiceImpl") && !authType.equals(AuthenticationType.DATABASE);
		Boolean excludeFileIfOidc = outputFileName.contains("JWTAuthentication") && authType.equals(AuthenticationType.OIDC);
      
		return !isUserRelationDto && !(excludeFileIfOidc || isDatabaseUserImplClass) ;
	}

	public Boolean shouldIncludeTemplatesIfCustomUser(String outputFileName, AuthenticationType authType, String authTable)
	{
		Boolean isUserFile = outputFileName.toLowerCase().contains(USER.toLowerCase());
		Boolean isUserRelationDto = outputFileName.contains("Get".concat(authTable)); 
		Boolean isRequiredFile = outputFileName.toLowerCase().contains(USER_PREFERENCE) || outputFileName.contains("LoginUser") || outputFileName.toLowerCase().contains(authTable.toLowerCase().concat("permission")) || outputFileName.toLowerCase().contains(authTable.toLowerCase().concat("role"));

		Boolean isDatabaseUserImplClass = outputFileName.contains("UserDetailsServiceImpl") && authType.equals(AuthenticationType.DATABASE);
		Boolean excludeFileIfOidc = outputFileName.contains("JWTAuthentication") && authType.equals(AuthenticationType.OIDC);

		Boolean excludeUserFiles = isUserFile && !(isDatabaseUserImplClass || isRequiredFile);
	
		return !excludeUserFiles && (!isUserRelationDto && !excludeFileIfOidc);
	}

	public Map<String, Object> getBackendAuthorizationTestFiles(String templatePath, String authTable, Boolean upgrade) {
		List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(templatePath);
		filesList = codeGeneratorUtils.replaceFileNames(filesList, templatePath);

		Map<String, Object> templates = new HashMap<>(); 

		for (String filePath : filesList) { 
			String outputFileName = filePath.substring(0, filePath.lastIndexOf('.'));
			if(authTable==null)
			{
				if(!(filePath.contains("extended") && upgrade))
				templates.put(filePath, outputFileName);
			}
			else
			{
				if((outputFileName.toLowerCase().contains(USER_PREFERENCE) || outputFileName.toLowerCase().contains(USER_PERMISSION) || outputFileName.toLowerCase().contains(USER_ROLE)))
				{
					outputFileName = outputFileName.replace(USER, authTable);
					outputFileName = outputFileName.replace(USER.toLowerCase(), authTable.toLowerCase());
				}

				if(!(outputFileName.toLowerCase().contains(USER.toLowerCase()) && !(outputFileName.toLowerCase().contains(authTable.toLowerCase().concat("permission")) 
						|| outputFileName.toLowerCase().contains(authTable.toLowerCase().concat("role")) || outputFileName.toLowerCase().contains(authTable.toLowerCase().concat("preference")))))
				{ 		
					if(!(filePath.contains("extended") && upgrade))
					templates.put(filePath, outputFileName);
				}
			}
		}

		return templates;
	}

	public void generateRegistartionController(Map<String, Object> root, String destFolder)
	{
		Map<String, Object> templates = new HashMap<>();
		templates.put("restcontrollers/RegistrationController.java.ftl", "RegistrationController.java");
		
		destFolder = destFolder.concat("/addons/registration/restcontrollers");
		codeGeneratorUtils.generateFiles(templates, root, destFolder,REGISTRATION_TEMPLATE_FOLDER);
	}

	public void generateFrontendRegistrationCode(String destPath, String packageName, Map<String, Object> root, Boolean upgrade)
	{
		String appName =packageName.substring(packageName.lastIndexOf('.') + 1);
		String appFolderPath = destPath.concat("/").concat(appName + "Client/src/app/account/");
		Map<String, Object> templates = getTemplates(FRONTEND_REGISTRATION_TEMPLATE_FOLDER);
		codeGeneratorUtils.generateFiles(templates, root, appFolderPath, FRONTEND_REGISTRATION_TEMPLATE_FOLDER);
		
		if(!upgrade) {
			appFolderPath = destPath.concat("/").concat(appName + "Client/src/app/extended/account/");
			templates = getTemplates(FRONTEND_REGISTRATION_EXTENDED_FOLDER);
			codeGeneratorUtils.generateFiles(templates, root, appFolderPath, FRONTEND_REGISTRATION_EXTENDED_FOLDER);
		}
	}
	
	public Map<String, Object> getTemplates(String path) {   
		List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(path);
		filesList = codeGeneratorUtils.replaceFileNames(filesList, path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			templates.put(filePath, filePath.substring(0, filePath.lastIndexOf('.')));
		}

		return templates;
	}
	
	public void generateFrontendAuthorization(GenerationInfo info, String packageName, Map<String, Object> root) {

		String destPath = info.getDestinationPath() +"/"+ info.getName();

		AuthenticationType authType = info.getAuthenticationInfo().getAuthenticationType();

		root.put(EXCLUDE_ROLE_NEW, !authType.equals(AuthenticationType.DATABASE) && !info.getAuthenticationInfo().getUserOnly());
		root.put(EXCLUDE_USER_NEW, !authType.equals(AuthenticationType.DATABASE));

		String appName =packageName.substring(packageName.lastIndexOf('.') + 1);
		String appFolderPath = destPath.concat("/").concat(appName + "Client/src/app/admin/user-management/");


		generateMiscComponents(destPath, packageName, info.getAuthenticationInfo(), root, info.getUpgrade());
		if(authType.equals(AuthenticationType.DATABASE)){
			generateAccountModule(destPath, packageName, info.getAuthenticationInfo(), root, info.getUpgrade());
		}
		
//		List<String> authorizationEntities = getAuthorizatonEntities(destPath, appName, authenticationInfo);
//
//		for(String entity: authorizationEntities) {
//			String entityPath = FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER + "/admin/user-management/" + entity;
//			if(entity.equals(USER_PERMISSION) && customUser != null ) {
//				generateFrontendAuthorizationComponents(appFolderPath + codeGeneratorUtils.camelCaseToKebabCase(customUser) + "permission", entityPath, authenticationInfo, root);
//			}
//			else if(entity.equals(USER_ROLE) && customUser != null ) {
//				generateFrontendAuthorizationComponents(appFolderPath + codeGeneratorUtils.camelCaseToKebabCase(customUser).concat("role"), entityPath, authenticationInfo, root);
//			}
//			else {
//				generateFrontendAuthorizationComponents(appFolderPath.concat(entity), entityPath, authenticationInfo, root);
//			}
//		}

		if(info.getProcessManagement()) {
			generateFlowableFiles(appFolderPath, appName);
		}
	}
	
	public void generateAccountModule(String destPath, String packageName, AuthenticationInfo authenticationInfo, Map<String, Object> root, Boolean upgrade) {

		String appName =packageName.substring(packageName.lastIndexOf('.') + 1);
		String appFolderPath = destPath.concat("/").concat(appName + "Client/src/app/account");
		String entityPath = FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER + "/account";
		generateFrontendAuthorizationComponents(appFolderPath, entityPath, authenticationInfo, root);
		if(!upgrade) {
			appFolderPath = destPath.concat("/").concat(appName + "Client/src/app/extended/account");
			entityPath = FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER + "/accountExtended";
			generateFrontendAuthorizationComponents(appFolderPath, entityPath, authenticationInfo, root);
		}

	}

	public void generateMiscComponents(String destPath, String packageName, AuthenticationInfo authenticationInfo, Map<String, Object> root, Boolean upgrade) {
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		
		String appName =packageName.substring(packageName.lastIndexOf('.') + 1);
		String appFolderPath = destPath.concat("/").concat(appName + "Client/src/app/");
		String entityPath = FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER + "/";
		
		if(authType.equals(AuthenticationType.OIDC)) {
			generateFrontendAuthorizationComponents(appFolderPath + "callback", entityPath + "callback", authenticationInfo, root);
			generateSilentRefreshFile(destPath.concat("/").concat(appName + "Client/src/assets/"));
		}
		generateFrontendAuthorizationComponents(appFolderPath + "core/login", entityPath + "login", authenticationInfo, root);
		if(!upgrade) {
			generateFrontendAuthorizationComponents(appFolderPath + "extended/core/login", entityPath + "loginExtended", authenticationInfo, root);
		}
		generateFrontendAuthorizationComponents(appFolderPath + "core", entityPath + "core", authenticationInfo, root);
	}

	public List<String> getAuthorizatonEntities(String destPath, String appName, AuthenticationInfo authenticationInfo)
	{
		String customUser = authenticationInfo.getAuthenticationTable();
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		Boolean userOnly = authenticationInfo.getUserOnly();
		List<String> authorizationEntities = new ArrayList<>();

		authorizationEntities.add("role");
		authorizationEntities.add("permission");
		authorizationEntities.add("rolepermission");

		if(authType.equals(AuthenticationType.DATABASE) || (!authType.equals(AuthenticationType.DATABASE) && userOnly) )
		{
			if(customUser == null) {
				authorizationEntities.add("user");
			}
			
			authorizationEntities.add(USER_PERMISSION);
			authorizationEntities.add(USER_ROLE);
		}

		return authorizationEntities;
	}

	public void generateFrontendAuthorizationComponents(String destination, String templatePath, AuthenticationInfo authenticationInfo, Map<String,Object> root) {
		List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(templatePath);
		filesList = codeGeneratorUtils.replaceFileNames(filesList, templatePath);
		String customUser = authenticationInfo.getAuthenticationTable();

		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String outputFileName = filePath.substring(0, filePath.lastIndexOf('.'));
			if(shouldExcludeFrontendTemplate(outputFileName, authenticationInfo)){		
				continue;
			}

			if(customUser != null && (outputFileName.toLowerCase().contains(USER_PERMISSION) || outputFileName.toLowerCase().contains(USER_ROLE)))
			{
				outputFileName = outputFileName.replace(USER.toLowerCase(), codeGeneratorUtils.camelCaseToKebabCase( customUser ));
			}

			templates.put(filePath, outputFileName);
		}

		if(customUser != null) { 
			root.put(MODULE_NAME, codeGeneratorUtils.camelCaseToKebabCase(customUser));
		}
		else {
			root.put(MODULE_NAME, USER.toLowerCase());
		}

		codeGeneratorUtils.generateFiles(templates, root, destination,templatePath);
	}

	public Boolean shouldExcludeFrontendTemplate(String outputFileName, AuthenticationInfo authenticationInfo ) {
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		Boolean userOnly = authenticationInfo.getUserOnly();

		Boolean isUserNewFile = outputFileName.contains("user-new");
		Boolean isRoleNewFile = outputFileName.startsWith("/role-new");

		Boolean excludeRoleNew = !authType.equals(AuthenticationType.DATABASE) && !userOnly && isRoleNewFile;
		Boolean excludeUserNew = !authType.equals(AuthenticationType.DATABASE) && isUserNewFile;

		return excludeRoleNew || excludeUserNew;
	}

	public void generateAppStartupRunner(Map<String, EntityDetails> details, String backEndRootFolder,Map<String, Object> root,Boolean email, Boolean scheduler,
			Boolean auditTrail, Boolean processManagement, Boolean reporting) {

		List<String> entitiesList = new ArrayList<>();
		for(Map.Entry<String,EntityDetails> entry : details.entrySet())
		{
			String key = entry.getKey();
			String name = key.substring(key.lastIndexOf('.') + 1);
			entitiesList.add(name);
		}

		List<String> authHelperEntities = codeGeneratorUtils.getAuthHelperEntitiesList(root.get(AUTHENTICATION_TABLE).toString());
		root.put(AUTH_HELPER_ENTITY_LIST, authHelperEntities);
		root.put(ENTITIES_LIST, entitiesList);
		root.put(EMAIL, email);
		root.put(SCHEDULER, scheduler);
		root.put(AUDIT_TRAIL, auditTrail);
		root.put(PROCESS_MANAGEMENT, processManagement);
		root.put(REPORTING_MODULE, reporting);

		Map<String, Object> template = new HashMap<>();
		template.put("AppStartupRunner.java.ftl", "AppStartupRunner.java");

		new File(backEndRootFolder).mkdirs();
		codeGeneratorUtils.generateFiles(template, root, backEndRootFolder,BACKEND_TEMPLATE_FOLDER);

	}

	public void generateSilentRefreshFile(String destination){

		Map<String, Object> template = new HashMap<>();
		template.put("silent-refresh.html.ftl", "silent-refresh.html");
		new File(destination).mkdirs();
		codeGeneratorUtils.generateFiles(template, null, destination, FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER);

	}
	
	private void generateFlowableFiles(String destPath, String appName) {
 		Map<String, Object> templates = new HashMap<>();
 
 		templates.put("cookie.service.ts.ftl", "cookie.service.ts");
 		codeGeneratorUtils.generateFiles(templates, null, destPath.concat("/core/"), FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER);
	 	}

}
