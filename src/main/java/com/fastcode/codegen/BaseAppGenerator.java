package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;

import java.io.File;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.io.FileUtils;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

@Component
public class BaseAppGenerator {

	private static final String BACKEND_TEMPLATE_FOLDER = "/templates/backendTemplates/backendBaseProject";
	
	@Autowired
	private CodeGeneratorUtils generatorUtils;

	public void generateBaseAppClasses(String destination, String groupId, String artifactId, String description) {

		final String backendAppFolder = destination + "/" + artifactId ;//+ "/src/main/java/" + packageName.replace(".", "/") + "/commons";
	
		Map<String, Object> root = new HashMap<>();
		root.put(PACKAGE_NAME, groupId + "." + artifactId);
		root.put(APP_NAME, StringUtils.capitalize(artifactId.toLowerCase()));
		root.put(ARTIFACTID, artifactId);
		root.put(GROUPID, groupId);
		root.put(APP_DESCRIPTION, description);
	
		
		try {
			FileUtils.copyFile(new File("src/main/resources/templates/backendTemplates/mvnJar/maven-wrapper.jar"), new File(backendAppFolder + "/.mvn/wrapper/maven-wrapper.jar"));
		} catch (IOException e) {
			e.printStackTrace();
		}
		
		generatorUtils.generateFiles(getTemplates(BACKEND_TEMPLATE_FOLDER, groupId.replace(".", "/"), artifactId), root, backendAppFolder, BACKEND_TEMPLATE_FOLDER);
       
	}

	public Map<String, Object> getTemplates(String path, String packageName, String appName) {
		List<String> filesList = generatorUtils.readFilesFromDirectory(path);
		filesList = generatorUtils.replaceFileNames(filesList, path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			if(filePath.contains("MainApplicationTests")) {
			    templates.put(filePath,  filePath.substring(0, filePath.lastIndexOf('/')) + "/" + packageName + "/" + appName + "/" + StringUtils.capitalize(appName) + "ApplicationTests.java");
			}
			else if(filePath.contains("MainApplication")) {
			    templates.put(filePath, filePath.substring(0, filePath.lastIndexOf('/')) + "/" + packageName + "/" + appName + "/" + StringUtils.capitalize(appName) + "Application.java");
			}
			else
				templates.put(filePath, filePath.substring(0, filePath.lastIndexOf('.')));
		}

		return templates;
	}
}
