package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.entitycodegen.EntityDetails;
import com.fastcode.entitycodegen.FieldDetails;

@Component
public class ReportingModuleGenerator {

	static final String BACKEND_REPORTING_ENTITIES_FOLDER = "/templates/backendTemplates/reportingEntities/reporting";

	static final String BACKEND_REPORTING_TEMPLATE_FOLDER = "/templates/backendTemplates/reportingModuleTemplates/reporting";
	static final String FRONTEND_REPORTING_BASE = "/templates/frontendReportingTemplates";
	static final String FRONTEND_REPORTING_TEMPLATE_FOLDER = FRONTEND_REPORTING_BASE + "/reporting-module";
	static final String FRONTEND_REPORTING_SERVER_TEMPLATE_FOLDER = FRONTEND_REPORTING_BASE + "/server";
	static final String FRONTEND_REPORTING_SCHEMA_TEMPLATE_FOLDER = "/templates/frontendSchemaFiles";
	static final String SAMPLE_SCHEMA = "timesheet";

	@Autowired
	private FolderContentReader folderContentReader;

	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;

	@Autowired
	private Environment env;

	public void generateReportingModuleClasses(String destination,String clientSubfolder, String packageName, GenerationInfo info,Map<String,EntityDetails> details) {

		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/addons/reporting";
		String authSchema = info.getAuthenticationInfo().getAuthenticationTable();
		Boolean includeSharing = Boolean.parseBoolean(env.getProperty("fastCode.reporting.includeSharing").toString()); 

		Map<String, Object> root = new HashMap<>();

		root.put(PACKAGE_NAME, packageName.concat(".addons.reporting"));
		root.put(ENTITY_PACKAGE, packageName);
		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType().getName());
		root.put(USER_ONLY, info.getAuthenticationInfo().getUserOnly());
		root.put(HISTORY, info.getEntityHistory());
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(SCHEMA, info.getSchema());
		if(info.getDatasourceType().equalsIgnoreCase("h2")) {
			root.put(DB_HOST, "host.docker.internal");
			root.put(DB_NAME, SAMPLE_SCHEMA);
			root.put(DB_PORT, "5433");
			root.put(DB_USER, "postgres");
			root.put(DB_PASSWORD, "fastcode");
			root.put(DATASOURCE_TYPE, "postgresql");
		} else {
			root.put(DB_HOST, info.getHostName());
			root.put(DB_NAME, info.getDatabaseName());
			root.put(DB_PORT, info.getPort());
			root.put(DB_USER, info.getJdbcUsername());
			root.put(DB_PASSWORD, info.getJdbcPassword());
			root.put(DATASOURCE_TYPE, info.getDatasourceType());
		}

		root.put(INCLUDE_SHARING, includeSharing);
		root.put(NUMERIC_TYPES, codeGeneratorUtils.getNumericTypesList());
		root.put(DATE_TYPES, codeGeneratorUtils.getDateTypesList());

		List<String> entitiesList = new ArrayList<String>();

		for(Map.Entry<String,EntityDetails> d : details.entrySet()) {
			if(!d.getKey().equalsIgnoreCase("JwtEntity")) {
				String tableAnno = d.getValue().getEntityTableName();

				if(tableAnno.contains("\\\""))
				{
					tableAnno = tableAnno.replace("\\\"", "\"");
				}
				entitiesList.add(tableAnno);
			}
		}

