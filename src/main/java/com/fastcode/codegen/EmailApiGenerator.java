package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.AUTHENTICATION_TYPE;
import static com.fastcode.codegen.CodegenConstants.COMMONS;
import static com.fastcode.codegen.CodegenConstants.COMMON_MODULE_PACKAGE;
import static com.fastcode.codegen.CodegenConstants.DB_NAME;
import static com.fastcode.codegen.CodegenConstants.DOCMGMT_PACKAGE_NAME;
import static com.fastcode.codegen.CodegenConstants.EMAIL;
import static com.fastcode.codegen.CodegenConstants.EMAIL_API;
import static com.fastcode.codegen.CodegenConstants.ENTITY_PACKAGE;
import static com.fastcode.codegen.CodegenConstants.GROUPID;
import static com.fastcode.codegen.CodegenConstants.HISTORY;
import static com.fastcode.codegen.CodegenConstants.MAIN_JAVA_PATH;
import static com.fastcode.codegen.CodegenConstants.PACKAGE_NAME;
import static com.fastcode.codegen.CodegenConstants.REGISTRATION_MODULE;
import static com.fastcode.codegen.CodegenConstants.RESOURCES_PATH;
import static com.fastcode.codegen.CodegenConstants.SCHEMA;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;

@Component
public class EmailApiGenerator {
	
	static final String BACKEND_EMAIL_API_FOLDER = "/templates/backendTemplates/emailTemplates/emailapi";
	
	@Autowired
	private FolderContentReader folderContentReader;
	
	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;
	
	
	public void generateEmailApiClasses(String destination, String packageName, GenerationInfo info) {
	
		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/addons/emailapi";
		
		Map<String, Object> root = new HashMap<>();
		
		root.put(EMAIL, info.getEmailTemplateBuilder());
		root.put(REGISTRATION_MODULE, info.getRegistration());
		root.put(PACKAGE_NAME, packageName.concat(".addons.emailapi"));

		root.put("EmailBuilderPackageName", packageName.concat(".addons.emailbuilder"));
		root.put(ENTITY_PACKAGE, packageName);
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(DOCMGMT_PACKAGE_NAME, packageName.concat(".addons.docmgmt"));
		root.put(EMAIL_API, info.getEmailApi());
		root.put(DB_NAME, info.getDatasourceType());
		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType());
		
		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_EMAIL_API_FOLDER, info.getEntityHistory()), root, backendAppFolder,BACKEND_EMAIL_API_FOLDER);
		}
	
	private Map<String, Object> getTemplates(String path, Boolean history) {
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
