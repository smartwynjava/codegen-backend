 package com.fastcode.codegen;
 
 import static com.fastcode.codegen.CodegenConstants.*;
 import java.io.File;
 import java.io.IOException;
 import java.util.HashMap;
 import java.util.List;
 import java.util.Map;
 import org.apache.commons.io.FileUtils;
 import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.commons.logging.LoggingHelper;
 
 @Component
 public class FlowableFrontendCodeGenerator {
 
 	static final String FRONTEND_FLOWABLEADMIN_FOLDER = "/src/main/resources/flowable_admin";
 	static final String FRONTEND_FLOWABLETASK_TEMPLATE_FOLDER = "/templates/frontendFlowableTaskTemplates";
 	
 	@Autowired
 	FolderContentReader folderContentReader;
 	
 	@Autowired
 	CodeGeneratorUtils codeGeneratorUtils;
 	
 	@Autowired
 	LoggingHelper logHelper;
 
 	public void generate(String destination, String clientSubfolder) {
 		
 		try {
 			copyDirectoryUsingApache(new File(System.getProperty("user.dir").replace("\\", "/") + FRONTEND_FLOWABLEADMIN_FOLDER), new File(destination + "/"+ clientSubfolder + "/src/flowable_admin"));
 		} catch (IOException e) {
 			logHelper.getLogger().error("Error copying files ", e.getMessage());
 		}
 
 		codeGeneratorUtils.generateFiles(getTemplates(FRONTEND_FLOWABLETASK_TEMPLATE_FOLDER),null, destination + "/"+ clientSubfolder + "/projects",FRONTEND_FLOWABLETASK_TEMPLATE_FOLDER);
 	}
 
     public void copyDirectoryUsingApache(File from, File to) throws IOException{
     FileUtils.copyDirectory(from,to);
     }
     
     private Map<String, Object> getTemplates(String path) {
 		List<String> filesList = folderContentReader.getFilesFromFolder(path);
 		Map<String, Object> templates = new HashMap<>();
 		
 		for (String filePath : filesList) {
 			String p = filePath.replace("BOOT-INF/classes" + FRONTEND_FLOWABLETASK_TEMPLATE_FOLDER,"");
 			p = p.replace("\\", "/");
 			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + FRONTEND_FLOWABLETASK_TEMPLATE_FOLDER,"");
 			templates.put(p, p.substring(0, p.lastIndexOf('.')));
 		}
 		
 		return templates;
 	}
 
 
 }