		root.put(ENTITIES_LIST, entitiesList);
		root.put(AUTH_HELPER_ENTITY_LIST, codeGeneratorUtils.getAuthHelperEntitiesList(authSchema != null? authSchema: USER));
		if(authSchema !=null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, authSchema);
			root.put(MODULE_NAME, codeGeneratorUtils.camelCaseToKebabCase(info.getAuthenticationInfo().getAuthenticationTable()));
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			root.put(MODULE_NAME, USER.toLowerCase());
		}

		EntityDetails entityDetails = details.get(authSchema);

		if(entityDetails!=null)
		{
			root.put(CLASS_NAME,authSchema);
			root.put(ID_CLASS,authSchema.concat("Id"));
			root.put(COMPOSITE_KEY_CLASSES,entityDetails.getCompositeKeyClasses());
			root.put(FIELDS, entityDetails.getFieldsMap());
			root.put(AUTHENTICATION_FIELDS, entityDetails.getAuthenticationFieldsMap());
			root.put(PRIMARY_KEYS, entityDetails.getPrimaryKeys());
			root.put(RELATIONSHIP, entityDetails.getRelationsMap());
			root.put(DESCRIPTIVE_FIELD, entityDetails.getEntitiesDescriptiveFieldMap());
		}

		if(info.getGenerationType().equalsIgnoreCase("all") )
		{

			String frontendDestination = info.getDestinationPath() +"/"+ info.getName()+ "/"+ clientSubfolder + "/src/app/reporting-module";
			codeGeneratorUtils.generateFiles(getFrontendTemplates(FRONTEND_REPORTING_TEMPLATE_FOLDER, info.getEntityHistory(), authSchema, includeSharing), root, frontendDestination ,FRONTEND_REPORTING_TEMPLATE_FOLDER);

			frontendDestination = info.getDestinationPath() +"/"+ info.getName() + "/"+ clientSubfolder +"/server";
			codeGeneratorUtils.generateFiles(getTemplates(FRONTEND_REPORTING_SERVER_TEMPLATE_FOLDER, info.getEntityHistory(), authSchema,includeSharing), root, frontendDestination ,FRONTEND_REPORTING_SERVER_TEMPLATE_FOLDER);

			if(info.getDatasourceType().equals("h2")) {
				frontendDestination = info.getDestinationPath() +"/"+ info.getName() + "/"+ clientSubfolder +"/server/schema";
				codeGeneratorUtils.generateFiles(getTemplates(FRONTEND_REPORTING_SCHEMA_TEMPLATE_FOLDER, info.getEntityHistory(), authSchema,includeSharing), root, frontendDestination ,FRONTEND_REPORTING_SCHEMA_TEMPLATE_FOLDER);
			}

			frontendDestination = info.getDestinationPath() +"/"+ info.getName() + "/"+ clientSubfolder +"/src/styles";
			codeGeneratorUtils.generateFiles(getStyleTemplates(), root, frontendDestination ,FRONTEND_REPORTING_BASE);

		}

		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_REPORTING_TEMPLATE_FOLDER, info.getEntityHistory(), authSchema, includeSharing), root, backendAppFolder,BACKEND_REPORTING_TEMPLATE_FOLDER);
	}

	private Map<String, Object> getStyleTemplates() {
		Map<String, Object> templates = new HashMap<>();
		templates.put("reporting-mixin.scss.ftl", "reporting-mixin.scss");
		templates.put("reporting.scss.ftl", "reporting.scss");
		return templates;
	}

	private Map<String, Object> getFrontendTemplates(String path, Boolean history, String authSchema, Boolean includeSharing) {
		List<String> filesList = folderContentReader.getFilesFromFolder(path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + path,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + path,"");
			if((includeSharing || !isSharedFile(p)) && !p.contains(".spec.ts")) {
				templates.put(p, p.substring(0, p.lastIndexOf('.')));
			}
		}
		return templates;
	}

	private Boolean isSharedFile(String filename){
		String[] sharingFiles = {
				"/shared-dashboards/",
				"/shared-reports/",
				"/report-password/",
				"/permalink/",
				"/share/",
				"/resourceView/",
				"/reportuser/",
				"/dashboarduser/",
				"/reportrole/",
				"/dashboardrole/",
				"/resourceviewer/",
				"/DashboarduserId.java.ftl",
				"/DashboarduserEntity.java.ftl",
				"/ReportuserEntity.java.ftl",
				"/ReportuserId.java.ftl",
				"/DashboardroleId.java.ftl",
				"/DashboardroleEntity.java.ftl",
				"/ReportroleEntity.java.ftl",
				"/ReportroleId.java.ftl",
				"/PermalinkEntity.java.ftl",
				"/ShareReportInput.java.ftl",
				"/ShareReportInputByUser.java.ftl",
				"/ShareReportInputByRole.java.ftl",
				"/PermalinkController.java.ftl",
				"/ResourceViewerController.java.ftl",
				"/IDashboarduserRepository",
				"/IDashboardroleRepository",
				"/IReportuserRepository",
				"/IReportroleRepository",
				"/IPermalinkRepository",
		};
		for(int i = 0; i < sharingFiles.length; i++) {
			if(filename.contains(sharingFiles[i])) {
				return true;
			}
		}
		return false;
	}

	private Map<String, Object> getTemplates(String path, Boolean history, String authSchema, Boolean includeSharing) {
		List<String> filesList = folderContentReader.getFilesFromFolder(path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + path,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + path,"");
			if((history || !p.contains("ReportingAuditController")) && (includeSharing || !isSharedFile(p))) {
				if(authSchema !=null && !p.contains("GetUserOutput")) {
					if(p.contains("GetCU")) {
						String fileName = p.replace("CU", authSchema);
						templates.put(p, fileName.substring(0, fileName.lastIndexOf('.')));
					}
					else {
						templates.put(p, p.substring(0, p.lastIndexOf('.')));
					}
				}
				else if(authSchema ==null && !p.contains("GetCUOutput"))
				{
					templates.put(p, p.substring(0, p.lastIndexOf('.')));
				}

			}
		}

		return templates;
	}

	public void generateReportingEntitities(String destination, String packageName, GenerationInfo info, Map<String,EntityDetails> details)
	{
		String backendAppFolder = destination.concat("/") + packageName.replace(".", "/") + "/addons/reporting";
		Boolean includeSharing = Boolean.parseBoolean(env.getProperty("fastCode.reporting.includeSharing").toString());;
		Map<String, Object> root = new HashMap<>();

		root.put(PACKAGE_NAME, packageName.concat(".addons.reporting"));
		root.put(ENTITY_PACKAGE, packageName);
		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType().getName());
		root.put(AUTHENTICATION_TABLE, info.getAuthenticationInfo().getAuthenticationTable());
		root.put(HISTORY, info.getEntityHistory());
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(SCHEMA, info.getSchema());
		root.put(INCLUDE_SHARING, includeSharing);
		if(info.getAuthenticationInfo().getAuthenticationTable() !=null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, info.getAuthenticationInfo().getAuthenticationTable());
			root.put(MODULE_NAME, codeGeneratorUtils.camelCaseToKebabCase(info.getAuthenticationInfo().getAuthenticationTable()));
		}
		else
		{
			root.put(USER_INPUT,null);
			root.put(AUTHENTICATION_TABLE, USER);
			root.put(MODULE_NAME, USER.toLowerCase());
		}

		EntityDetails entityDetails = details.get(info.getAuthenticationInfo().getAuthenticationTable());

		if(entityDetails!=null)
		{
			root.put(CLASS_NAME,info.getAuthenticationInfo().getAuthenticationTable());
			root.put(ID_CLASS,info.getAuthenticationInfo().getAuthenticationTable().concat("Id"));
			root.put(COMPOSITE_KEY_CLASSES,entityDetails.getCompositeKeyClasses());
			root.put(FIELDS, entityDetails.getFieldsMap());
			root.put(AUTHENTICATION_FIELDS, entityDetails.getAuthenticationFieldsMap());
			root.put(PRIMARY_KEYS, entityDetails.getPrimaryKeys());
			Map<String, String> primaryKeyAnnotation = new HashMap<>();
			for(Map.Entry<String, FieldDetails> map : entityDetails.getFieldsMap().entrySet())
			{
				if(map.getValue().getIsPrimaryKey())
				{
					String annoCol = map.getValue().getAnnoColName();
					if(annoCol !=null) {
						if(annoCol.contains("\""))
						{
							annoCol = annoCol.replace("\\\"", "");
						}
						primaryKeyAnnotation.put(map.getKey(),map.getValue().getAnnoColName());
					}
				}
			}
			root.put(PRIMARY_KEYS_ANNOTATION, primaryKeyAnnotation);
			root.put(RELATIONSHIP, entityDetails.getRelationsMap());
			root.put(DESCRIPTIVE_FIELD, entityDetails.getEntitiesDescriptiveFieldMap());
		}

		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_REPORTING_ENTITIES_FOLDER, info.getEntityHistory(), info.getAuthenticationInfo().getAuthenticationTable(),includeSharing), root, backendAppFolder,BACKEND_REPORTING_ENTITIES_FOLDER);

	}

	//	private void copyEmailBuilderFiles(String dest) {
	//		URI uri;
	//		try {
	//			uri = new URI(FolderContentReader.class.getResource("/emailBuilderFiles/").getPath().replace(" ", "%20"));
	//			if (uri.getScheme() != null && "jar".equalsIgnoreCase(uri.getScheme())) {
	//				folderContentReader.copyDirectoryFromJar("/emailBuilderFiles/", dest);
	//			}else {
	//				FileUtils.copyDirectory(new File(System.getProperty("user.dir").replace("\\", "/").concat(RESOURCES_PATH + "/emailBuilderFiles/")), new File(dest));
	//			}
	//		} catch (URISyntaxException e) {
	//			logHelper.getLogger().error("URI is not valid ", e.getMessage());
	//		} catch (IOException e) {
	//			logHelper.getLogger().error("Error copying email builder files ", e.getMessage());
	//		}
	//
	//	}

}
