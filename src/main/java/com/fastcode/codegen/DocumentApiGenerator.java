package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;

@Component
public class DocumentApiGenerator {

	static final String BACKEND_DOCUMNET_MANAGEMENT_FOLDER = "/templates/backendTemplates/documentManagement/docmgmt";

	@Autowired
	private FolderContentReader folderContentReader;

	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;


	public void generateDocumentApiClasses(String destination, String packageName, GenerationInfo info, boolean containsFileEntity) {

		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/addons/docmgmt";

		Map<String, Object> root = new HashMap<>();

		root.put(PACKAGE_NAME, packageName);
		root.put(DOCMGMT_PACKAGE_NAME, packageName.concat(".addons.docmgmt"));
		root.put(ENTITY_PACKAGE, packageName);
		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType().getName());
		root.put(HISTORY, info.getEntityHistory());
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(SCHEMA, info.getSchema());
		root.put(GROUPID, info.getGroupId());
		root.put(EMAIL_API, info.getEmailApi());
		root.put(EMAIL_MODULE, info.getEmailTemplateBuilder());
		root.put(GENERATE_FILE_ENTITY, containsFileEntity? false : true);
		root.put(EMAIL_MODULE, info.getEmailTemplateBuilder());
		root.put(DB_NAME, info.getDatasourceType());

		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_DOCUMNET_MANAGEMENT_FOLDER, info.getEntityHistory(), containsFileEntity? false : true), root, backendAppFolder,BACKEND_DOCUMNET_MANAGEMENT_FOLDER);
	}

	private Map<String, Object> getTemplates(String path, Boolean history, Boolean generateFile) {
		List<String> filesList = folderContentReader.getFilesFromFolder(path);
		Map<String, Object> templates = new HashMap<>();

		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + path,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + path,"");

			System.out.println("pthh " + p);
			String fileName = p.substring(p.lastIndexOf('/')+1);
			System.out.println("ll " + fileName);
			if((fileName.equalsIgnoreCase("File.java.ftl") || fileName.equalsIgnoreCase("FileAppService.java.ftl") ||
					fileName.equalsIgnoreCase("IFileAppService.java.ftl") || fileName.equalsIgnoreCase("IFileMapper.java.ftl") ||
					fileName.equalsIgnoreCase("FileController.java.ftl") ||
					fileName.equalsIgnoreCase("CreateFileInput.java.ftl") || fileName.equalsIgnoreCase("CreateFileOutput.java.ftl") ||
					fileName.equalsIgnoreCase("UpdateFileInput.java.ftl") || fileName.equalsIgnoreCase("UpdateFileOutput.java.ftl") ||
					fileName.equalsIgnoreCase("FindFileByIdOutput.java.ftl")) && !generateFile ) {
				
				continue;
			} else {
				templates.put(p, p.substring(0, p.lastIndexOf('.')));
			}

		}

		return templates;
	}


}
