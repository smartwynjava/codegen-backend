package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;
import java.io.File;
import java.io.IOException;
import java.net.JarURLConnection;
import java.net.URISyntaxException;
import java.net.URL;
import java.net.URLConnection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.io.FileUtils;
import org.jboss.vfs.VFS;
import org.jboss.vfs.VirtualFile;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.commons.logging.LoggingHelper;

@Component
public class EmailModuleTemplateGenerator {

	static final String BACKEND_EMAIL_TEMPLATE_FOLDER = "/templates/backendTemplates/emailTemplates/emailbuilder";
	static final String FRONTEND_EMAIL_TEMPLATE_FOLDER = "/templates/frontendEmailTemplate";
	
	@Autowired
	private FolderContentReader folderContentReader;
	
	private static final String VFS_PROTOCOL = "vfs";
	
	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;
	
	@Autowired
	private LoggingHelper logHelper;
	
	public void generateEmailModuleClasses(String destination,String clientSubfolder, String packageName, GenerationInfo info) {
	
		String backendAppFolder = destination + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/addons/emailbuilder";
		
		Map<String, Object> root = new HashMap<>();

		root.put(PACKAGE_NAME, packageName.concat(".addons.emailbuilder"));
		root.put(EMAIL_API_PACKAGE_NAME, packageName.concat(".addons.emailapi"));
		root.put(DOCMGMT_PACKAGE_NAME, packageName.concat(".addons.docmgmt"));
		root.put(ENTITY_PACKAGE, packageName);
		root.put(AUTHENTICATION_TYPE, info.getAuthenticationInfo().getAuthenticationType().getName());
		root.put(HISTORY, info.getEntityHistory());
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(SCHEMA, info.getSchema());
		root.put(EMAIL, true);
		root.put(DB_NAME, info.getDatasourceType());
		root.put(EMAIL_API, info.getEmailApi());
		root.put(REGISTRATION_MODULE, info.getRegistration());
		
		if(info.getGenerationType().equalsIgnoreCase("all") )
		{
		String frontendDestination = info.getDestinationPath() + "/" + info.getName() + "/"+ clientSubfolder + "/src/app/email-builder";
		codeGeneratorUtils.generateFiles(getTemplates(FRONTEND_EMAIL_TEMPLATE_FOLDER, info.getEntityHistory()), root, frontendDestination ,FRONTEND_EMAIL_TEMPLATE_FOLDER);
		}
		codeGeneratorUtils.generateFiles(getTemplates(BACKEND_EMAIL_TEMPLATE_FOLDER, info.getEntityHistory()), root, backendAppFolder,BACKEND_EMAIL_TEMPLATE_FOLDER);
		copyEmailBuilderFiles(destination + RESOURCES_PATH.concat("/emailBuilderFiles"));
	}
	
	private Map<String, Object> getTemplates(String path, Boolean history) {
		List<String> filesList = folderContentReader.getFilesFromFolder(path);
		Map<String, Object> templates = new HashMap<>();
		
		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + path,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + path,"");
			if(history || !p.contains("EmailAuditController")) {
				templates.put(p, p.substring(0, p.lastIndexOf('.')));
			}
		}
		
		return templates;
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
	
	public void copyEmailBuilderFiles(String dest) {

		File targetPath = new File(dest);

		URL resourceUrl = FolderContentReader.class.getResource("/emailBuilderFiles/");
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
				System.out.println("******** jar **********");
				folderContentReader.copyJarResourceToFolder((JarURLConnection) urlConnection, targetPath);
			} else if (VFS_PROTOCOL.equals(resourceUrl.getProtocol())) {
				System.out.println("*********** war  ***********");
				VirtualFile virtualFileOrFolder;
				
				try {
					virtualFileOrFolder = VFS.getChild(resourceUrl.toURI());
					folderContentReader.copyFromWarToFolder(virtualFileOrFolder, targetPath);
				} catch (URISyntaxException e) {
					logHelper.getLogger().error("URI syntax Exception Occured while reading files from war ", e.getMessage());
					e.printStackTrace();
				}
			} else {
				FileUtils.copyDirectory(new File(System.getProperty("user.dir").replace("\\", "/").concat(RESOURCES_PATH + "/emailBuilderFiles/")), new File(dest));
				
			}
		} catch (IOException e) {
			logHelper.getLogger().error("IO Exception Occured while reading files ", e.getMessage());
			e.printStackTrace();
		}
	}

}
