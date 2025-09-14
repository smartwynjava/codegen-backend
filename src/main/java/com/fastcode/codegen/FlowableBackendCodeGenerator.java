 package com.fastcode.codegen;
 
 import static com.fastcode.codegen.CodegenConstants.*;
 import java.io.File;
 import java.util.HashMap;
 import java.util.Map;
 
 import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.CodegenApplication;
 import com.fastcode.entitycodegen.AuthenticationType;
 import com.fastcode.entitycodegen.EntityDetails;
 import com.fastcode.entitycodegen.FieldDetails;
 import freemarker.cache.ClassTemplateLoader;
 import freemarker.cache.MultiTemplateLoader;
 import freemarker.cache.TemplateLoader;
 import freemarker.template.Configuration;
 
 @Component
 public class FlowableBackendCodeGenerator {
 	static Configuration cfg = new Configuration(Configuration.VERSION_2_3_28);
 	static final String FLOWABLE_BACKEND_TEMPLATE_FOLDER = "/templates/backendTemplates/processmanagementTemplates";
 
 	@Autowired
 	CodeGeneratorUtils codeGeneratorUtils;
 
 	public void generateFlowableClasses(String destination, String packageName, AuthenticationType authenticationType, String authenticationTable,String schemaName, Map<String, EntityDetails> details, Boolean history) {
 		ClassTemplateLoader ctl = new ClassTemplateLoader(CodegenApplication.class, FLOWABLE_BACKEND_TEMPLATE_FOLDER + "/");
 		TemplateLoader[] templateLoadersArray = new TemplateLoader[] { ctl};
 		MultiTemplateLoader mtl = new MultiTemplateLoader(templateLoadersArray);
 		cfg.setDefaultEncoding("UTF-8");
 		cfg.setInterpolationSyntax(Configuration.SQUARE_BRACKET_INTERPOLATION_SYNTAX);
 		cfg.setTemplateLoader(mtl);
 
 		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/");
 
 		Map<String, Object> root = new HashMap<>();
 		root.put(PACKAGE_NAME, packageName);
 		root.put(COMMON_MODULE_PACKAGE , packageName.concat(COMMONS));
 		root.put(AUTHENTICATION_TYPE, authenticationType.getName());
 		root.put(HISTORY, history);
 		root.put(SCHEMA_NAME, schemaName);
 		if(authenticationTable !=null) {
 			root.put(AUTHENTICATION_TABLE, authenticationTable);
 			root.put(AUTHENTICATION_FIELDS, getCustomUserAuthFieldsMap(details, authenticationTable));
 			root.put(USER_INPUT,"true");
 		}
 		else
 		{
 			root.put(USER_INPUT,null);
 			root.put(AUTHENTICATION_TABLE, "User");
 		}
 		
 		EntityDetails entityDetails = details.get(authenticationTable);
 
 		if(entityDetails!=null)
 		{
 			root.put(CLASS_NAME,authenticationTable);
 			root.put(COMPOSITE_KEY_CLASSES,entityDetails.getCompositeKeyClasses());
 			root.put(FIELDS, entityDetails.getFieldsMap());
 			root.put(AUTHENTICATION_FIELDS, entityDetails.getAuthenticationFieldsMap());
 			root.put(DESCRIPTIVE_FIELD, entityDetails.getEntitiesDescriptiveFieldMap());
 			root.put(PRIMARY_KEYS, entityDetails.getPrimaryKeys());
 		}
 		generateFlowableFiles(root, backendAppFolder, authenticationType);
 	}
 
 	private void generateFlowableFiles(Map<String, Object> root, String destPath, AuthenticationType authenticationType) {
 		String destFolderBackend;
 		destFolderBackend = destPath + "/application/processmanagement";
 		new File(destFolderBackend).mkdirs();
 		codeGeneratorUtils.generateFiles(getFlowableApplicationTemplates(authenticationType), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 		destFolderBackend = destPath + "/domain";
 		new File(destFolderBackend).mkdirs();
 		codeGeneratorUtils.generateFiles(getFlowableCustomSchemaTemplates(), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 		destFolderBackend = destPath + "/domain/processmanagement/tokens";
 		new File(destFolderBackend).mkdirs();
 		codeGeneratorUtils.generateFiles(getFlowableDomainTokensTemplates(), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 		if(!authenticationType.equals(AuthenticationType.NONE)) {
 			destFolderBackend = destPath + "/domain/processmanagement/users";
 			new File(destFolderBackend).mkdirs();
 			codeGeneratorUtils.generateFiles(getFlowableDomainUsersTemplates(), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 			destFolderBackend = destPath + "/domain/processmanagement/groups";
 			new File(destFolderBackend).mkdirs();
 			codeGeneratorUtils.generateFiles(getFlowableDomainGroupsTemplates(), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 			destFolderBackend = destPath + "/domain/processmanagement/privileges";
 			new File(destFolderBackend).mkdirs();
 			codeGeneratorUtils.generateFiles(getFlowableDomainPrivilegesTemplates(), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 			destFolderBackend = destPath + "/domain/processmanagement/privilegemappings";
 			new File(destFolderBackend).mkdirs();
 			codeGeneratorUtils.generateFiles(getFlowableDomainPrivilegeMappingsTemplates(), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 			destFolderBackend = destPath + "/domain/processmanagement/memberships";
 			new File(destFolderBackend).mkdirs();
 			codeGeneratorUtils.generateFiles(getFlowableDomainMembershipsTemplates(), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 		}
 		destFolderBackend = destPath + "/domain/irepository";
 		new File(destFolderBackend).mkdirs();
 		codeGeneratorUtils.generateFiles(getFlowableRepositoryTemplates(authenticationType), root, destFolderBackend,FLOWABLE_BACKEND_TEMPLATE_FOLDER);
 
 	}
 
 	private static Map<String, Object> getFlowableApplicationTemplates(AuthenticationType authenticationType) {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("FlowableIdentityService.java.ftl", "FlowableIdentityService.java");
 		if(!authenticationType.equals(AuthenticationType.NONE)) {
 			flowableBackendTemplate.put("ActIdUserMapper.java.ftl", "ActIdUserMapper.java");
 			flowableBackendTemplate.put("ActIdGroupMapper.java.ftl", "ActIdGroupMapper.java");
 		}
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableDomainUsersTemplates() {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("users/ActIdUserEntity.java.ftl", "ActIdUserEntity.java");
 		flowableBackendTemplate.put("users/ActIdUserManager.java.ftl", "ActIdUserManager.java");
 		//   flowableBackendTemplate.put("users/ActIdUserManagerTest.java.ftl", "ActIdUserManagerTest.java");
 		flowableBackendTemplate.put("users/IActIdUserManager.java.ftl", "IActIdUserManager.java");
 
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableDomainTokensTemplates() {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("tokens/ActIdTokenEntity.java.ftl", "ActIdTokenEntity.java");
 		flowableBackendTemplate.put("tokens/ActIdTokenManager.java.ftl", "ActIdTokenManager.java");
 		//     flowableBackendTemplate.put("tokens/ActIdTokenManagerTest.java.ftl", "ActIdTokenManagerTest.java");
 		flowableBackendTemplate.put("tokens/IActIdTokenManager.java.ftl", "IActIdTokenManager.java");
 
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableDomainPrivilegesTemplates() {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("privileges/ActIdPrivEntity.java.ftl", "ActIdPrivEntity.java");
 		flowableBackendTemplate.put("privileges/ActIdPrivManager.java.ftl", "ActIdPrivManager.java");
 		//    flowableBackendTemplate.put("privileges/ActIdPrivManagerTest.java.ftl", "ActIdPrivManagerTest.java");
 		flowableBackendTemplate.put("privileges/IActIdPrivManager.java.ftl", "IActIdPrivManager.java");
 
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableDomainPrivilegeMappingsTemplates() {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("privilegemappings/ActIdPrivMappingEntity.java.ftl", "ActIdPrivMappingEntity.java");
 		flowableBackendTemplate.put("privilegemappings/ActIdPrivMappingManager.java.ftl", "ActIdPrivMappingManager.java");
 		//    flowableBackendTemplate.put("privilegemappings/ActIdPrivMappingManagerTest.java.ftl", "ActIdPrivMappingManagerTest.java");
 		flowableBackendTemplate.put("privilegemappings/IActIdPrivMappingManager.java.ftl", "IActIdPrivMappingManager.java");
 
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableDomainMembershipsTemplates() {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("memberships/ActIdMembershipEntity.java.ftl", "ActIdMembershipEntity.java");
 		flowableBackendTemplate.put("memberships/ActIdMembershipManager.java.ftl", "ActIdMembershipManager.java");
 		//   flowableBackendTemplate.put("memberships/ActIdMembershipManagerTest.java.ftl", "ActIdMembershipManagerTest.java");
 		flowableBackendTemplate.put("memberships/IActIdMembershipManager.java.ftl", "IActIdMembershipManager.java");
 		flowableBackendTemplate.put("memberships/MembershipId.java.ftl", "MembershipId.java");
 
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableDomainGroupsTemplates() {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("groups/ActIdGroupEntity.java.ftl", "ActIdGroupEntity.java");
 		flowableBackendTemplate.put("groups/ActIdGroupManager.java.ftl", "ActIdGroupManager.java");
 		//    flowableBackendTemplate.put("groups/ActIdGroupManagerTest.java.ftl", "ActIdGroupManagerTest.java");
 		flowableBackendTemplate.put("groups/IActIdGroupManager.java.ftl", "IActIdGroupManager.java");
 
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableRepositoryTemplates(AuthenticationType authenticationType) {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("tokens/IActIdTokenRepository.java.ftl", "IActIdTokenRepository.java");
 		if(!authenticationType.equals(AuthenticationType.NONE)) {
 			flowableBackendTemplate.put("users/IActIdUserRepository.java.ftl", "IActIdUserRepository.java");
 			flowableBackendTemplate.put("groups/IActIdGroupRepository.java.ftl", "IActIdGroupRepository.java");
 			flowableBackendTemplate.put("privileges/IActIdPrivRepository.java.ftl", "IActIdPrivRepository.java");
 			flowableBackendTemplate.put("privilegemappings/IActIdPrivMappingRepository.java.ftl", "IActIdPrivMappingRepository.java");
 			flowableBackendTemplate.put("memberships/IActIdMembershipRepository.java.ftl", "IActIdMembershipRepository.java");
 		}
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, Object> getFlowableCustomSchemaTemplates() {
 		Map<String, Object> flowableBackendTemplate = new HashMap<>();
 
 		flowableBackendTemplate.put("CustomSchemaFilter.java.ftl", "CustomSchemaFilter.java");
 		flowableBackendTemplate.put("CustomSchemaFilterProvider.java.ftl", "CustomSchemaFilterProvider.java");
 
 		return flowableBackendTemplate;
 	}
 
 	private static Map<String, FieldDetails> getCustomUserAuthFieldsMap(Map<String, EntityDetails> details, String authenticationTable) {
 
 		for(Map.Entry<String, EntityDetails> entityDetail: details.entrySet()) {
 			if(entityDetail.getKey().equalsIgnoreCase(authenticationTable)) {
 				return entityDetail.getValue().getAuthenticationFieldsMap();
 			}
 		}
 
 		return null;
 	}
	 
 }
