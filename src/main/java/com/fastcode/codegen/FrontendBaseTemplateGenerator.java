package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;
import java.io.File;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.net.JarURLConnection;
import java.net.URISyntaxException;
import java.net.URL;
import java.net.URLConnection;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.jboss.vfs.VFS;
import org.jboss.vfs.VirtualFile;

import org.apache.commons.io.FileUtils;
import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.entitycodegen.AuthenticationInfo;
import com.fastcode.entitycodegen.AuthenticationType;
import com.fastcode.entitycodegen.EntityDetails;
import com.fastcode.entitycodegen.EntityGeneratorUtils;

@Component
public class FrontendBaseTemplateGenerator {

	private static final String VFS_PROTOCOL = "vfs";

	private static final String FRONTEND_BASE_TEMPLATE_FOLDER = "/templates/frontendBaseTemplate";
	private static final String FRONTEND_BASE_EXTENDED_TEMPLATE_FOLDER = "/templates/frontendBaseExtended";
	private static final String FRONTEND_ASSETS = "/src/main/resources/frontend_static/assets/";
	private static final String FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER = "/templates/frontendAuthorization";

	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;

	@Autowired
	private CommandUtils commandUtils;

	@Autowired
	private JSONUtils jsonUtils; 

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private FolderContentReader contentReader;
	
	@Autowired 
	private Environment env;

