package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.commons.logging.LoggingHelper;

@Component
public class EncryptionTemplateGenerator {
	
	static final String BACKEND_ENCRYPTION_TEMPLATE_FOLDER = "/templates/backendTemplates/encryption";
	
	@Autowired
	FolderContentReader folderContentReader;
	
	@Autowired
	CodeGeneratorUtils codeGeneratorUtils;
	
	@Autowired
	LoggingHelper logHelper;
	
	public void generateEncryptionClasses(String destination, String clientSubfolder,String packageName, GenerationInfo info) {
	
		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/addons/encryption";
		Map<String, Object> root = new HashMap<>();
		root.put(PACKAGE_NAME, packageName.concat(".addons.encryption"));
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(ENCRYPTION, true);

		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_ENCRYPTION_TEMPLATE_FOLDER), root, backendAppFolder,BACKEND_ENCRYPTION_TEMPLATE_FOLDER);
		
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
