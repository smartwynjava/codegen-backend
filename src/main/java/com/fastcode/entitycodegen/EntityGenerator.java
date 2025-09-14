package com.fastcode.entitycodegen;

import static com.fastcode.codegen.CodegenConstants.*;
import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.*;

import org.apache.commons.collections.map.HashedMap;
import org.apache.commons.io.FileUtils;
import org.apache.commons.io.filefilter.DirectoryFileFilter;
import org.apache.commons.io.filefilter.RegexFileFilter;
import org.apache.commons.lang3.StringUtils;
import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.codegen.CodeGeneratorUtils;
import com.fastcode.codegen.ReportingModuleGenerator;
import com.fastcode.commons.logging.LoggingHelper;

@Component
public class EntityGenerator {

	final static String TEMPLATE_FOLDER = "/templates";
	final static String ENTITIES_TEMPLATE_FOLDER = "/templates/backendTemplates/entities";

	@Autowired
	private BaseAppGen baseAppGen;

	@Autowired
	private ReverseMapping reverseMapping;

	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;

	@Autowired
	private EntityDetails entityDetails;

	@Autowired
	private EntityGeneratorUtils entityGeneratorUtils;

	@Autowired
	private UserInput userInput;

	@Autowired
	private CGenClassLoader loader;

	@Autowired
	private ReportingModuleGenerator reportingGenerator;

	@Autowired
	private AuthenticationTablesData authData;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;

	public Boolean generateOpenJpaEntities(Map<String,String> connectionProps, String schema,
			String packageName, String destination, Map<String,List<FieldDetails>> pkDetailsList) throws Exception { 

		final String tempPackageName = packageName.concat(".domain.Temp"); 
		destination = destination.replace('\\', '/');
		final String destinationPath = destination.concat(MAIN_JAVA_PATH);

		try {
			reverseMapping.run(tempPackageName, destinationPath, schema, connectionProps, pkDetailsList);
		} catch (IOException | SQLException e) {
			throw new Exception(e.getMessage());
		}

		try {  
			Thread.sleep(280);
		} catch (InterruptedException e) {
			logHelper.getLogger().error("Error Occured "+ e.getMessage());
			return false;
		}

		try {
			editEntities(connectionProps, destinationPath, tempPackageName);
			baseAppGen.CompileApplication(destination);
			entityGeneratorUtils.deleteFile(destinationPath + "/orm.xml");
		} catch (Exception e) {
			logHelper.getLogger().error("Compilation Error " + e.getMessage());
			return false;
		}

		logHelper.getLogger().info("Exit");
		return true;
	}

	public void editEntities(Map<String, String> connectionProps, String destinationPath, String tempPackageName) {
		destinationPath += "/";
		destinationPath += tempPackageName.replaceAll("[.]", "/");

		if( new File(destinationPath).isDirectory()) {
			if (connectionProps.get("driverName") == "org.postgresql.Driver"|| connectionProps.get("database").equalsIgnoreCase("mysql") || connectionProps.get("driverName") == "org.h2.Driver") {
				Collection<File> files = FileUtils.listFilesAndDirs(
						new File(destinationPath),
						new RegexFileFilter("^(.*?)"), 
						DirectoryFileFilter.DIRECTORY
						);

				for (File file : files) {
					if(!file.isDirectory()) {
						String fileContext;

						try {
							fileContext = FileUtils.readFileToString(file, "UTF-8");

							//replacing consecutive quotes("") with "\"
							if(connectionProps.get("driverName") == "org.h2.Driver") {
								fileContext = fileContext.replaceAll("\"\"", "\"");
							} else if (connectionProps.get("database").equalsIgnoreCase("mysql")) {
								fileContext = fileContext.replaceAll("\"\"(([a-z|A-Z|0-9|_ ]*)*)\"\"", "\"\\\\\"$1\\\\\"\"");	
							} else {
								fileContext = fileContext.replaceAll("\"\"(([a-z|A-Z|0-9|_|\".\"]*)*)\"\"", "\"\\\\\"$1\\\\\"\"");	
								fileContext = fileContext.replace("\".\"","\\\".\\\"");
							}

							FileUtils.write(file, fileContext, "UTF-8");
						} catch (IOException e) {
							e.printStackTrace();
						}

					}
				}
			}
		}
	}

	public Map<String, EntityDetails> processAndGenerateRelevantEntities(String targetPath, Map<String, String> connectionProps,String packageName, String destinationPath, GenerationInfo info) throws Throwable
	{
		destinationPath = destinationPath.replace('\\', '/');
		destinationPath = destinationPath.concat(MAIN_JAVA_PATH);
		final String tempPackageName = packageName.concat(".domain.Temp"); 
		ArrayList<Class<?>> entityClasses;
		Map<String,String> existingEntities = new HashMap<String, String>();
		Map<String, EntityDetails> entityDetailsMap = new HashMap<>();
		Map<String,FieldDetails> descriptiveFieldEntities = new HashMap<>();
		List<String> compositePrimaryKeyEntities = new ArrayList<String>();
		if(info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.DATABASE)) {
			compositePrimaryKeyEntities.add("TokenverificationEntity");
		}