	public void generate(GenerationInfo info, Map<String, EntityDetails> entityDetails) {
		String destination = info.getDestinationPath().concat("/" + info.getName());

		String clientSubFolder = info.getArtifactId() + "Client";
//		entityGeneratorUtils.deleteDirectory(destination + "/" + clientSubFolder);
		String command = "ng new " + clientSubFolder + " --skipInstall=true";
		commandUtils.runProcess(command, destination);
		editAngularJsonFile(info, clientSubFolder);
		editTsConfigJsonFile(destination + "/" + clientSubFolder + "/tsconfig.json");
		List<String> entitiesList = new ArrayList<>();

		if(!(info.getExcludeEntitiesForFrontendComponent() == null || info.getExcludeEntitiesForFrontendComponent().isEmpty()) )
		{
			for(String str : entityDetails.keySet().stream().collect(Collectors.toList()))
			{                
				if((info.getExcludeEntitiesForBackend() !=null && !info.getExcludeEntitiesForBackend().contains(str)) && !info.getExcludeEntitiesForFrontendComponent().contains(str))
				{
					entitiesList.add(str);
				}
			}
		}
		else
			entitiesList=entityDetails.keySet().stream().collect(Collectors.toList());

		Map<String, Object> root = buildRootMap(info, entitiesList);

		codeGeneratorUtils.generateFiles(getTemplates(FRONTEND_BASE_TEMPLATE_FOLDER, info),root, destination + "/"+ clientSubFolder,FRONTEND_BASE_TEMPLATE_FOLDER);
		if(!info.getUpgrade()) {
			codeGeneratorUtils.generateFiles(getTemplates(FRONTEND_BASE_EXTENDED_TEMPLATE_FOLDER, info),root, destination + "/"+ clientSubFolder,FRONTEND_BASE_EXTENDED_TEMPLATE_FOLDER);
		}
		copyResources(destination + "/"+ clientSubFolder + "/src/assets");
		if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
			generateAdminModule(destination + "/"+ clientSubFolder, root, info.getAuthenticationInfo(), info.getUpgrade());
		}
	}

	public Map<String, Object> buildRootMap(GenerationInfo info, List<String> entityList)
	{
		AuthenticationInfo authenticationInfo = info.getAuthenticationInfo();
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		String customTable = authenticationInfo.getAuthenticationTable();
		Boolean userOnly = authenticationInfo.getUserOnly();

		Map<String, Object> root = new HashMap<>();
		root.put(APP_NAME, info.getArtifactId());
		root.put(ENTITY_NAMES, getEntityNamesList(entityList, authenticationInfo));
		root.put(AUTH_ENTITY_LIST, getAuthEntitiesNamesList(authenticationInfo));
		root.put(ENTITY_LIST, entityList);
		root.put(AUTHENTICATION_TYPE, authType.getName());
		root.put(USER_ONLY, userOnly);
		root.put(EXCLUDE_ROLE_NEW, !authType.equals(AuthenticationType.DATABASE) && !userOnly);
		root.put(DOCUMENT_API, info.getDocumentApi());
		root.put(EXCLUDE_USER_NEW, !authType.equals(AuthenticationType.DATABASE));
		root.put(PROCESS_MANAGEMENT, info.getProcessManagement());
		root.put(PROCESS_ADMIN_APP, info.getProcessAdminApp());
		root.put(SCHEDULER_MODULE, info.getScheduler());
		root.put(REPORTING_MODULE, info.getReporting());
		root.put(EMAIL_MODULE, info.getEmailTemplateBuilder());
		root.put(HISTORY, info.getEntityHistory());
        root.put(AUDIT_TRAIL, info.getAuditTrail());
        root.put(REGISTRATION_MODULE, info.getRegistration());
        root.put(INTERNATIONALIZATION, info.getInternationalization());
        root.put(UPGRADE, info.getUpgrade());
        root.put(INCLUDE_SHARING, Boolean.parseBoolean(env.getProperty("fastCode.reporting.includeSharing").toString()));
		if(customTable!=null) {
			root.put(USER_INPUT, "true");
			root.put(AUTHENTICATION_TABLE, customTable);
			root.put(AUTHENTICATION_TABLE_MODULE_NAME, codeGeneratorUtils.camelCaseToKebabCase(customTable));
		}
		else {
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			root.put(AUTHENTICATION_TABLE_MODULE_NAME, codeGeneratorUtils.camelCaseToKebabCase(USER));
		}
		
		if(customTable == null) {
			customTable = USER;	
		}
		List<String> authEntities = codeGeneratorUtils.getAuthEntitiesList(customTable, info.getAuthenticationInfo().getAuthenticationType(), info.getAuthenticationInfo().getUserOnly());
		List<String> authHelperEntities = codeGeneratorUtils.getAuthHelperEntitiesList(customTable);

		root.put(AUTH_ENTITY_LIST, authEntities);
		root.put(AUTH_HELPER_ENTITY_LIST, authHelperEntities);
		
		return root;
	}

	public Map<String, String> getEntityNamesList(List<String> entityList, AuthenticationInfo authenticationInfo){

		String customUser = authenticationInfo.getAuthenticationTable();
		AuthenticationType authType = authenticationInfo.getAuthenticationType();

		Map<String, String> entityNamesList = new HashMap<String, String>();
		for(String entity: entityList) {
			String className = entity.substring(entity.lastIndexOf('.') + 1);
			//			if(!className.equalsIgnoreCase(customUser)) {
			entityNamesList.put(codeGeneratorUtils.camelCaseToKebabCase(className), className);
			//			}
		}

		//		if(!authType.equals(AuthenticationType.NONE)) {  
		//			List<String> authEntitiesList = getAuthEntitiesNamesList(authenticationInfo);
		//			for(String authEntity: authEntitiesList) {
		//				entityNamesList.put(codeGeneratorUtils.camelCaseToKebabCase(authEntity), authEntity);
		//			}
		//		} 


		return entityNamesList;
	}

	public List<String> getAuthEntitiesNamesList(AuthenticationInfo authenticationInfo){
		List<String> entityNamesList = new ArrayList<String>();

		String customUser = authenticationInfo.getAuthenticationTable();
		AuthenticationType authType = authenticationInfo.getAuthenticationType();
		Boolean userOnly = authenticationInfo.getUserOnly();

		if(!authType.equals(AuthenticationType.NONE)) {
			entityNamesList.add("Role");
			entityNamesList.add("Permission");
			entityNamesList.add("Rolepermission");
			if(customUser != null) {
				entityNamesList.add(customUser);
			}

			if(!authType.equals(AuthenticationType.NONE) )
			{
				if(customUser == null) {
					entityNamesList.add("User");
					entityNamesList.add("Userpermission");
					if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
					entityNamesList.add("Userrole");
					}
				} else {
					entityNamesList.add(customUser + "permission");
					if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
					entityNamesList.add(customUser + "role");
					}
				}
			}
		}


		return entityNamesList;
	}



	public void generateAdminModule(String destPath, Map<String, Object> root, AuthenticationInfo authenticationInfo, Boolean upgrade) {

		String appFolderPath = destPath.concat("/").concat("/src/app/admin");
		String templatePath = FRONTEND_AUTHORIZATION_TEMPLATE_FOLDER + "/admin";

		Map<String, String> entityNamesList = new HashMap<String, String>();
		List<String> authEntitiesList = getAuthEntitiesNamesList(authenticationInfo);
		for(String authEntity: authEntitiesList) {
//			if(!authEntity.equalsIgnoreCase(authenticationInfo.getAuthenticationTable())) {
			entityNamesList.put(codeGeneratorUtils.camelCaseToKebabCase(authEntity), authEntity);
//			}
		}
		root.put(AUTH_ENTITY_LIST, entityNamesList);
		root.put(EXTENDED, false);

		Map<String, Object> templates = new HashMap<>();
		templates.put("/admin.module.ts.ftl", "admin.module.ts");
		templates.put("/admin.routing.ts.ftl", "admin.routing.ts");

		codeGeneratorUtils.generateFiles(templates, root, appFolderPath, templatePath);
		if(!upgrade) {
			appFolderPath = destPath.concat("/").concat("/src/app/extended/admin");
			root.put(EXTENDED, true);
			codeGeneratorUtils.generateFiles(templates, root, appFolderPath, templatePath);
		}

	}


	public Map<String, Object> getTemplates(String path, GenerationInfo info) {   
		List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(path);
		filesList = codeGeneratorUtils.replaceFileNames(filesList, path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			if(shouldIncludeTestFiles(info, filePath)) {
				templates.put(filePath, filePath.substring(0, filePath.lastIndexOf('.')));
			}
		}

		return templates;
	}

	public Boolean shouldIncludeTestFiles(GenerationInfo info, String filePath) {
		if(!info.getTestCases() && (filePath.contains(".spec") || filePath.contains("/src/testing/"))) {
			return false;
		}
		return true;
	}

	public void editAngularJsonFile(GenerationInfo info, String clientSubFolder) {

		try {
			String path = info.getDestinationPath() +"/"+ info.getName() + "/" + clientSubFolder + "/angular.json";
			JSONObject jsonObject = (JSONObject) jsonUtils.readJsonFile(path);

			JSONObject projects = (JSONObject) jsonObject.get("projects");
			JSONObject project = (JSONObject) projects.get(clientSubFolder);
			JSONObject architect = (JSONObject) project.get("architect");

//			JSONObject serve = (JSONObject) architect.get("serve");
//			JSONObject serveOptions = (JSONObject) serve.get("options");
//			serveOptions.put("proxyConfig", "proxy.conf.json");

			JSONObject build = (JSONObject) architect.get("build");
			JSONObject options = (JSONObject) build.get("options");
			JSONArray styles = (JSONArray) options.get("styles");
			JSONArray assets = (JSONArray) options.get("assets");
			styles.clear();
			styles.add("src/styles/styles.scss");
			styles.add("node_modules/swagger-ui/dist/swagger-ui.css");

			if(info.getProcessAdminApp()){
				assets.add("src/flowable_admin");
			}

			if(info.getProcessManagement()){
				projects.put("task-app",getTaskAppNode());
			}

//			if(info.getScheduler()){
//				projects.put("scheduler",getSchedulerProjectNode());
//			}

//			if(info.getEmailTemplateBuilder()){
//				projects.put("ip-email-builder",getEmailBuilderProjectNode());
//			}

//			projects.put("fastCodeCore",getFastCodeCoreProjectNode());
			String prettyJsonString = jsonUtils.beautifyJson(jsonObject, "Object"); 
			jsonUtils.writeJsonToFile(path,prettyJsonString);

		} catch (FileNotFoundException e) {
			logHelper.getLogger().error("FileNotFoundException Occured : ", e.getMessage());
		} catch (IOException e) {
			logHelper.getLogger().error("IOException Occured : ", e.getMessage());
		} catch (ParseException e) {
			logHelper.getLogger().error("ParseException : ", e.getMessage());
		}

	}

	public static JSONObject getTaskAppNode() throws ParseException {
		JSONParser parser = new JSONParser();
		JSONObject fccore = (JSONObject) parser.parse("{\r\n" + 
				"      \"root\": \"projects/task-app\",\r\n" + 
				"      \"sourceRoot\": \"projects/task-app/src\",\r\n" + 
				"      \"projectType\": \"library\",\r\n" + 
				"      \"prefix\": \"lib\",\r\n" + 
				"      \"architect\": {\r\n" + 
				"        \"build\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-ng-packagr:build\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": \"projects/task-app/tsconfig.lib.json\",\r\n" + 
				"            \"project\": \"projects/task-app/ng-package.json\"\r\n" + 
				"          },\r\n" + 
				"          \"configurations\": {\r\n" + 
				"            \"production\": {\r\n" + 
				"              \"project\": \"projects/task-app/ng-package.prod.json\"\r\n" + 
				"            }\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"test\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:karma\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"main\": \"projects/task-app/src/test.ts\",\r\n" + 
				"            \"tsConfig\": \"projects/task-app/tsconfig.spec.json\",\r\n" + 
				"            \"karmaConfig\": \"projects/task-app/karma.conf.js\"\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"lint\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:tslint\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": [\r\n" + 
				"              \"projects/task-app/tsconfig.lib.json\",\r\n" + 
				"              \"projects/task-app/tsconfig.spec.json\"\r\n" + 
				"            ],\r\n" + 
				"            \"exclude\": [\r\n" + 
				"              \"**/node_modules/**\"\r\n" + 
				"            ]\r\n" + 
				"          }\r\n" + 
				"        }\r\n" + 
				"      }\r\n" + 
				"    }");
		return fccore;
	}

	public static JSONObject getSchedulerProjectNode() throws ParseException {
		JSONParser parser = new JSONParser();
		JSONObject scheduler = (JSONObject) parser.parse("{\r\n" + 
				"      \"root\": \"projects/scheduler\",\r\n" + 
				"      \"sourceRoot\": \"projects/scheduler/src\",\r\n" + 
				"      \"projectType\": \"library\",\r\n" + 
				"      \"prefix\": \"lib\",\r\n" + 
				"      \"architect\": {\r\n" + 
				"        \"build\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-ng-packagr:build\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": \"projects/scheduler/tsconfig.lib.json\",\r\n" + 
				"            \"project\": \"projects/scheduler/ng-package.json\"\r\n" + 
				"          },\r\n" + 
				"          \"configurations\": {\r\n" + 
				"            \"production\": {\r\n" + 
				"              \"project\": \"projects/scheduler/ng-package.prod.json\"\r\n" + 
				"            }\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"test\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:karma\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"main\": \"projects/scheduler/src/test.ts\",\r\n" + 
				"            \"tsConfig\": \"projects/scheduler/tsconfig.spec.json\",\r\n" + 
				"            \"karmaConfig\": \"projects/scheduler/karma.conf.js\"\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"lint\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:tslint\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": [\r\n" + 
				"              \"projects/scheduler/tsconfig.lib.json\",\r\n" + 
				"              \"projects/scheduler/tsconfig.spec.json\"\r\n" + 
				"            ],\r\n" + 
				"            \"exclude\": [\r\n" + 
				"              \"**/node_modules/**\"\r\n" + 
				"            ]\r\n" + 
				"          }\r\n" + 
				"        }\r\n" + 
				"      }\r\n" + 
				"    }");
		return scheduler;
	}

	public static JSONObject getEmailBuilderProjectNode() throws ParseException {
		JSONParser parser = new JSONParser();
		JSONObject scheduler = (JSONObject) parser.parse("{\r\n" + 
				"      \"root\": \"projects/ip-email-builder\",\r\n" + 
				"      \"sourceRoot\": \"projects/ip-email-builder/src\",\r\n" + 
				"      \"projectType\": \"library\",\r\n" + 
				"      \"prefix\": \"lib\",\r\n" + 
				"      \"architect\": {\r\n" + 
				"        \"build\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-ng-packagr:build\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": \"projects/ip-email-builder/tsconfig.lib.json\",\r\n" + 
				"            \"project\": \"projects/ip-email-builder/ng-package.json\"\r\n" + 
				"          },\r\n" + 
				"          \"configurations\": {\r\n" + 
				"            \"production\": {\r\n" + 
				"              \"project\": \"projects/ip-email-builder/ng-package.prod.json\"\r\n" + 
				"            }\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"test\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:karma\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"main\": \"projects/ip-email-builder/src/test.ts\",\r\n" + 
				"            \"tsConfig\": \"projects/ip-email-builder/tsconfig.spec.json\",\r\n" + 
				"            \"karmaConfig\": \"projects/ip-email-builder/karma.conf.js\"\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"lint\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:tslint\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": [\r\n" + 
				"              \"projects/ip-email-builder/tsconfig.lib.json\",\r\n" + 
				"              \"projects/ip-email-builder/tsconfig.spec.json\"\r\n" + 
				"            ],\r\n" + 
				"            \"exclude\": [\r\n" + 
				"              \"**/node_modules/**\"\r\n" + 
				"            ]\r\n" + 
				"          }\r\n" + 
				"        }\r\n" + 
				"      }\r\n" + 
				"    }");
		return scheduler;
	}

	public JSONObject getFastCodeCoreProjectNode() throws ParseException {
		JSONParser parser = new JSONParser();
		JSONObject fccore = (JSONObject) parser.parse("{\r\n" + 
				"      \"root\": \"projects/fast-code-core\",\r\n" + 
				"      \"sourceRoot\": \"projects/fast-code-core/src\",\r\n" + 
				"      \"projectType\": \"library\",\r\n" + 
				"      \"prefix\": \"lib\",\r\n" + 
				"      \"architect\": {\r\n" + 
				"        \"build\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-ng-packagr:build\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": \"projects/fast-code-core/tsconfig.lib.json\",\r\n" + 
				"            \"project\": \"projects/fast-code-core/ng-package.json\"\r\n" + 
				"          },\r\n" + 
				"          \"configurations\": {\r\n" + 
				"            \"production\": {\r\n" + 
				"              \"project\": \"projects/fast-code-core/ng-package.prod.json\"\r\n" + 
				"            }\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"test\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:karma\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"main\": \"projects/fast-code-core/src/test.ts\",\r\n" + 
				"            \"tsConfig\": \"projects/fast-code-core/tsconfig.spec.json\",\r\n" + 
				"            \"karmaConfig\": \"projects/fast-code-core/karma.conf.js\"\r\n" + 
				"          }\r\n" + 
				"        },\r\n" + 
				"        \"lint\": {\r\n" + 
				"          \"builder\": \"@angular-devkit/build-angular:tslint\",\r\n" + 
				"          \"options\": {\r\n" + 
				"            \"tsConfig\": [\r\n" + 
				"              \"projects/fast-code-core/tsconfig.lib.json\",\r\n" + 
				"              \"projects/fast-code-core/tsconfig.spec.json\"\r\n" + 
				"            ],\r\n" + 
				"            \"exclude\": [\r\n" + 
				"              \"**/node_modules/**\"\r\n" + 
				"            ]\r\n" + 
				"          }\r\n" + 
				"        }\r\n" + 
				"      }\r\n" + 
				"    }");


		return fccore;
	}

	public void editTsConfigJsonFile(String path) {

		try {
			JSONObject jsonObject = (JSONObject) jsonUtils.readJsonFile(path);
			JSONObject compilerOptions = (JSONObject) jsonObject.get("compilerOptions");

			compilerOptions.put("esModuleInterop",true);
			compilerOptions.put("allowSyntheticDefaultImports",true);

			String prettyJsonString = jsonUtils.beautifyJson(jsonObject,"Object"); 
			jsonUtils.writeJsonToFile(path,prettyJsonString);

		} catch (FileNotFoundException e) {
			logHelper.getLogger().error("File not found", e.getMessage());
		} catch (IOException e) {
			logHelper.getLogger().error("IO Exception Occured while reading files ", e.getMessage());
		} catch (ParseException e) {
			logHelper.getLogger().error("Not parasable path " + path, e.getMessage());
		}

	}

	public void copyResources(String dest) {

		File targetPath = new File(dest);

		URL resourceUrl = FolderContentReader.class.getResource("/frontend_static/assets/");
		if (resourceUrl == null) {
			return;
		}


		URLConnection urlConnection;
		try {
			urlConnection = resourceUrl.openConnection();


			/**
			 * Copy resources either from inside jar or from project folder.
			 */
			if (urlConnection instanceof JarURLConnection) {
				logHelper.getLogger().info("******** jar **********");
				contentReader.copyJarResourceToFolder((JarURLConnection) urlConnection, targetPath);
			} else if (VFS_PROTOCOL.equals(resourceUrl.getProtocol())) {
				logHelper.getLogger().info("*********** war  ***********");
				VirtualFile virtualFileOrFolder;
				
				try {
					virtualFileOrFolder = VFS.getChild(resourceUrl.toURI());
					contentReader.copyFromWarToFolder(virtualFileOrFolder, targetPath);
				} catch (URISyntaxException e) {
					logHelper.getLogger().error("URI syntax Exception Occured while reading files from war ", e.getMessage());
					e.printStackTrace();
				}
			} else {
				FileUtils.copyDirectory(new File(System.getProperty("user.dir").replace("\\", "/").concat(FRONTEND_ASSETS)), new File(dest));
				//	            File file = new File(resourceUrl.getPath());
				//	            if (file.isDirectory()) {
				//	                for (File resourceFile : FileUtils.listFiles(file, null, true)) {
				//	                    int index = resourceFile.getPath().lastIndexOf(targetPath.getName()) + targetPath.getName().length();
				//	                    File targetFile = new File(targetPath, resourceFile.getPath().substring(index));
				//	                    if (!targetFile.exists() || targetFile.length() != resourceFile.length() || targetFile.lastModified() != resourceFile.lastModified()) {
				//	                        if (resourceFile.isFile()) {
				//	                            FileUtils.copyFile(resourceFile, targetFile, true);
				//	                        }
				//	                    }
				//	                }
				//	            } else {
				//	                if (!targetPath.exists() || targetPath.length() != file.length() || targetPath.lastModified() != file.lastModified()) {
				//	                    FileUtils.copyFile(file, targetPath, true);
				//	                }
				//	            }
			}
		} catch (IOException e) {
			logHelper.getLogger().error("IO Exception Occured while reading files ", e.getMessage());
			e.printStackTrace();
		}
	}
}


