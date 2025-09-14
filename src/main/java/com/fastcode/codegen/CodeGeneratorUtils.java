package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.*;
import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.net.MalformedURLException;
import java.net.URL;
import java.util.*;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.BeanConfig;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.entitycodegen.AuthenticationType;
import com.fastcode.entitycodegen.EnumDetails;

import freemarker.template.Configuration;
import freemarker.template.Template;
import freemarker.template.TemplateException;

@Component
public class CodeGeneratorUtils {

	@Autowired 
	FolderContentReader folderContentReader;

	@Autowired
	FreeMarkerConfiguration freeMarkerConfiguration = BeanConfig.getFreeMarkerConfigBean();

	@Autowired
	private LoggingHelper logHelper;

	public URL toURL(File file) {
		try {
			return file.toURI().toURL(); 
		} catch (MalformedURLException e) {
			logHelper.getLogger().error("URL is not valid : ", e.getMessage());
			throw new InternalError(e);
		}
	}

	public List<String> readFilesFromDirectory(String path)
	{
		List<String> filesList = folderContentReader.getFilesFromFolder(path);
		return filesList;
	}

	public List<String> replaceFileNames(List<String> filesList, String path)
	{
		List<String> updatedList = new ArrayList<String>();
		for (String filePath : filesList) {
			String p = filePath.replace("BOOT-INF/classes" + path,"");
			p = p.replace("\\", "/");
			p = p.replace(System.getProperty("user.dir").replace("\\", "/") + RESOURCES_PATH + path,"");

			updatedList.add(p);
		}

		return updatedList;
	}

	//Convert String from camelCase to kebab-case
	public String camelCaseToKebabCase(String name)
	{
		String[] splittedNames = StringUtils.splitByCharacterTypeCamelCase(name);
		splittedNames[0] = StringUtils.lowerCase(splittedNames[0]);

		for (int i = 0; i < splittedNames.length; i++) {
			splittedNames[i] = StringUtils.lowerCase(splittedNames[i]);
		}
		return StringUtils.join(splittedNames, "-");
	}

	public void generateFiles(Map<String, Object> templateFiles, Map<String, Object> root, String destPath, String templateFolderPath) {
		Configuration cfg = freeMarkerConfiguration.configure(templateFolderPath);

		for (Map.Entry<String, Object> entry : templateFiles.entrySet()) {
			try {

				Template template = cfg.getTemplate(entry.getKey()); 

				String entryPath = entry.getValue().toString();
				File fileName = new File(destPath + "/" + entry.getValue().toString());

				String dirPath = destPath;
				if(destPath.split("/").length > 1 && entryPath.split("/").length > 1) {
					dirPath = dirPath + entryPath.substring(0, entryPath.lastIndexOf('/'));
				}
				File dir = new File(dirPath); 
				if(!dir.exists()) {
					dir.mkdirs();
				};

				PrintWriter writer = new PrintWriter(fileName);
				template.process(root, writer); 
				writer.flush();
				writer.close();

			} catch (IOException e ) {
				System.out.println(" f name " + entry.getKey());
				logHelper.getLogger().error("Error occured while generating file " + e.getMessage());

			}
			catch (TemplateException e ) {
				System.out.println(" f name " + entry.getKey());
				logHelper.getLogger().error("Error while updating template " , e.getMessage() );

			}
		}
	}

	public List<String> getAuthEntitiesList(String authTable, AuthenticationType authType, Boolean userOnly) {
		List<String> authEntities = new ArrayList<String>();

		authEntities.add(authTable.toLowerCase());
		authEntities.add("role");
		authEntities.add("permission");
		authEntities.add("rolepermission");
		authEntities.add(authTable.toLowerCase() + "permission");
		if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
		authEntities.add(authTable.toLowerCase() + "role");
		}
		
		return authEntities;
	}

	public List<String> getAuthHelperEntitiesList(String authTable) {

		List<String> authHelperEntities = new ArrayList<String>();
		authHelperEntities.add("tokenverification");
		authHelperEntities.add("jwtentity");
		if(authTable !=null) {
			authHelperEntities.add(authTable.toLowerCase() + "preference");
		}

		return authHelperEntities;
	}

	public List<String> getSupportedTypesList() {

		List<String> supportedTypes = new ArrayList<String>(Arrays.asList(new String[]{"String", "Long", "Boolean", "Short", "Double", "Float", "BigDecimal",  "Integer", "BigInteger", "Date", "java.sql.Time", "LocalDate" ,"LocalTime", "LocalDateTime","OffsetDateTime", "OffsetTime", "byte[]", "UUID", "List<String>", "List<Integer>", "List<Double>", "List<Long>", "List<Boolean>", "List<UUID>"}));

		return supportedTypes;
	}

	public List<String> getNumericTypesList() {
		List<String> supportedTypes = new ArrayList<String>(Arrays.asList(new String[]{ "long", "short", "double", "float", "bigdecimal", "integer", "biginteger" }));
		return supportedTypes;
	}

	public List<String> getDateTypesList() {
		List<String> supportedTypes = new ArrayList<String>(Arrays.asList(new String[]{ "localdate" , "localdatetime", "offsetdatetime", "date" }));
		return supportedTypes;
	}

	public List<String> getNumericAndDatetimeTypesList() {
		List<String> supportedTypes = new ArrayList<String>(Arrays.asList(new String[]{ "long", "short", "double", "float", "localdate" , "localdatetime", "offsetdatetime", "integer", "offsettime" }));

		return supportedTypes;
	}
	public List<String> getEnumTypes(Map<String, EnumDetails> enumDetailsMap){
		List<String> supportedEnums = new ArrayList<String>();
		if(enumDetailsMap != null || !enumDetailsMap.isEmpty()) {
			for (EnumDetails ed : enumDetailsMap.values()) {
				supportedEnums.add(ed.getEnumName().toLowerCase());
			}
		}
		return supportedEnums;
	}

	public boolean isEnumeratedType(Map<String, EnumDetails> enumDetailsMap , String type) {

		if(enumDetailsMap == null || enumDetailsMap.isEmpty()) {
			return false;
		}

		else {
			for (Map.Entry<String, EnumDetails> entry : enumDetailsMap.entrySet()) {
				if(entry.getValue().getEnumName().toLowerCase().equalsIgnoreCase(type.toLowerCase())) {
					return true;
				}

			}
		}

			return false;
		}


	}
