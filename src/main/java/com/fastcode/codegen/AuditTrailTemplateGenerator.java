package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.COMMONS;
import static com.fastcode.codegen.CodegenConstants.COMMON_MODULE_PACKAGE;
import static com.fastcode.codegen.CodegenConstants.HISTORY;
import static com.fastcode.codegen.CodegenConstants.IS_CUSTOM_USER;
import static com.fastcode.codegen.CodegenConstants.MAIN_JAVA_PATH;
import static com.fastcode.codegen.CodegenConstants.MODULE_NAME;
import static com.fastcode.codegen.CodegenConstants.PACKAGE_NAME;
import static com.fastcode.codegen.CodegenConstants.RESOURCES_PATH;
import static com.fastcode.codegen.CodegenConstants.SCHEMA;
import static com.fastcode.codegen.CodegenConstants.AUDIT_TRAIL;
import static com.fastcode.codegen.CodegenConstants.AUTHENTICATION_TABLE;
import static com.fastcode.codegen.CodegenConstants.USER;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.commons.logging.LoggingHelper;

@Component
public class AuditTrailTemplateGenerator {

	static final String BACKEND_AUDIT_TRAIL_TEMPLATE_FOLDER = "/templates/backendTemplates/auditTrail";
	static final String FRONTEND_AUDIT_TRAIL_TEMPLATE_FOLDER = "/templates/frontendApiHistory";
	
	@Autowired
	FolderContentReader folderContentReader;
	
	@Autowired
	CodeGeneratorUtils codeGeneratorUtils;
	
	@Autowired
	LoggingHelper logHelper;
	
	public void generateAuditTrailClasses(String destination, String clientSubfolder,String packageName, GenerationInfo info) {
	
		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/addons/audittrail";
		Map<String, Object> root = new HashMap<>();
		String authenticationTable = info.getAuthenticationInfo().getAuthenticationTable();

		root.put(PACKAGE_NAME, packageName.concat(".addons.audittrail"));

		root.put(AUTHENTICATION_TABLE, authenticationTable != null? authenticationTable: USER);
		root.put(IS_CUSTOM_USER,  authenticationTable != null? true: false);
		root.put(HISTORY, info.getEntityHistory());
		root.put(MODULE_NAME, authenticationTable != null? codeGeneratorUtils.camelCaseToKebabCase(authenticationTable): USER.toLowerCase());
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(SCHEMA, info.getSchema());
		root.put(AUDIT_TRAIL, true);
		if(info.getGenerationType().equalsIgnoreCase("all"))
		{
		String frontendDestination = info.getDestinationPath() + "/" + info.getName() + "/"+ clientSubfolder + "/src/app/admin";
		codeGeneratorUtils.generateFiles(getTemplates(FRONTEND_AUDIT_TRAIL_TEMPLATE_FOLDER), root, frontendDestination ,FRONTEND_AUDIT_TRAIL_TEMPLATE_FOLDER);
		}
		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_AUDIT_TRAIL_TEMPLATE_FOLDER), root, backendAppFolder,BACKEND_AUDIT_TRAIL_TEMPLATE_FOLDER);
		
	}
	
	private Map<String, Object> getTemplates(String path) {
		List<String> filesList = folderContentReader.getFilesFromFolder(path);
		Map<String, Object> templates = new HashMap<>();
		
		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + path,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + path,"");
			templates.put(p, p.substring(0, p.lastIndexOf('.')));
			
		}
		
		return templates;
	}
}
