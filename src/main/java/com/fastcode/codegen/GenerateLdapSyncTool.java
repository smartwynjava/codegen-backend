package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.entitycodegen.AuthenticationType;
import com.fastcode.entitycodegen.EntityDetails;

@Component
public class GenerateLdapSyncTool {
	
	private static final String BACKEND_TEMPLATE_FOLDER = "/templates/backendTemplates/ldapimport";

	@Autowired
	private CodeGeneratorUtils generatorUtils;
	
	
	public void generateCode(String packageName, String destination, Map<String,EntityDetails> details, GenerationInfo info) {
		final String backendAppFolder = destination + "/src/main/java/" + packageName.replace(".", "/") + "/ldapimport";
		
		Map<String, Object> root = buildEntityInfo(packageName, details, info);
		generatorUtils.generateFiles(getTemplates(BACKEND_TEMPLATE_FOLDER), root, backendAppFolder, BACKEND_TEMPLATE_FOLDER);
     
	}

	public Map<String, Object> getTemplates(String path) {
		List<String> filesList = generatorUtils.readFilesFromDirectory(path);
		filesList = generatorUtils.replaceFileNames(filesList, path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			templates.put(filePath, filePath.substring(0, filePath.lastIndexOf('.')));
		}

		return templates;
	}
	public Map<String, Object> buildEntityInfo(String packageName,
			Map<String,EntityDetails> details, GenerationInfo info) {

		AuthenticationType authType = info.getAuthenticationInfo().getAuthenticationType();
		String customAuthTable = info.getAuthenticationInfo().getAuthenticationTable();
		Boolean userOnly = info.getAuthenticationInfo().getUserOnly();

		Map<String, Object> root = new HashMap<>();
		//String className = entityName.substring(entityName.lastIndexOf(".") + 1);
	
		root.put(SCHEMA, info.getSchema());
		root.put(PACKAGE_NAME, packageName.concat(".ldapimport"));
		root.put("Base" + PACKAGE_NAME, packageName);


		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(USER_ONLY, userOnly);
		root.put(AUTHENTICATION_TYPE, authType.getName());
		
		if(customAuthTable != null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, customAuthTable);
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			customAuthTable = USER;
		}	

		EntityDetails entityDetails = details.get(customAuthTable);

		if(entityDetails!=null)
		{
			root.put(CLASS_NAME,customAuthTable);
			root.put(ID_CLASS,customAuthTable.concat("Id"));
			root.put(COMPOSITE_KEY_CLASSES,entityDetails.getCompositeKeyClasses());
			root.put(FIELDS, entityDetails.getFieldsMap());
			root.put(AUTHENTICATION_FIELDS, entityDetails.getAuthenticationFieldsMap());
			root.put(PRIMARY_KEYS, entityDetails.getPrimaryKeys());
			root.put(RELATIONSHIP, entityDetails.getRelationsMap());
			root.put(DESCRIPTIVE_FIELD, entityDetails.getEntitiesDescriptiveFieldMap());
		}

		return root;
	}

}