		Connection	conn = entityGeneratorUtils.getDbConnection(connectionProps);
		if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {

			info.getDescriptiveFieldMapping().put("Role", "displayName");
			info.getDescriptiveFieldMapping().put("Permission", "displayName");
			descriptiveFieldEntities.put("role", authData.getRoleDescriptiveField());
			descriptiveFieldEntities.put("permission", authData.getPermissionDescriptiveField());
			if(info.getAuthenticationInfo().getAuthenticationTable() == null) {
				info.getDescriptiveFieldMapping().put("FUser", "userName");
				descriptiveFieldEntities.put("user", authData.getUserDescriptiveField());
			}
			else {
				if(!info.getDescriptiveFieldMapping().containsKey(info.getAuthenticationInfo().getAuthenticationTable())) {
					info.getDescriptiveFieldMapping().put(info.getAuthenticationInfo().getAuthenticationTable(), info.getAuthenticationInfo().getAuthenticationFieldMapping().get("UserName"));

					descriptiveFieldEntities.put(StringUtils.uncapitalize(info.getAuthenticationInfo().getAuthenticationTable()), authData.getCustomUserDescriptiveField(info.getAuthenticationInfo().getAuthenticationFieldMapping().get("UserName"),info.getAuthenticationInfo().getAuthenticationTable()));
				}
			}
		}
		try {
			loader.setPath(targetPath);
			entityClasses = loader.findClasses(tempPackageName);

			List<Class<?>> classList = entityGeneratorUtils.filterOnlyRelevantClasses(entityClasses);// classDetails.getClassesList();
			List<String> classNamesList = new ArrayList<String>();

			compositePrimaryKeyEntities = entityGeneratorUtils.findCompositePrimaryKeyClasses(entityClasses, info.getAuthenticationInfo().getAuthenticationTable(), info.getUpgrade());	

			for (Class<?> currentClass : classList) {
				String entityName = currentClass.getName(); 
				String className = entityName.substring(entityName.lastIndexOf('.') + 1);
				classNamesList.add(className);

				EntityDetails details = entityDetails.retreiveEntityFieldsAndRships(className, classList, connectionProps, info, conn);

				Map<String, RelationDetails> relationMap = details.getRelationsMap();
				details.setPrimaryKeys(entityGeneratorUtils.getPrimaryKeysFromMap(details.getFieldsMap()));
				if(details.getPrimaryKeys().size() < 2)
				{
					if(compositePrimaryKeyEntities.contains(className))
						compositePrimaryKeyEntities.remove(className);
				}
				details.setCompositeKeyClasses(compositePrimaryKeyEntities);
				relationMap = entityDetails.findManyToOneRelationFieldNameFromParentEntity(relationMap, classList);
				relationMap = entityDetails.findOneToOneRelationFieldNameFromParentEntity(relationMap, classList);

				relationMap = entityDetails.FindOneToManyJoinColFromChildEntity(relationMap, classList, connectionProps.get("database"));
				relationMap = entityDetails.FindOneToOneJoinColFromChildEntity(relationMap, classList,connectionProps.get("database"));

				details= setDescriptiveFieldsAndJoinColumnsInEntityDetailsMap(descriptiveFieldEntities,relationMap,details, className,info.getDescriptiveFieldMapping(), entityDetails.getEnumDetailsMap());
				details = setDescriptiveFieldOfRelationalEntity(descriptiveFieldEntities, relationMap, details);

				relationMap.values().removeAll(Collections.singleton(null));
				details.setRelationsMap(relationMap);

				details.setSortFieldsMap(info.getSortFieldMapping());

				if(!className.concat("Id").equals(details.getIdClass())) {
					details=updateFieldsListInRelationMap(details);
					details.setPrimaryKeys(entityGeneratorUtils.getPrimaryKeysFromMap(details.getFieldsMap()));
				}

				existingEntities.put(className,details.getEntityTableName().replace("\\\"", ""));
				entityDetailsMap.put(className, details);

				//if(!classNamesList.isEmpty()) {
				generateEnum(destinationPath, packageName, details.getEnumDetailsMap());
				//	}

			}

			if(!info.getUpgrade()) {
				info.setExistingEntities(existingEntities);
			}

			entityDetailsMap = copyEntityDetails(entityDetailsMap);

			String authTable = info.getAuthenticationInfo().getAuthenticationTable();
			Boolean userInput = true;
			if(authTable == null) {
				authTable = "User";
				userInput = false;
			}

			if(classNamesList.contains("FUser")) {
				classNamesList.remove("FUser");
			}

			String [] authEntities = {"Role", "Rolepermission", "Permission", authTable + "permission", authTable + "role", authTable+"preference", "JwtEntity", "Tokenverification"};

			if(!entityDetailsMap.isEmpty())
			{
				if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE) && !StringUtils.isEmpty(info.getAuthenticationInfo().getAuthenticationTable()))
				{
					entityDetailsMap = validateAuthenticationTable(entityDetailsMap, info.getAuthenticationInfo().getAuthenticationTable(), info.getAuthenticationInfo().getAuthenticationType(), info.getAuthenticationInfo().getAuthenticationFieldMapping(), info.getRegistration());
				}
			}
			else
			{
				logHelper.getLogger().error("Invalid Schema. Unable to generate code. ");
				throw new IllegalStateException("Invalid Schema");
			}

			if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
				//if(!userInput) {

				EntityDetails userDetails = entityDetailsMap.get(authTable);
				if(userDetails ==null) {
					userDetails = new EntityDetails();
				}
				EntityDetails authDetail = authData.setAuthenticationTablesInfo(authTable, userDetails, authTable, null, info.getAuthenticationInfo().getAuthenticationType(), info.getReporting(), userInput, descriptiveFieldEntities, compositePrimaryKeyEntities, info.getAuthenticationInfo().getUserOnly());
				if(authDetail != null) {
				entityDetailsMap.put(authTable, authDetail);
				}
				classNamesList.add(authTable);
				//}

				for(String entity : authEntities) {
					if(!classNamesList.contains(entity)) {
						if(!(entity.equals("Tokenverification") && info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.LDAP))) {
							classNamesList.add(entity);
							entityDetailsMap.put(entity,new EntityDetails());
						}
					}
				}
			}

			for (String className : classNamesList) {
				if(!(className.equals("Tokenverification") && info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.LDAP))) {
					if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE) && Arrays.stream(authEntities).anyMatch(className::equalsIgnoreCase)) {
						EntityDetails authDetail = authData.setAuthenticationTablesInfo(className, entityDetailsMap.get(className), authTable, entityDetailsMap.get(authTable), info.getAuthenticationInfo().getAuthenticationType(), info.getReporting(), userInput, descriptiveFieldEntities, compositePrimaryKeyEntities, info.getAuthenticationInfo().getUserOnly());
						if(authDetail != null) {
						entityDetailsMap.put(className, authDetail);
						}
					}

					Map<String, Object> root = buildRootMap(entityDetailsMap.get(className),className, packageName, info.getSchema(), info.getAuthenticationInfo(), info.getReporting(), info.getDatasourceType(), info.getUpgrade(), info.getEntityHistory());
					// Generate Entity based on template
					generateEntityAndIdClass(root, entityDetailsMap.get(className), packageName, destinationPath,compositePrimaryKeyEntities);
				}
			}

			if(!classNamesList.isEmpty()) {
				generateEnum(destinationPath, packageName, entityDetailsMap.get(classNamesList.get(0)).getEnumDetailsMap());
			}
