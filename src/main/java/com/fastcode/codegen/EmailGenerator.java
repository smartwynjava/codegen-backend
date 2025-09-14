package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.AUTHENTICATION_TYPE;
import static com.fastcode.codegen.CodegenConstants.COMMONS;
import static com.fastcode.codegen.CodegenConstants.COMMON_MODULE_PACKAGE;
import static com.fastcode.codegen.CodegenConstants.DB_NAME;
import static com.fastcode.codegen.CodegenConstants.DOCMGMT_PACKAGE_NAME;
import static com.fastcode.codegen.CodegenConstants.EMAIL;
import static com.fastcode.codegen.CodegenConstants.EMAIL_API;
import static com.fastcode.codegen.CodegenConstants.ENTITY_PACKAGE;
import static com.fastcode.codegen.CodegenConstants.MAIN_JAVA_PATH;
import static com.fastcode.codegen.CodegenConstants.PACKAGE_NAME;
import static com.fastcode.codegen.CodegenConstants.REGISTRATION_MODULE;
import static com.fastcode.codegen.CodegenConstants.RESOURCES_PATH;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;

@Component
public class EmailGenerator {
	
static final String BACKEND_EMAIL_FOLDER = "/templates/backendTemplates/emailTemplates/email";
	
	@Autowired
	private FolderContentReader folderContentReader;
	
	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;
	
	
	public void generateEmailClasses(String destination, String packageName, GenerationInfo info) {
	
		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/addons/email";
		
		Map<String, Object> root = new HashMap<>();
		
		root.put(EMAIL, false);
		root.put(REGISTRATION_MODULE, info.getRegistration());
		root.put(PACKAGE_NAME, packageName.concat(".addons.email"));
		root.put(ENTITY_PACKAGE, packageName);
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(EMAIL_API, info.getEmailApi());
		root.put(DB_NAME, info.getDatasourceType());
		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType());
		
		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_EMAIL_FOLDER, info.getEntityHistory()), root, backendAppFolder,BACKEND_EMAIL_FOLDER);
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
