package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;
import java.io.File;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.entitycodegen.EntityGeneratorUtils;
import freemarker.template.Configuration;

@Component
@SuppressWarnings("unchecked")
public class SchedulerModuleTemplateGenerator {

	static Configuration cfg = new Configuration(Configuration.VERSION_2_3_28);
	static final String BACKEND_TEMPLATE_FOLDER = "/templates/backendTemplates/SchedulerModuleTemplates/scheduler";
	static final String FRONTEND_SCHEDULER_TEMPLATE_FOLDER = "/templates/frontendSchedulerTemplates";

	@Autowired
	FolderContentReader folderContentReader;

	@Autowired
	EntityGeneratorUtils entityGeneratorUtils;

	public void generateSchedulerModuleClasses(String destination,String clientSubfolder, String packageName,
			GenerationInfo info) {

		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/");
		Map<String, Object> root = new HashMap<>();
		root.put("MainPackage", packageName);
		root.put(PACKAGE_NAME, packageName.concat(".addons.scheduler"));
		root.put(ENTITY_PACKAGE, packageName);
		root.put(HISTORY, info.getEntityHistory());
		root.put("MainClass", StringUtils.capitalize(info.getArtifactId().toLowerCase()) + "Application");
		root.put(COMMON_MODULE_PACKAGE , packageName.concat(COMMONS));
		if(info.getDatasourceType().equalsIgnoreCase("mysql")) {
			root.put(SCHEMA, info.getDatabaseName());
		}
		else {
			root.put(SCHEMA, info.getSchema());
		}
		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType().getName());

		if(info.getGenerationType().equalsIgnoreCase("all"))
		{
			Map<String, Object> frontendTemplates = getFrontendTemplates();
			new CodeGeneratorUtils().generateFiles(frontendTemplates,root, info.getDestinationPath() + "/" + info.getName() + "/"+ clientSubfolder + "/src/app/scheduler",FRONTEND_SCHEDULER_TEMPLATE_FOLDER);
		}
		new CodeGeneratorUtils().generateFiles(getTemplates(info.getEntityHistory()), root, backendAppFolder.concat("/addons/scheduler"),BACKEND_TEMPLATE_FOLDER);

		Map<String,Object> propertyInfo = getInfoForQuartzPropertiesFile(info);
		generateQuartzPropertiesAndSchemaScript(propertyInfo, destination + RESOURCES_PATH);
	}

	private Map<String, Object> getFrontendTemplates() {
		List<String> filesList = folderContentReader.getFilesFromFolder(FRONTEND_SCHEDULER_TEMPLATE_FOLDER);
		Map<String, Object> frontendTemplates = new HashMap<>();

		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + FRONTEND_SCHEDULER_TEMPLATE_FOLDER,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + FRONTEND_SCHEDULER_TEMPLATE_FOLDER,"");
			if(!p.contains(".spec.ts")) {
				frontendTemplates.put(p, p.substring(0, p.lastIndexOf('.')));
			}
		}

		return frontendTemplates;
	}

	private Map<String, Object> getTemplates(Boolean history){
		List<String> filesList = folderContentReader.getFilesFromFolder(BACKEND_TEMPLATE_FOLDER);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + BACKEND_TEMPLATE_FOLDER,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + BACKEND_TEMPLATE_FOLDER,"");
			if(!p.contains("quartz.properties.ftl") && !p.contains("mysql_quartz_schema.sql.ftl")
					&& !p.contains("sqlserver_quartz_schema.sql.ftl"))
				templates.put(p, p.substring(0, p.lastIndexOf('.')));

		}

		return templates;
	}

	private Map<String,Object> getInfoForQuartzPropertiesFile(GenerationInfo info) {
		Map<String,Object> propertyInfo = new HashMap<String,Object>();

		propertyInfo.put(CONNECTION_STRING_INFO, entityGeneratorUtils.parseConnectionString(info));
		propertyInfo.put(SCHEMA, info.getSchema());

		return propertyInfo;
	}

	private static void generateQuartzPropertiesAndSchemaScript(Map<String, Object> root, String destPath)
	{
		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("quartz.properties.ftl", "quartz.properties");

		Map<String, String> connectionInfo = (Map<String, String>) root.get(CONNECTION_STRING_INFO);
		if(connectionInfo.get("database").equals("mysql")) {
			backEndTemplate.put("mysql_quartz_schema.sql.ftl", "mysql_quartz_schema.sql");
		}
		else if(connectionInfo.get("database").equals("sqlserver")) {
			backEndTemplate.put("sqlserver_quartz_schema.sql.ftl", "sqlserver_quartz_schema.sql");
		}
		new File(destPath).mkdirs();
		new CodeGeneratorUtils().generateFiles(backEndTemplate, root, destPath,BACKEND_TEMPLATE_FOLDER);
	}

}