//			if(!classNamesList.isEmpty()) {
//				for(int i=0; i<classNamesList.size();i++) {
//					entityDetailsMap.get(classNamesList.get(i)).setEnumDetailsMap(entityDetailsMap.get(classNamesList.get(i)).getEnumDetailsMap());
//				}
//			}
			generateAbstractEntity(destinationPath, packageName);
			generateByteConverter(destinationPath, packageName);

		} catch (ClassNotFoundException ex) {
			logHelper.getLogger().error("Class Not Found ", ex.getMessage());
		}

		if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE) && info.getReporting())
		{
			reportingGenerator.generateReportingEntitities(destinationPath,packageName,info, entityDetailsMap);

		}

		entityGeneratorUtils.deleteDirectory(destinationPath + "/" + tempPackageName.replaceAll("\\.", "/"));
		conn.close();
		return entityDetailsMap;
	}

	public Map<String,EntityDetails> copyEntityDetails(Map<String, EntityDetails> entityDetailsMap) {

		Map<String, EntityDetails>  newEntityDetails = new HashMap<String, EntityDetails>();
		newEntityDetails.putAll(entityDetailsMap);
		for(Map.Entry<String, EntityDetails> dd : newEntityDetails.entrySet()) {

			Map<String, FieldDetails> descMap = entityDetailsMap.get(dd.getKey()).getEntitiesDescriptiveFieldMap();
			Map<String, FieldDetails> newDescMap = new HashMap<String, FieldDetails>();
			newDescMap.putAll(descMap);
			for(Map.Entry<String, FieldDetails> des : descMap.entrySet()) {

				if(des.getKey().toLowerCase().contains("fuser")) {

					String oldKey = des.getKey();
					String newKey = oldKey.toLowerCase().replace("fuser", "user");
					newDescMap.put(newKey, newDescMap.remove(oldKey));
				}
			}

			Map<String, FieldDetails> fieldsmap = entityDetailsMap.get(dd.getKey()).getFieldsMap();
			//List<String> exclude = new ArrayList<String>();
			Map<String, FieldDetails> newFieldsMap = new HashMap<String, FieldDetails>();
			newFieldsMap.putAll(fieldsmap);
			for(Map.Entry<String, FieldDetails> ff : fieldsmap.entrySet()) {

				if(ff.getKey().toLowerCase().contains("fuser")) {
					ff.getValue().setFieldType(ff.getValue().getFieldType().replace("FUser", "User"));
					ff.getValue().setFieldName(ff.getValue().getFieldName().replace("fuser", "user"));

					String oldKey = ff.getKey();
					String newKey = oldKey.replace("fuser", "user");
					newFieldsMap.put(newKey, newFieldsMap.remove(oldKey));
				}
			}

			entityDetailsMap.get(dd.getKey()).setFieldsMap(newFieldsMap);

			Map<String, RelationDetails> relationsmap = entityDetailsMap.get(dd.getKey()).getRelationsMap();
			Map<String, RelationDetails> newRelationsMap = new HashMap<String, RelationDetails>();
			newRelationsMap.putAll(relationsmap);

			for(Map.Entry<String, RelationDetails> rr : relationsmap.entrySet()) {

				if(rr.getKey().toLowerCase().contains("fuser")) {

					rr.getValue().setcName(rr.getValue().getcName().replace("FUser", "User"));
					rr.getValue().seteName(rr.getValue().geteName().replace("FUser", "User"));
					rr.getValue().seteModuleName(rr.getValue().geteModuleName().replace("f-user", "user"));
					if(rr.getValue().getfName() !=null) { 
						rr.getValue().setfName(rr.getValue().getfName().replace("fuser", "user"));
					}
					for(FieldDetails f : rr.getValue().getfDetails()) {
						f.setFieldName(f.getFieldName().replace("fuser", "user"));
						f.setFieldType(f.getFieldType().replace("FUser", "User"));
						if(f.getDescription() !=null) {
							f.setDescription(f.getDescription().replace("fuser", "user"));
						}
					}

					for(JoinDetails j : rr.getValue().getJoinDetails()) {
						if(j.getJoinColEntityName() !=null) {
							j.setJoinColEntityName(j.getJoinColEntityName().replace("FUser", "User"));
						}
						if(j.getJoinColSetFieldName() !=null) {
							j.setJoinColSetFieldName(j.getJoinColSetFieldName().replace("fuser", "user"));
						}
						if(j.getJoinColumn() !=null ) {
							j.setJoinColumn(j.getJoinColumn().replace("fuser", "user"));
						}
						if(j.getJoinEntityName() !=null ) {
							j.setJoinEntityName(j.getJoinEntityName().replace("FUser", "User"));
						}
						if(j.getMappedBy() !=null) {
							j.setMappedBy(j.getMappedBy().toLowerCase().replace("fuser", "user"));
						}
					}

					if(rr.getValue().getJoinTable() !=null) {
						rr.getValue().setJoinTable(rr.getValue().getJoinTable().replace("FUser", "User"));
					}

					String oldKey = rr.getKey();
					String newKey = oldKey.replace("FUser", "User");
					newRelationsMap.put(newKey, newRelationsMap.remove(oldKey));
					//exclude.add(oldKey);
				}
			}

			entityDetailsMap.get(dd.getKey()).setRelationsMap(newRelationsMap);

			if(dd.getKey().toLowerCase().contains("fuser")) {
				String oldKey = dd.getKey();
				String newKey = oldKey.replace("FUser", "User");
				entityDetailsMap.put(newKey, entityDetailsMap.remove(oldKey));
			}
		}

		return entityDetailsMap;
	}

	public Map<String,FieldDetails> findAndSetDescriptiveField(Map<String,FieldDetails> descriptiveFieldEntities, RelationDetails relationDetails, Map<String, String> descriptiveFields, Map<String, EnumDetails> enumDetails) throws InvalidInputException {
		FieldDetails descriptiveField = null;

		descriptiveField = userInput.getEntityDescriptionField(relationDetails.geteName(), relationDetails.getfDetails(),descriptiveFields, enumDetails);
		if(descriptiveField == null)
		{
			logHelper.getLogger().error("Descriptive Field mappinng is not valid. Entity " + relationDetails.geteName() +
					" descriptive field " + descriptiveFields.get(relationDetails.geteName()));

			throw new InvalidInputException("Descriptive Field mappinng is not valid");
		}
		descriptiveField.setDescription(relationDetails.getfName().concat("DescriptiveField"));
		descriptiveFieldEntities.put(relationDetails.getfName(),descriptiveField);

		return descriptiveFieldEntities;
	}

	public EntityDetails setDescriptiveFieldsAndJoinColumnsInEntityDetailsMap(Map<String,FieldDetails> descriptiveFieldEntities,Map<String, RelationDetails> relationMap,EntityDetails details,String className, Map<String,String> descriptiveFields, Map<String, EnumDetails> enumDetails) throws InvalidInputException
	{
		List<String> compositePrimaryKeyEntities= details.getCompositeKeyClasses();
		// Get parent descriptive fields from user
		for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) {

			if(entry.getValue().getRelation().equals("OneToOne") && !entry.getValue().getIsParent())
			{            
				if(identifyOneToOneRelationContainsPrimaryKeys(entry.getValue().getfDetails(),details.getPrimaryKeys(),entry.getValue().getJoinDetails())) {
					details.setIdClass(entry.getValue().geteName().concat("Id"));
				}

				//get and set descriptive field
				if(!(descriptiveFieldEntities.containsKey(entry.getValue().geteName()))) {
					descriptiveFieldEntities = findAndSetDescriptiveField(descriptiveFieldEntities,entry.getValue(),descriptiveFields, enumDetails);
				}

				//if child id class not exists update join columns
				if(className.concat("Id") != details.getIdClass() && compositePrimaryKeyEntities.contains(details.getIdClass())) {
					details = updateJoinColumnName(details,entry.getValue());
				}

			}
			else if(entry.getValue().getRelation().equals(MANY_TO_ONE))
			{
				if(!(descriptiveFieldEntities.containsKey(entry.getValue().geteName())))
				{
					descriptiveFieldEntities = findAndSetDescriptiveField(descriptiveFieldEntities,entry.getValue(),descriptiveFields, enumDetails);
				}
			}
		}

		details.setEntitiesDescriptiveFieldMap(descriptiveFieldEntities);
		return details;
	}

	public EntityDetails setDescriptiveFieldOfRelationalEntity(Map<String,FieldDetails> descriptiveFieldEntities,Map<String, RelationDetails> relationMap,EntityDetails details) 
	{
		for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) {

			for(Map.Entry<String,FieldDetails> descriptive : descriptiveFieldEntities.entrySet()) {
				if(descriptive.getKey().equals(entry.getValue().getfName()))
				{
					List<JoinDetails> joinDetails = entry.getValue().getJoinDetails();
					for (JoinDetails j : joinDetails)
					{
						if(j.getJoinEntityName().equals(entry.getValue().geteName()))
						{
							j.setDescriptiveCol(descriptive.getValue().getFieldName());
							j.setDescriptiveColType(descriptive.getValue().getFieldType());
						}
					}

					entry.getValue().setJoinDetails(joinDetails);
				}
			}
		}

		return details;
	}

	public boolean identifyOneToOneRelationContainsPrimaryKeys(List<FieldDetails> fDetails, Map<String,String> primaryKeysMap,List<JoinDetails> joinDetailsList)
	{
		List<String> relationEntityPrimaryKeys = entityGeneratorUtils.getPrimaryKeysFromList(fDetails);
		List<String> entityPrimaryKeys = new ArrayList<String>();
		for(String key: primaryKeysMap.keySet()) {
			entityPrimaryKeys.add(key);
		}

		if(entityPrimaryKeys.size()>1)
		{
			for(JoinDetails jDetails : joinDetailsList)
			{
				if(relationEntityPrimaryKeys.contains(jDetails.getReferenceColumn()) && entityPrimaryKeys.contains(jDetails.getReferenceColumn()))
				{
					return true;
				}
			}
		}

		return false;
	}

	public EntityDetails updateFieldsListInRelationMap(EntityDetails entityDetails)
	{
		Map<String, RelationDetails> relationMap= entityDetails.getRelationsMap();
		for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) {

			if(entry.getValue().getRelation().equals(ONE_TO_ONE) && entry.getValue().getIsParent())
			{
				for(JoinDetails jdetail : entry.getValue().getJoinDetails())
				{
					if(entry.getValue().getfDetails().size() >1)
					{
						for(FieldDetails fdetail : entry.getValue().getfDetails()) {
							if(fdetail.getFieldName().equalsIgnoreCase(jdetail.getJoinColumn()))
							{
								fdetail.setFieldName(jdetail.getReferenceColumn());
							}
						}
					}

				}
			}
		}

		return entityDetails;
	}

	public EntityDetails updateJoinColumnName(EntityDetails entityDetails, RelationDetails relationdetails)
	{
		Map<String, FieldDetails> fieldsMap= entityDetails.getFieldsMap();

		for(JoinDetails str : relationdetails.getJoinDetails())
		{
			if(fieldsMap.containsKey(str.getJoinColumn()) && !str.getJoinColumn().equalsIgnoreCase(str.getReferenceColumn()))
			{
				FieldDetails fieldDetails = fieldsMap.get(str.getJoinColumn());
				if(fieldDetails.getRelationFieldName().isEmpty() || fieldDetails.getRelationFieldName() == null )
				{
					fieldDetails.setRelationFieldName(fieldDetails.getFieldName());
				}
				fieldDetails.setFieldName(str.getReferenceColumn());
				fieldsMap.put(str.getJoinColumn(), fieldDetails);
			}

		}

		return entityDetails;
	}

	public Map<String,EntityDetails> validateAuthenticationTable(Map<String,EntityDetails> entityDetailsMap, String authenticationTable, AuthenticationType authenticationType, Map<String, String> authFieldMapping, Boolean registration) throws InvalidInputException
	{
		Boolean isTableExits=false;
		if(entityDetailsMap!=null)
		{
			if(entityDetailsMap.containsKey(authenticationTable)) {
				isTableExits=true;
			}
			if(!isTableExits)
			{
				logHelper.getLogger().error(" INVALID AUTHORIZATION SCHEMA ");
				throw new InvalidInputException("INVALID AUTHORIZATION SCHEMA");
			}

			return getAuthenticationTableFieldsMapping(entityDetailsMap, authenticationTable, authenticationType, authFieldMapping, registration);
		}
		return entityDetailsMap;
	}

	public Map<String,FieldDetails> displayAuthFieldsAndGetMapping(Map<String,FieldDetails> authFields, List<FieldDetails> fieldsList, Map<String,String> authFieldsMapping) throws InvalidInputException
	{
		for(Map.Entry<String,FieldDetails> authFieldsEntry: authFields.entrySet())
		{
			FieldDetails selected = new FieldDetails();
			for(Map.Entry<String,String> authMapping: authFieldsMapping.entrySet())
			{
				if(authMapping.getKey().toLowerCase().equals(authFieldsEntry.getKey().toLowerCase()))
				{
					for (FieldDetails f : fieldsList) {
						if(f.getFieldName().equals(authMapping.getValue()))
						{
							selected = f;
						}
					}
				}

			}
			if(selected.getFieldName() == null || selected.getFieldName().isEmpty())
			{
				throw new InvalidInputException("Authentication field mapping is not valid");
			}
			String type = "String";
			Boolean isInValidField = !selected.getFieldType().equalsIgnoreCase(type) || selected.getIsNullable();

			if(authFieldsEntry.getKey().equals("IsActive"))  
			{
				type= "Boolean";   
				isInValidField = !selected.getFieldType().equalsIgnoreCase(type);
			}

			if(authFieldsEntry.getKey().equals("IsEmailConfirmed"))  
			{
				type= "Boolean";   
				isInValidField = !selected.getFieldType().equalsIgnoreCase(type);
			}


			if(isInValidField)
				throw new InvalidInputException("Authentication field mapping is not valid");

			authFields.replace(authFieldsEntry.getKey(), selected);
		}
		return authFields;
	}

	public List<FieldDetails> getFieldsList(EntityDetails details)
	{
		String[] types = {"long", "short", "integer", "double", "string", "timestamp", "boolean", "date" , "java.sql.Time"};
		List<FieldDetails> fieldsList = new ArrayList<>();
		for(Map.Entry<String,FieldDetails> fieldsEntry: details.getFieldsMap().entrySet())
		{
			if (Arrays.stream(types).anyMatch(fieldsEntry.getValue().getFieldType()::equalsIgnoreCase))
				fieldsList.add(fieldsEntry.getValue());
		}

		return fieldsList;
	}

	public Map<String,EntityDetails> getAuthenticationTableFieldsMapping(Map<String,EntityDetails> entityDetails, String authenticationTable, AuthenticationType authenticationType, Map<String, String> authFieldMapping, Boolean registration) throws InvalidInputException
	{
		Map<String,FieldDetails> authFields=new HashMap<String, FieldDetails>();
		authFields.put("UserName", null);

		if(authenticationType.equals(AuthenticationType.DATABASE))
		{
			authFields.put("IsActive", null);
			if(registration) {
				authFields.put("IsEmailConfirmed", null);
			}
			authFields.put("Password", null);
			authFields.put("EmailAddress", null);
		}

		for(Map.Entry<String,EntityDetails> entry: entityDetails.entrySet())
		{
			if(entry.getKey().equals(authenticationTable))
			{
				List<FieldDetails> fieldsList = getFieldsList(entry.getValue());
				authFields= displayAuthFieldsAndGetMapping(authFields, fieldsList, authFieldMapping);
				entry.getValue().setAuthenticationFieldsMap(authFields);
			}
		}
		return entityDetails;
	}

	//		public Map<String, Object> getAuthenticationEntitiesTemplates(String templatePath, String authenticationTable,AuthenticationType authenticationType) {
	//
	//			List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(templatePath);
	//			filesList = codeGeneratorUtils.replaceFileNames(filesList, templatePath);
	//
	//			Map<String, Object> templates = new HashMap<>();
	//
	//			for (String filePath : filesList) {
	//				String outputFileName = filePath.substring(0, filePath.lastIndexOf('.'));
	//
	//				if(!(authenticationType.equals(AuthenticationType.OIDC) && outputFileName.contains("JwtEntity")))
	//				{
	//					if(authenticationTable==null )
	//					{
	//						templates.put(filePath, outputFileName);
	//					}
	//					else
	//					{
	//						if((outputFileName.toLowerCase().contains("userpreference") || outputFileName.toLowerCase().contains("userpermission") || outputFileName.toLowerCase().contains("userrole")))
	//						{
	//							outputFileName = outputFileName.replace("User", authenticationTable);
	//							outputFileName = outputFileName.replace("user", authenticationTable.toLowerCase());
	//						} 
	//
	//						if(!(outputFileName.toLowerCase().contains("user") && !(outputFileName.toLowerCase().contains(authenticationTable.toLowerCase().concat("permission"))
	//								|| outputFileName.toLowerCase().contains(authenticationTable.toLowerCase().concat("role")) || outputFileName.toLowerCase().contains(authenticationTable.toLowerCase().concat("preference")))))
	//						{ 	
	//
	//							templates.put(filePath, outputFileName);
	//						}
	//					}
	//				}
	//
	//			}
	//
	//			return templates;
	//		}

	//		public Map<String, Object> getAuthenticationEntitiesTemplatesForUserGroupCase(String templatePath, String authenticationTable) {
	//			List<String> filesList = codeGeneratorUtils.readFilesFromDirectory(templatePath);
	//			filesList = codeGeneratorUtils.replaceFileNames(filesList, templatePath);
	//
	//			Map<String, Object> templates = new HashMap<>();
	//
	//			for (String filePath : filesList) {
	//				String outputFileName = filePath.substring(0, filePath.lastIndexOf('.'));
	//
	//				if(!(outputFileName.toLowerCase().contains("userrole") || outputFileName.toLowerCase().contains("userpermission")))
	//				{ 		
	//					if(authenticationTable !=null )
	//					{
	//						if(outputFileName.toLowerCase().contains("userpreference")) {
	//							outputFileName = outputFileName.replace("User", authenticationTable);
	//							outputFileName = outputFileName.replace("user", authenticationTable.toLowerCase());
	//						}
	//						if(!outputFileName.contains("UserEntity"))
	//						{
	//							templates.put(filePath, outputFileName);
	//						}
	//
	//					}
	//					else {
	//						templates.put(filePath, outputFileName);
	//					}
	//				}
	//			}
	//
	//			return templates;
	//		}

	//	public void generateAutheticationEntities(Map<String,EntityDetails> entityDetails, String schemaName, String packageName,
	//			String destPath, AuthenticationInfo authenticationInfo, Boolean reporting, String datasourceType) {
	//
	//		EntityDetails details = new EntityDetails();
	//		Map<String,EntityDetails> eDetails = new HashMap<String, EntityDetails>();
	//		eDetails.put("Role", getRoleTableInfo(details, authenticationInfo.getAuthenticationTable()));
	//		
	//		eDetails.put("Permission", getPermissionTableInfo(details, authenticationInfo.getAuthenticationTable()));
	//		
	//		Map<String, Object> root = buildRootMap(entityDetails.get(authenticationInfo.getAuthenticationTable()), authenticationInfo.getAuthenticationTable(), packageName, schemaName, authenticationInfo, reporting, datasourceType);
	//
	//		String destinationFolder = destPath + "/" + packageName.replaceAll("\\.", "/") + "/domain/model";
	//		Map<String, Object> templates = new HashMap<String, Object>();
	//
	//		if(authenticationInfo.getAuthenticationType().equals(AuthenticationType.DATABASE) || 
	//				(!authenticationInfo.getAuthenticationType().equals(AuthenticationType.DATABASE) && authenticationInfo.getUserOnly()))
	//		{
	//			templates = getAuthenticationEntitiesTemplates(ENTITIES_TEMPLATE_FOLDER, authenticationInfo.getAuthenticationTable(), authenticationInfo.getAuthenticationType());
	//
	//		}
	//		else if(!authenticationInfo.getAuthenticationType().equals(AuthenticationType.DATABASE) && !authenticationInfo.getUserOnly())
	//		{
	//			templates = getAuthenticationEntitiesTemplatesForUserGroupCase(ENTITIES_TEMPLATE_FOLDER, authenticationInfo.getAuthenticationTable());
	//		}
	//		codeGeneratorUtils.generateFiles(templates, root, destinationFolder,ENTITIES_TEMPLATE_FOLDER);
	//
	//	}

	//		public void generateAutheticationEntities(Map<String,EntityDetails> details, String schemaName, String packageName,
	//				String destPath, AuthenticationInfo authenticationInfo, Boolean reporting, String datasourceType) {
	//
	//			Map<String, Object> root = buildRootMap(details.get(authenticationInfo.getAuthenticationTable()), authenticationInfo.getAuthenticationTable(), packageName, schemaName, authenticationInfo, reporting, datasourceType);
	//
	//			String destinationFolder = destPath + "/" + packageName.replaceAll("\\.", "/") + "/domain/model";
	//			Map<String, Object> templates = new HashMap<String, Object>();
	//
	//			if(authenticationInfo.getAuthenticationType().equals(AuthenticationType.DATABASE) || 
	//					(!authenticationInfo.getAuthenticationType().equals(AuthenticationType.DATABASE) && authenticationInfo.getUserOnly()))
	//			{
	//				templates = getAuthenticationEntitiesTemplates(ENTITIES_TEMPLATE_FOLDER, authenticationInfo.getAuthenticationTable(), authenticationInfo.getAuthenticationType());
	//
	//			}
	//			else if(!authenticationInfo.getAuthenticationType().equals(AuthenticationType.DATABASE) && !authenticationInfo.getUserOnly())
	//			{
	//				templates = getAuthenticationEntitiesTemplatesForUserGroupCase(ENTITIES_TEMPLATE_FOLDER, authenticationInfo.getAuthenticationTable());
	//			}
	//			codeGeneratorUtils.generateFiles(templates, root, destinationFolder,ENTITIES_TEMPLATE_FOLDER);
	//
	//		}

	public Map<String, Object> buildRootMap(EntityDetails entityDetails, String className, String packageName, String schemaName, AuthenticationInfo authenticationInfo,
			Boolean reporting, String datasourceType, Boolean upgrade, Boolean history)
	{
		Map<String, Object> root = new HashMap<>();
		Boolean includeSharing = Boolean.parseBoolean(env.getProperty("fastCode.reporting.includeSharing").toString());;
		if(className !=null)
		{
			String entityClassName = className;
			//			if(!className.contains("Entity")) {
			//				entityClassName = className.concat("Entity");
			//			}
			root.put(ENTITY_CLASS_NAME, entityClassName); 
			root.put(CLASS_NAME, className);
		} 

		//		for(EnumDetails ed : entityDetails.getEnumDetailsMap().values()) {
		//			if(ed.getEnumTable().equalsIgnoreCase(className)) {
		//				root.put(ENUM_NAME, ed.getEnumName());
		//				root.put(ENUM_VALUES, ed.getEnumValues());
		//			}
		//		}
		root.put(ENUM_DETAILS, entityDetails.getEnumDetailsMap());
		root.put(DB_NAME, datasourceType);
		root.put(REPORTING_MODULE, reporting);
		root.put(HISTORY, history);
		root.put(PACKAGE_NAME, packageName);  
		root.put(COMMON_MODULE_PACKAGE, packageName.concat(COMMONS));
		root.put(SCHEMA_NAME, schemaName);
		root.put(UPGRADE, upgrade);
		root.put(USER_ONLY, authenticationInfo.getUserOnly());
		root.put(AUTHENTICATION_TYPE,authenticationInfo.getAuthenticationType().getName());
		root.put(INCLUDE_SHARING, includeSharing);
		if(authenticationInfo.getAuthenticationTable()!=null) {
			root.put(USER_INPUT,"true");
			root.put(AUTHENTICATION_TABLE, authenticationInfo.getAuthenticationTable());
		}
		else 
		{ 
			root.put(USER_INPUT,null); 
			root.put(AUTHENTICATION_TABLE, "User");	
		}

		if(entityDetails != null)
		{
			if(entityDetails.getIdClass() != null) {
			root.put(ID_CLASS, entityDetails.getIdClass());
			root.put(ID_CLASS_NAME, entityDetails.getIdClass().substring(0, entityDetails.getIdClass().length()-2));
			}
			root.put(TABLE_NAME, entityDetails.getEntityTableName());
			root.put(COMPOSITE_KEY_CLASSES,entityDetails.getCompositeKeyClasses());

			Map<String, FieldDetails> sortedMap = new TreeMap<String, FieldDetails>(String.CASE_INSENSITIVE_ORDER);
			sortedMap.putAll(entityDetails.getFieldsMap());

			root.put(FIELDS, sortedMap);
			root.put(AUTHENTICATION_FIELDS, entityDetails.getAuthenticationFieldsMap());

			Map<String, RelationDetails> sortedRelationsMap = new TreeMap<String, RelationDetails>(String.CASE_INSENSITIVE_ORDER);
			sortedRelationsMap.putAll(entityDetails.getRelationsMap());

			root.put(RELATIONSHIP, sortedRelationsMap);
			root.put(DESCRIPTIVE_FIELD, entityDetails.getEntitiesDescriptiveFieldMap());

			Map<String, String> primarykeys = new HashMap<String,String>();
			for(Map.Entry<String, String> pk : entityDetails.getPrimaryKeys().entrySet()) {
				if(codeGeneratorUtils.getSupportedTypesList().contains(pk.getValue())) {
					primarykeys.put(pk.getKey(), pk.getValue());
				}
			}

			root.put(PRIMARY_KEYS, primarykeys);

			Map<String, String> primaryKeyAnnotation = new HashMap<>();
			for(Map.Entry<String, FieldDetails> map : entityDetails.getFieldsMap().entrySet())
			{
				if(map.getValue().getIsPrimaryKey() && codeGeneratorUtils.getSupportedTypesList().contains(map.getValue().getFieldType()))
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

		}

		return root;
	}

	public void generateEntityAndIdClass(Map<String, Object> root, EntityDetails details, String packageName,
			String destPath, List<String> compositePrimaryKeyEntities) {

		String className = root.get(CLASS_NAME).toString();
		String authSchema = root.get(AUTHENTICATION_TABLE).toString();
		String authType = root.get(AUTHENTICATION_TYPE).toString();
		Boolean userOnly = Boolean.valueOf(root.get(USER_ONLY).toString());
		String destinationFolder = destPath + "/" + packageName.replaceAll("\\.", "/");
		Boolean isAuthorizationSchema = className.equalsIgnoreCase(authSchema) || className.equalsIgnoreCase("Role") || className.equalsIgnoreCase("Permission") || className.equalsIgnoreCase("Rolepermission") || className.equalsIgnoreCase(authSchema + "permission") || className.equalsIgnoreCase(authSchema + "role") || className.equalsIgnoreCase(authSchema + "preference") || className.equalsIgnoreCase("tokenverification") || className.equalsIgnoreCase("jwtentity");
		if(isAuthorizationSchema && !authType.equalsIgnoreCase(AuthenticationType.NONE.getName())) {
			destinationFolder = destinationFolder + "/domain/core/authorization/"+className.toLowerCase();
		}
		else if(className.equalsIgnoreCase("File")) {
			destinationFolder = destinationFolder + "/addons/docmgmt/domain/"+ className.toLowerCase();
		}
		else {
			destinationFolder = destinationFolder + "/domain/core/"+ className.toLowerCase();
		}
		new File(destinationFolder).mkdirs();

		if(!(authType.equalsIgnoreCase(AuthenticationType.LDAP.getName()) && !userOnly  && className.equalsIgnoreCase(authSchema + "role"))) {
			{
				generateEntity(root, destinationFolder);
				
				if(!className.equalsIgnoreCase(authSchema.toString()+"preference") ) {
					String idClassName = details.getIdClass().substring(0,details.getIdClass().lastIndexOf("Id"));
					if (compositePrimaryKeyEntities.contains(idClassName) && root.get(CLASS_NAME).toString().equals(idClassName)) {
						generateIdClass(root, destinationFolder);
					}
				}
			}
		}

	} 

	public void generateEntity(Map<String, Object> root, String destPath) {
		new File(destPath).mkdirs();
		codeGeneratorUtils.generateFiles(entityGeneratorUtils.getEntityTemplate(root.get(CLASS_NAME).toString()), root, destPath,TEMPLATE_FOLDER);
	}

	public void generateEnum(String destPath, String packageName, Map<String, EnumDetails> enumDetailsMap) {

		Map<String, Object> root = new HashedMap();
		root.put(PACKAGE_NAME, packageName);  

		destPath = destPath + "/" + packageName.replaceAll("\\.", "/") + "/domain/core";
		new File(destPath).mkdirs();
		for(EnumDetails ed : enumDetailsMap.values()) {
			root.put(ENUM_NAME, ed.getEnumName());
			root.put(ENUM_VALUES, ed.getEnumValues());

			codeGeneratorUtils.generateFiles(entityGeneratorUtils.getEnumTemplate(root.get(ENUM_NAME).toString()), root, destPath, TEMPLATE_FOLDER);
		}

		codeGeneratorUtils.generateFiles(entityGeneratorUtils.getAbstractEnumTemplate(), root, destPath, TEMPLATE_FOLDER);
	}

	public void generateAbstractEntity(String destPath, String packageName) {

		destPath = destPath + "/" + packageName.replaceAll("\\.", "/") + "/domain/core/abstractentity";

		Map<String, Object> root = new HashMap<String, Object>();
		root.put(PACKAGE_NAME, packageName);
		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("entityTemplate/AbstractEntity.java.ftl", "AbstractEntity.java");

		new File(destPath).mkdirs();
		codeGeneratorUtils.generateFiles(backEndTemplate, root, destPath,TEMPLATE_FOLDER);

	}

	public void generateByteConverter(String destPath, String packageName) {

		destPath = destPath + "/" + packageName.replaceAll("\\.", "/") + "/domain/core";

		Map<String, Object> root = new HashMap<String, Object>();
		root.put(PACKAGE_NAME, packageName);
		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("backendTemplates/entities/ByteArrayConverter.java.ftl", "ByteArrayConverter.java");

		new File(destPath).mkdirs();
		codeGeneratorUtils.generateFiles(backEndTemplate, root, destPath, TEMPLATE_FOLDER);

	}

	public void generateIdClass(Map<String, Object> root, String destPath) {
		new File(destPath).mkdirs();
		codeGeneratorUtils.generateFiles(entityGeneratorUtils.getIdClassTemplate(root.get(CLASS_NAME).toString()), root, destPath,TEMPLATE_FOLDER);
	}

}
