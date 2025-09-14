package com.fastcode.entitycodegen;

import static com.fastcode.codegen.CodegenConstants.PERMISSION_ROLEPERMISSION;
import static com.fastcode.codegen.CodegenConstants.ROLEPERMISSION_PERMISSION;
import static com.fastcode.codegen.CodegenConstants.ROLEPERMISSION_ROLE;
import static com.fastcode.codegen.CodegenConstants.ROLE_ROLEPERMISSION;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.google.common.base.CaseFormat;

import liquibase.pro.packaged.au;

@Component
public class AuthenticationTablesData {

	@Autowired
	EntityGeneratorUtils entityGeneratorUtils;

	public EntityDetails setAuthenticationTablesInfo(String className,EntityDetails details, String authTable, EntityDetails authDetails,
			AuthenticationType authType, Boolean reporting, Boolean userInput, Map<String,FieldDetails> descriptiveFieldEntities,
			List<String> compositePrimaryKeyEntities, Boolean userOnly)
	{

		if(className.equals("Role"))
			details = getRoleTableInfo(details, authTable, authType, userOnly);
		if(className.equals("Permission"))
			details = getPermissionTableInfo(details, authTable);
		if(className.equals("Rolepermission"))
			details = getRolePermissionTableInfo(details,authTable, authType, userOnly);
		if(className.equals(authTable + "permission"))
			details = getUserPermissionTableInfo(details, authTable, authDetails, userInput, descriptiveFieldEntities.get(authTable));
		
	
		if(className.equals(authTable + "role")) {
			if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
				details = getUserRoleTableInfo(details, authTable, authDetails, userInput, descriptiveFieldEntities.get(authTable), authType, userOnly);
		    }
			else return null;
		}
		
		if(className.equals(authTable))
			details = getUserTableInfo(details, authTable, authType, reporting, userInput, userOnly);
		if(className.equals(authTable + "preference"))
			details = getUserpreferenceTableInfo(details, authTable, authDetails, userInput, descriptiveFieldEntities.get(authTable));
		if(className.equals("Tokenverification"))
			details = getTokenVerificationTableInfo(details, authTable, authDetails);
		if(className.equals("JwtEntity"))
			details = getJwtEntityTableInfo(details, authTable);

		if(authDetails !=null && authDetails.getAuthenticationFieldsMap() !=null) {
			details.setAuthenticationFieldsMap(authDetails.getAuthenticationFieldsMap());
		}

		Map<String, String> sortedMap = new TreeMap<String, String>(String.CASE_INSENSITIVE_ORDER);
		sortedMap.putAll(entityGeneratorUtils.getPrimaryKeysFromMap(details.getFieldsMap()));
		details.setPrimaryKeys(sortedMap);

		if(details.getPrimaryKeys().size() > 1 )
		{
			if(!compositePrimaryKeyEntities.contains(className)) {
				compositePrimaryKeyEntities.add(className);
			}
		}
		details.setCompositeKeyClasses(compositePrimaryKeyEntities);
		details.setEntitiesDescriptiveFieldMap(descriptiveFieldEntities);
		return details;
	}

	public EntityDetails getJwtEntityTableInfo(EntityDetails details, String authTable)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		details.setEntityTableName("jwt_entity");
		details.setIdClass("JwtEntityId");
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field = new FieldDetails("id", null, "Long", true, false, true, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("userName", "user_name", "String", false, false, false, 32, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("authorizationToken", "authorization_token", "String", false, false, false, 0, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("authenticationToken", "authentication_token", "String", false, true, false, 0, null, null, null, null);
		fieldsList.add(field);

		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		details.setFieldsMap(fields);
		return details;
	}

	public List<FieldDetails> getRoleFields(String authTable, AuthenticationType authType, Boolean userOnly) {
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field = new FieldDetails("id", null, "Long", true, false, true, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("name", null, "String", false, false, false, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("displayName", "display_name", "String", false, false, false, 255, "roleDescriptiveField", null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("rolepermissions", null, "Rolepermission", false, true, false, 255, null, null, null, null);
		fieldsList.add(field);
		if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
			field = new FieldDetails(StringUtils.uncapitalize(authTable) + "roles", null, authTable + "role", false, true, false, 255, null, null, null, null);
			fieldsList.add(field);
		}

		return fieldsList;
	}

	public FieldDetails getRoleDescriptiveField() {

		return new FieldDetails("displayName", "display_name", "String", false, false, false, 255, "roleDescriptiveField", null, null, null);

	}

	public FieldDetails getPermissionDescriptiveField() {

		return new FieldDetails("displayName", "display_name", "String", false, false, false, 255, "permissionDescriptiveField", null, null, null);
	}

	public FieldDetails getUserDescriptiveField() {

		return new FieldDetails("userName", "user_name", "String", false, false, false, 32, "userDescriptiveField", null, null, null);
	}

	public FieldDetails getCustomUserDescriptiveField(String userName, String authTable) {

		return new FieldDetails(userName, CaseFormat.LOWER_CAMEL.to(CaseFormat.LOWER_UNDERSCORE, userName), "String", false, false, false, 32, StringUtils.uncapitalize(authTable)+"DescriptiveField", null, null, null);
	}

	public EntityDetails getRoleTableInfo(EntityDetails details, String authTable, AuthenticationType authType, Boolean userOnly)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		details.setEntityTableName("role");
		details.setIdClass("RoleId");

		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getRoleFields(authTable, authType, userOnly);

		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		details.setFieldsMap(fields);
		details.setRelationsMap(getRoleRelations(relations, authTable, fieldsList, authType, userOnly));
		Map<String,FieldDetails> descriptiveField = new HashMap<String, FieldDetails>();
		descriptiveField.put("role", fields.get("displayName"));
		details.setEntitiesDescriptiveFieldMap(descriptiveField);

		return details;
	}

	public Map<String, RelationDetails> getRoleRelations(Map<String, RelationDetails> relations, String authTable, List<FieldDetails> fieldsList,
			AuthenticationType authType, Boolean userOnly) {

		final String ROLE_USERROLE = "Role-" + authTable+"role";
		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(ROLE_ROLEPERMISSION, false);
		checkRelationExists.put(ROLE_USERROLE, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();
		if(relations !=null  && !relations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : relations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().contains(ROLE_ROLEPERMISSION)) {
					checkRelationExists.put(ROLE_ROLEPERMISSION, true);
					joinDetails = new JoinDetails("roleId", "role_id", "Long", "displayName", "String", "Role", "rolepermission", false, "id", "id", "Long", "role", "rolepermission", false);
					list.add(joinDetails);

					relation = new RelationDetails("Role", "OneToMany", "rolepermission", "Rolepermission", "role-permission", "rolepermissions", true, list, fieldsList);

					rel.setValue(relation);
				}
				if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {

					if(rel.getKey().contains(ROLE_USERROLE)) {
						checkRelationExists.put(ROLE_USERROLE, true);

						joinDetails = new JoinDetails("roleId", "role_id", "Long", "displayName", "String", "role", StringUtils.uncapitalize(authTable) + "role", true, "id", "id", "Long", "role", authTable.toLowerCase() + "role", false);
						list.add(joinDetails);
						relation = new RelationDetails("Role", "OneToMany", StringUtils.uncapitalize(authTable)+"role", authTable + "role", StringUtils.uncapitalize(authTable)+ "-role", StringUtils.uncapitalize(authTable)+ "roles", false, list, fieldsList);

						rel.setValue(relation);

					}
				}

			}
		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {

			list = new ArrayList<JoinDetails>();
			if(item.getKey().equals(ROLE_ROLEPERMISSION) && !item.getValue()) {

				joinDetails = new JoinDetails("roleId", "role_id", "Long", "displayName", "String", "Role", "rolepermission", false, "id", "id", "Long", "role", "rolepermission", false);
				list.add(joinDetails);

				relation = new RelationDetails("Role", "OneToMany", "rolepermission", "Rolepermission", "role-permission", "rolepermissions", true, list, fieldsList);
				relations.put(ROLE_ROLEPERMISSION,relation);

			}
			if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
				if(item.getKey().equals(ROLE_USERROLE) && !item.getValue()) {
					joinDetails = new JoinDetails("roleId", "role_id", "Long", "displayName", "String", "role", StringUtils.uncapitalize(authTable) + "role", true, "id", "id", "Long", "role", authTable.toLowerCase() + "role", false);
					list.add(joinDetails);

					relation = new RelationDetails("Role", "OneToMany",StringUtils.uncapitalize(authTable)+"role", authTable + "role", StringUtils.uncapitalize(authTable) + "-role", StringUtils.uncapitalize(authTable)+ "roles", false, list, fieldsList);
					relations.put(ROLE_USERROLE,relation);
				} 
			}
		}

		return relations;
	}

	public List<FieldDetails> getPermissionFields(String authTable) {
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field = new FieldDetails("id", null, "Long", true, false, true, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("name", null, "String", false, false, false, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("displayName", "display_name", "String", false, false, false, 255, "permissionDescriptiveField", null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("rolepermissions", null, "Rolepermission", false, true, false, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails(StringUtils.uncapitalize(authTable) + "permissions", null, authTable + "permission", false, true, false, 255, null, null, null, null);
		fieldsList.add(field);

		return fieldsList;
	}

	public Map<String, RelationDetails> getPermissionRelations(Map<String, RelationDetails> relations, String authTable, List<FieldDetails> fieldsList) {

		final String PERMISSION_USERPERMISSION = "Permission-" + authTable+"permission";
		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(PERMISSION_ROLEPERMISSION, false);
		checkRelationExists.put(PERMISSION_USERPERMISSION, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();

		if(relations !=null  && !relations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : relations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().contains(PERMISSION_ROLEPERMISSION)) {
					checkRelationExists.put(PERMISSION_ROLEPERMISSION, true);
					joinDetails = new JoinDetails("permissionId", "permission_id", "Long", "displayName", "String", "permission", "rolepermission", true, "id", "id", "Long", "permission", "rolepermission", false);
					list.add(joinDetails);

					relation = new RelationDetails("Permission", "OneToMany", null, "Rolepermission", "role-permission", "rolepermissions", true, list, fieldsList);

					rel.setValue(relation);
				}
				if(rel.getKey().contains(PERMISSION_USERPERMISSION)) {
					checkRelationExists.put(PERMISSION_USERPERMISSION, true);

					joinDetails = new JoinDetails("permissionId", "permission_id", "Long", "displayName", "String", "permission",
							StringUtils.uncapitalize(authTable) + "permission", true, "id", "id", "Long", "permission", authTable.toLowerCase() + "permission", false);
					list.add(joinDetails);
					relation = new RelationDetails("Permission", "OneToMany", StringUtils.uncapitalize(authTable)+"permission", authTable + "permission", StringUtils.uncapitalize(authTable) + "-permission", StringUtils.uncapitalize(authTable)+ "permissions", false, list, fieldsList);

					rel.setValue(relation);

				}
			}
		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {

			list = new ArrayList<JoinDetails>();

			if(item.getKey().equals(PERMISSION_ROLEPERMISSION) && !item.getValue()) {

				joinDetails = new JoinDetails("permissionId", "permission_id", "Long", "displayName", "String", "permission", "rolepermission", true, "id", null, "Long", "permission", "rolepermission", false);
				list.add(joinDetails);

				relation = new RelationDetails("Permission", "OneToMany", null, "Rolepermission", "role-permission", "rolepermissions", true, list, fieldsList);
				relations.put(PERMISSION_ROLEPERMISSION,relation);

			}

			if(item.getKey().equals(PERMISSION_USERPERMISSION) && !item.getValue()) {
				joinDetails = new JoinDetails("permissionId", "permission_id", "Long", "displayName", "String", "permission",
						StringUtils.uncapitalize(authTable) + "permission", true, "id", "id", "Long", "permission", authTable.toLowerCase() + "permission", false);
				list.add(joinDetails);
				relation = new RelationDetails("Permission", "OneToMany", StringUtils.uncapitalize(authTable)+"permission", authTable + "permission", StringUtils.uncapitalize(authTable) + "-permission", StringUtils.uncapitalize(authTable)+ "permissions", false, list, fieldsList);

				relations.put(PERMISSION_USERPERMISSION,relation);
			} 
		}

		return relations;
	}

	public EntityDetails getPermissionTableInfo(EntityDetails details, String authTable)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		details.setEntityTableName("permission");
		details.setIdClass("PermissionId");

		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getPermissionFields(authTable);

		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		details.setFieldsMap(fields);
		details.setRelationsMap(getPermissionRelations(relations, authTable, fieldsList));
		Map<String,FieldDetails> descriptiveField = new HashMap<String, FieldDetails>();
		descriptiveField.put("Permission", fields.get("displayName"));
		details.setEntitiesDescriptiveFieldMap(descriptiveField);

		return details;
	}

	public EntityDetails getUserpreferenceTableInfo(EntityDetails details, String authTable, EntityDetails authDetails, Boolean userInput, FieldDetails authDescField)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		if(userInput) {
			details.setEntityTableName(authDetails.getEntityTableName() + "preference");
		} else {
			details.setEntityTableName(authTable.toLowerCase() + "preference");
		}
		details.setIdClass(authTable+"Id");

		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getUserpreferenceFields(authTable, authDetails);

		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		details.setFieldsMap(fields);
		details.setRelationsMap(getUserpreferenceRelations(relations, authTable, userInput, fieldsList, authDetails,authDescField));

		return details;
	}

	public Map<String, RelationDetails> getUserpreferenceRelations(Map<String, RelationDetails> relations, String authTable, Boolean userInput, List<FieldDetails> fieldsList, EntityDetails authDetails, FieldDetails authDescField) {

		final String USERPREFERENCE_USER = authTable + "preference-" + authTable;
		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(USERPREFERENCE_USER, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();

		if(relations !=null  && !relations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : relations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().contains(USERPREFERENCE_USER)) {
					checkRelationExists.put(USERPREFERENCE_USER, true);
					int count = 0;
					for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
					{
						if(entry.getValue().getIsPrimaryKey()) {
							String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
							String descCol = rel.getValue().getJoinDetails().get(count).getDescriptiveCol();
							if(descCol == null)
								descCol = "userName";
							String descType = rel.getValue().getJoinDetails().get(count).getDescriptiveColType();
							if(descType == null)
								descType = "String";
							joinDetails = new JoinDetails(entry.getKey(), annoCol,
									entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "preference", true, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), StringUtils.uncapitalize(authTable)+"preference", authTable, false);
							count ++;
							list.add(joinDetails);
						}
					}
					relation = new RelationDetails(authTable + "preference", "OneToOne", null, authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, fieldsList);
					rel.setValue(relation);
				}
			}
		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {
			list = new ArrayList<JoinDetails>();
			if(item.getKey().equals(USERPREFERENCE_USER) && !item.getValue()) {

				for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
				{
					if(entry.getValue().getIsPrimaryKey()) {
						String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
						String descCol = "userName";
						//String descType = "String";

						if(authDetails.getAuthenticationFieldsMap() !=null && !authDetails.getAuthenticationFieldsMap().isEmpty())
						{
							descCol = authDetails.getAuthenticationFieldsMap().get("UserName").getFieldName();
						}
						String descType = "String";
						if(authDescField !=null && authDescField.getDescription() !=null) {
							descCol = authDescField.getFieldName();
							descType = authDescField.getFieldType();
						}

						joinDetails = new JoinDetails(entry.getKey(), annoCol,
								entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "preference", true, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), StringUtils.uncapitalize(authTable)+"preference", authTable, false);

						list.add(joinDetails);
					}
				}
				relation = new RelationDetails(authTable + "preference", "OneToOne", null, authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, fieldsList);
				relations.put(USERPREFERENCE_USER,relation);
			}

		}

		return relations;
	}

	public List<FieldDetails> getUserpreferenceFields(String authTable, EntityDetails authDetails) {
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field = new FieldDetails("theme", null, "String", false, false, false, 256, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("language", null , "String", false, false, false, 256, null, null, null, null);
		fieldsList.add(field);
		for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
		{
			if(entry.getValue().getIsPrimaryKey()) {
				String annoCol =entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
				field = new FieldDetails(entry.getKey(), annoCol, entry.getValue().getFieldType(), false, false, true, 255, null, null, null, null);
				fieldsList.add(field);
			}
		}

		field = new FieldDetails(authTable.toLowerCase(), authDetails.getEntityTableName(), authTable, false, true, false, 255, null, null, null, null);
		fieldsList.add(field);

		return fieldsList;
	}

	public List<FieldDetails> getTokenverificationFields(String authTable, EntityDetails authDetails) {
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();

		FieldDetails field = new FieldDetails("token", null, "String", false, true, false, 512, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("expirationTime", "expiration_time" , "Date", false, true, false, 512, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("tokenType", "token_type", "String", false, false, true, 256, null, null, null, null);
		fieldsList.add(field);

		for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
		{
			if(entry.getValue().getIsPrimaryKey()) {
				String annoCol =entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
				field = new FieldDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), CaseFormat.LOWER_CAMEL.to(CaseFormat.LOWER_UNDERSCORE, authTable) + "_" + annoCol, entry.getValue().getFieldType(), false, false, true, 255, null, null, null, null);
				fieldsList.add(field);
			}
		}

		field = new FieldDetails(authTable.toLowerCase(), authDetails.getEntityTableName(), authTable, false, true, false, 255, null, null, null, null);
		fieldsList.add(field);

		return fieldsList;
	}

	public Map<String, RelationDetails> getTokenverificationRelations(Map<String, RelationDetails> relations, String authTable, List<FieldDetails> fieldsList, EntityDetails authDetails) {

		final String TOKENVERIFICATION_USER = "Tokenverification" + "-" + authTable;
		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(TOKENVERIFICATION_USER, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();

		if(relations !=null  && !relations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : relations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().contains(TOKENVERIFICATION_USER)) {
					checkRelationExists.put(TOKENVERIFICATION_USER, true);
					int count = 0;
					for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
					{
						if(entry.getValue().getIsPrimaryKey()) {
							String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
							String descCol = rel.getValue().getJoinDetails().get(count).getDescriptiveCol();
							if(descCol == null)
								descCol = "userName";
							String descType = rel.getValue().getJoinDetails().get(count).getDescriptiveColType();
							if(descType == null)
								descType = "String";
							joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), CaseFormat.LOWER_CAMEL.to(CaseFormat.LOWER_UNDERSCORE, authTable) + "_" + annoCol,
									entry.getValue().getFieldType(), descCol, descType, null, "tokenverification", false, annoCol, annoCol, entry.getValue().getFieldType(), "tokenverification", authTable, false);
							count ++;
							list.add(joinDetails);
						}
					}
					relation = new RelationDetails("Tokenverification", "ManyToOne", authDetails.getEntityTableName(), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, fieldsList);
					rel.setValue(relation);
				}
			}
		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {
			list = new ArrayList<JoinDetails>();
			if(item.getKey().equals(TOKENVERIFICATION_USER) && !item.getValue()) {

				for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
				{
					if(entry.getValue().getIsPrimaryKey()) {
						String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
						String descCol = "userName";
						String descType = "String";
						joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), CaseFormat.LOWER_CAMEL.to(CaseFormat.LOWER_UNDERSCORE, authTable) + "_" + annoCol,
								entry.getValue().getFieldType(), descCol, descType, null, "tokenverification", false, annoCol, annoCol, entry.getValue().getFieldType(), "tokenverification", authTable, false);

						list.add(joinDetails);
					}
				}
				relation = new RelationDetails("Tokenverification", "ManyToOne", StringUtils.uncapitalize(authTable), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, fieldsList);
				relations.put(TOKENVERIFICATION_USER,relation);
			}

		}

		return relations;
	}

	public EntityDetails getTokenVerificationTableInfo(EntityDetails details, String authTable, EntityDetails authDetails)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		details.setEntityTableName("tokenverification");
		details.setIdClass("TokenverificationId");

		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getTokenverificationFields(authTable, authDetails);
		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		details.setFieldsMap(fields);
		details.setRelationsMap(getTokenverificationRelations(relations, authTable, fieldsList, authDetails));

		return details;
	}

	public List<FieldDetails> getUserTableFields(AuthenticationType authType, String authTable, Boolean reporting, Boolean userInput, Boolean userOnly)
	{
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field;
		if(!userInput) {
			field = new FieldDetails("id", null, "Long", true, false, true, 255, null, null, null, null);
			fieldsList.add(field);
			field = new FieldDetails("userName", "user_name", "String", false, false, false, 32, "userDescriptiveField", null, null, null);
			fieldsList.add(field);
		}
		if(authType.equals(AuthenticationType.DATABASE)) {
			if(!userInput) {
				field = new FieldDetails("isActive", "is_active", "Boolean", false, false, false, 255, null, null, null, null);
				fieldsList.add(field);
				field = new FieldDetails("password", "password", "String", false, false, false, 128, null, null, null, null);
				fieldsList.add(field);
				field = new FieldDetails("phoneNumber", "phone_number", "String", false, true, false, 32, null, null, null, null);
				fieldsList.add(field);
				field = new FieldDetails("firstName", "first_name", "String", false, false, false, 32, null, null, null, null);
				fieldsList.add(field);
				field = new FieldDetails("lastName", "last_name", "String", false, false, false, 32, null, null, null, null);
				fieldsList.add(field);
				field = new FieldDetails("emailAddress", "email_address", "String", false, false, false, 256, null, null, null, null);
				fieldsList.add(field);
				//			field = new FieldDetails("shouldChangePasswordOnNextLogin", "should_change_password_on_next_login", "Boolean", false, true, false, 255, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("profilePictureId", "profile_picture_id", "Long", false, true, false, 32, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("lastLoginTime", "last_login_time", "Date", false, true, false, 32, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("accessFailedCount", "access_failed_count", "Integer", false, true, false, 32, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("authenticationSource", "authentication_source", "String", false, true, false, 64, null, null, null, null);
				//			fieldsList.add(field);
				field = new FieldDetails("isEmailConfirmed", "is_email_confirmed", "Boolean", false, true, false, 32, null, null, null, null);
				fieldsList.add(field);
				//			field = new FieldDetails("emailConfirmationCode", "email_confirmation_code", "String", false, true, false, 328, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("isLockoutEnabled", "is_lockout_enabled", "Boolean", false, true, false, 328, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("lockoutEndDateUtc", "lockout_end_date_utc", "Date", false, true, false, 32, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("isPhoneNumberConfirmed", "is_phone_number_confirmed", "String", false, true, false, 255, null, null, null, null);
				//			fieldsList.add(field);
				//			field = new FieldDetails("isTwoFactorEnabled", "is_two_factor_enabled", "Boolean", false, true, false, 0, null, null, null, null);
				//			fieldsList.add(field);
			}
			field = new FieldDetails("tokenverifications", null, "Tokenverification", false, true, false, 255, null, null, null, null);
			fieldsList.add(field);
		}
		field = new FieldDetails(authTable.toLowerCase() + "preference", null, authTable + "preference", false, true, false, 255, null, null, null, null);
		fieldsList.add(field);

		if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {	
			field = new FieldDetails(StringUtils.uncapitalize(authTable) + "roles", null, authTable + "role", false, true, false, 255, null, null, null, null);
			fieldsList.add(field);
		}
		field = new FieldDetails(StringUtils.uncapitalize(authTable) + "permissions", null, authTable + "permission", false, true, false, 255, null, null, null, null);
		fieldsList.add(field);

		if(reporting) {
			field = new FieldDetails("dashboards", null, "Dashboard", false, true, false, 255, null, null, null, null);
			fieldsList.add(field);
			field = new FieldDetails("dashboardversions", null, "Dashboardversion", false, true, false, 255, null, null, null, null);
			fieldsList.add(field);
			field = new FieldDetails("reports", null, "Report", false, true, false, 255, null, null, null, null);
			fieldsList.add(field);
			field = new FieldDetails("reportversions", null, "Reportversion", false, true, false, 255, null, null, null, null);
			fieldsList.add(field);
		}

		return fieldsList;
	}

	public Map<String, RelationDetails> getUserRelations(Map<String, RelationDetails> relations, String authTable, List<FieldDetails> fieldsList,
			Boolean reporting, AuthenticationType authType,Boolean userInput, Map<String, FieldDetails> authFieldsMap, Map<String, FieldDetails> descFields, Boolean userOnly) {

		final String USER_USERPERMISSION = authTable + "-" + authTable +"permission";
		final String USER_USERROLE = authTable + "-" + authTable + "role";
		final String USER_TOKENVERIFICATION = authTable + "-" + "Tokenverification";
		final String USER_USERPREFERENCE = authTable + "-" + authTable + "preference";
		final String USER_DASHBOARD = authTable + "-" + "Dashboard";
		final String USER_DASHBOARDVERSION = authTable + "-" + "Dashboardversion";
		final String USER_REPORT = authTable + "-" + "Report";
		final String USER_REPORTVERSION = authTable + "-" + "Reportversion";

		String descField = null;
		String descFieldType = null;
		if(authFieldsMap !=null) {
			descField = authFieldsMap.get("UserName").getFieldName();
			descFieldType = authFieldsMap.get("UserName").getFieldType();
		}

		if(descFields.keySet().contains(authTable)){
			descField = descFields.get(authTable).getAnnoColName() != null ? descFields.get(authTable).getAnnoColName() : descFields.get(authTable).getFieldName();
			descFieldType = descFields.get(authTable).getFieldType();
		}

		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(USER_USERPERMISSION, false);
		checkRelationExists.put(USER_USERROLE, false);
		checkRelationExists.put(USER_TOKENVERIFICATION, false);
		checkRelationExists.put(USER_USERPREFERENCE, false);
		checkRelationExists.put(USER_DASHBOARD, false);
		checkRelationExists.put(USER_DASHBOARDVERSION, false);
		checkRelationExists.put(USER_REPORT, false);
		checkRelationExists.put(USER_REPORTVERSION, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();

		Map<String, RelationDetails> newRelations = new HashMap<String, RelationDetails>();
		newRelations.putAll(relations);

		if(newRelations !=null  && !newRelations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : newRelations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().toLowerCase().contains(USER_USERPERMISSION.toLowerCase())) {
					checkRelationExists.put(USER_USERPERMISSION, true);

					if(userInput) {
						for(FieldDetails fd : fieldsList) {
							if(fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable)  + "permissions", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "permission", false);
								list.add(joinDetails);
							}
						}
					} else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable)  + "permissions", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "permission", false);
						list.add(joinDetails);
					}

					relation = new RelationDetails(authTable, "OneToMany", StringUtils.uncapitalize(authTable)+"permission", authTable +"permission", StringUtils.uncapitalize(authTable)+ "-permission", StringUtils.uncapitalize(authTable) + "permissions", true, list, fieldsList);
					relations.put(rel.getKey(), relation);
				}
				if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
					if(rel.getKey().toLowerCase().contains(USER_USERROLE.toLowerCase())) {
						checkRelationExists.put(USER_USERROLE, true);

						if(userInput) {
							for(FieldDetails fd : fieldsList) {
								if(fd.getIsPrimaryKey()) {
									String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

									joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(),descField, descFieldType, StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable)  + "roles", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "role", false);
									list.add(joinDetails);
								}
							}
						} else {
							joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
									StringUtils.uncapitalize(authTable)  + "roles", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "role", false);
							list.add(joinDetails);
						}
						relation = new RelationDetails(authTable, "OneToMany", StringUtils.uncapitalize(authTable)+"role", authTable + "role", StringUtils.uncapitalize(authTable) + "-role", StringUtils.uncapitalize(authTable)+ "roles", false, list, fieldsList);

						//	rel.setValue(relation);
						relations.put(rel.getKey(), relation);

					}
				}
				if(authType.equals(AuthenticationType.DATABASE)) {
					if(rel.getKey().toLowerCase().contains(USER_TOKENVERIFICATION.toLowerCase())) {
						checkRelationExists.put(USER_TOKENVERIFICATION, true);

						if(userInput) {
							for(FieldDetails fd : fieldsList) {
								if (fd.getIsPrimaryKey()) {
									String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

									joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "tokenverifications", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "tokenverification", false);
									list.add(joinDetails);
								}
							}
						} else {
							joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
									"tokenverifications", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "tokenverification", false);
							list.add(joinDetails);
						}
						relation = new RelationDetails(authTable, "OneToMany", "tokenverification", "Tokenverification", "token-verification", "tokenverifications", false, list, fieldsList);

						//	rel.setValue(relation);
						relations.put(rel.getKey(), relation);
					}
				}
				if(rel.getKey().toLowerCase().contains(USER_USERPREFERENCE.toLowerCase())) {
					checkRelationExists.put(USER_USERPREFERENCE, true);
					if(userInput) {
						for(FieldDetails fd : fieldsList) {
							if(fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable)  + "preferences", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "preference", false);
								list.add(joinDetails);
							}
						}
					} else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
								StringUtils.uncapitalize(authTable) + "preference", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "preference", false);
					}
					list.add(joinDetails);
					relation = new RelationDetails(authTable, "OneToOne", StringUtils.uncapitalize(authTable)+"preference", authTable + "preference", StringUtils.uncapitalize(authTable) + "-preference", StringUtils.uncapitalize(authTable)+"preference", true, list, fieldsList);

					//	rel.setValue(relation);
					relations.put(rel.getKey(), relation);
				}

				if(reporting) {

					if(rel.getKey().contains(USER_DASHBOARD)) {
						checkRelationExists.put(USER_DASHBOARD, true);
						list = new ArrayList<JoinDetails>();
						if(userInput) {
							for(FieldDetails fd : fieldsList) {
								if(fd.getIsPrimaryKey()) {
									String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

									joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "dashboards", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "dashboard", false);
									list.add(joinDetails);
								}
							}
						} else {
							joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
									"dashboards", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "dashboard", false);
							list.add(joinDetails);
						}
						relation = new RelationDetails(authTable, "OneToMany", null, "Dashboard", "dashboard", "dashboards", false, list, fieldsList);

						//	rel.setValue(relation);
						relations.put(rel.getKey(), relation);
					}

					if(rel.getKey().contains(USER_DASHBOARDVERSION)) {
						list = new ArrayList<JoinDetails>();
						checkRelationExists.put(USER_DASHBOARDVERSION, true);
						if(userInput) {
							for(FieldDetails fd : fieldsList) {
								if(fd.getIsPrimaryKey()) {
									String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

									joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "dashboardversions", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "dashboardversion", false);
									list.add(joinDetails);
								}
							}
						} else {
							joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
									"dashboardversions", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "dashboardversion", false);
							list.add(joinDetails);
						}
						relation = new RelationDetails(authTable, "OneToMany", null, "Dashboardversion", "dashboardversion", "dashboardversions", false, list, fieldsList);

						//	rel.setValue(relation);
						relations.put(rel.getKey(), relation);
					}

					if(rel.getKey().contains(USER_REPORT)) {
						list = new ArrayList<JoinDetails>();
						checkRelationExists.put(USER_REPORT, true);
						if(userInput) {
							for(FieldDetails fd : fieldsList) {
								if(fd.getIsPrimaryKey()) {
									String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

									joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "reports", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "report", false);
									list.add(joinDetails);
								}
							}
						} else {
							joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
									"reports", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "report", false);
							list.add(joinDetails);
						}
						relation = new RelationDetails(authTable, "OneToMany", null, "Report", "report", "reports", false, list, fieldsList);

						//	rel.setValue(relation);
						relations.put(rel.getKey(), relation);

					}

					if(rel.getKey().contains(USER_REPORTVERSION)) {
						list = new ArrayList<JoinDetails>();
						checkRelationExists.put(USER_REPORTVERSION, true);
						if(userInput) {
							for(FieldDetails fd : fieldsList) {
								if(fd.getIsPrimaryKey()) {
									String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

									joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "reportversions", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "reportversion", false);
									list.add(joinDetails);
								}
							}
						} else {
							joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
									"reportversions", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "reportversion", false);
							list.add(joinDetails);
						}
						relation = new RelationDetails(authTable, "OneToMany", null, "Reportversion", "reportversion", "reportversions", false, list, fieldsList);

						//	rel.setValue(relation);
						relations.put(rel.getKey(), relation);
					}
				}
				else {

					if(rel.getKey().toLowerCase().contains(USER_DASHBOARD.toLowerCase()) || rel.getKey().toLowerCase().contains(USER_DASHBOARDVERSION.toLowerCase())
							|| rel.getKey().toLowerCase().contains(USER_REPORT.toLowerCase()) || rel.getKey().toLowerCase().contains(USER_REPORTVERSION.toLowerCase())) {
						relations.remove(rel.getKey());
					}
				}
			}
		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {

			list = new ArrayList<JoinDetails>();
			if(item.getKey().equals(USER_USERPERMISSION) && !item.getValue()) {
				if(userInput) {
					for(FieldDetails fd : fieldsList) {
						if(fd.getIsPrimaryKey()) {
							String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

							joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable)  + "permissions", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "permission", false);
							list.add(joinDetails);
						}
					}
				} else {
					joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
							StringUtils.uncapitalize(authTable)  + "permissions", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), authTable + "permission", false);
					list.add(joinDetails);
				}

				relation = new RelationDetails(authTable, "OneToMany", StringUtils.uncapitalize(authTable)+"permission", authTable +"permission", StringUtils.uncapitalize(authTable) + "-permission", StringUtils.uncapitalize(authTable) + "permissions", true, list, fieldsList);
				relations.put(USER_USERPERMISSION,relation);

			}
			if(!(authType.equals(AuthenticationType.LDAP) && !userOnly)) {
				if(item.getKey().equals(USER_USERROLE) && !item.getValue()) {
					if(userInput) {
						for(FieldDetails fd : fieldsList) {
							if(fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable)  + "roles", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "role", false);
								list.add(joinDetails);
							}
						}
					} else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
								StringUtils.uncapitalize(authTable) + "roles", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), authTable + "role", false);
						list.add(joinDetails);
					}
					relation = new RelationDetails(authTable, "OneToMany", StringUtils.uncapitalize(authTable)+"role", authTable + "role", StringUtils.uncapitalize(authTable) + "-role", StringUtils.uncapitalize(authTable) + "roles", false, list, fieldsList);

					relations.put(USER_USERROLE,relation);
				} 
			}
			if(authType.equals(AuthenticationType.DATABASE)) {
				if(item.getKey().equals(USER_TOKENVERIFICATION) && !item.getValue()) {
					if(userInput) {
						for(FieldDetails fd : fieldsList) {
							if(fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "tokenverifications", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "Tokenverification", false);
								list.add(joinDetails);
							}
						}
					} else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
								"tokenverifications", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "Tokenverification", false);
						list.add(joinDetails);
					}
					relation = new RelationDetails(authTable, "OneToMany", "tokenverification", "Tokenverification", "token-verification", "tokenverifications", false, list, fieldsList);

					relations.put(USER_TOKENVERIFICATION,relation);
				}
			}

			if(item.getKey().equals(USER_USERPREFERENCE) && !item.getValue()) {
				if(userInput) {
					for(FieldDetails fd : fieldsList) {
						if(fd.getIsPrimaryKey()) {
							String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

							joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable)  + "prefrence", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), StringUtils.uncapitalize(authTable) + "preference", false);
							list.add(joinDetails);
						}
					}
				} else {
					joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
							StringUtils.uncapitalize(authTable) + "preference", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), authTable + "preference", false);
					list.add(joinDetails);
				}
				relation = new RelationDetails(authTable, "OneToOne", StringUtils.uncapitalize(authTable)+"preference", authTable + "preference", StringUtils.uncapitalize(authTable) + "-preference", StringUtils.uncapitalize(authTable)+"preference", true, list, fieldsList);

				relations.put(USER_USERPREFERENCE,relation);
			}

			if(reporting) {
				if(item.getKey().equals(USER_DASHBOARD) && !item.getValue()) {
					list = new ArrayList<JoinDetails>();
					if(userInput) {
						for (FieldDetails fd : fieldsList) {
							if (fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField,descFieldType, StringUtils.uncapitalize(authTable), "dashboards", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "dashboard", false);
								list.add(joinDetails);
							}
						}
					}
					else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
								"dashboards", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "dashboard", false);
						list.add(joinDetails);
					}
					relation = new RelationDetails(authTable, "OneToMany", null, "Dashboard", "dashboard", "dashboards", false, list, fieldsList);

					relations.put(USER_DASHBOARD,relation);
				}

				if(item.getKey().equals(USER_DASHBOARDVERSION) && !item.getValue()) {
					list = new ArrayList<JoinDetails>();
					if(userInput) {
						for (FieldDetails fd : fieldsList) {
							if (fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "dashboardversions", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "Dashboardversion", false);
								list.add(joinDetails);
							}
						}
					}
					else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
								"dashboardversions", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "Dashboardversion", false);
						list.add(joinDetails);
					}
					relation = new RelationDetails(authTable, "OneToMany", "dashboardversion", "Dashboardversion", "dashboardversion", "dashboardversions", true, list, fieldsList);

					relations.put(USER_DASHBOARDVERSION,relation);
				}

				if(item.getKey().equals(USER_REPORT) && !item.getValue()) {
					list = new ArrayList<JoinDetails>();
					if(userInput) {
						for (FieldDetails fd : fieldsList) {
							if (fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "reports", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "report", false);
								list.add(joinDetails);
							}
						}
					}
					else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
								"reports", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "Report", false);
						list.add(joinDetails);
					}
					relation = new RelationDetails(authTable, "OneToMany", "report", "Report", "report", "reports", true, list, fieldsList);

					relations.put(USER_REPORT,relation);				
				}

				if(item.getKey().equals(USER_REPORTVERSION) && !item.getValue()) {
					list = new ArrayList<JoinDetails>();
					if(userInput) {
						for (FieldDetails fd : fieldsList) {
							if (fd.getIsPrimaryKey()) {
								String fieldName = fd.getAnnoColName() != null ? fd.getAnnoColName() : fd.getFieldName();

								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(fd.getFieldName()), StringUtils.uncapitalize(authTable) + "_" + fieldName, fd.getFieldType(), descField, descFieldType, StringUtils.uncapitalize(authTable), "reportversions", true, fd.getFieldName(), fieldName, fd.getFieldType(), StringUtils.uncapitalize(authTable), "Reportversion", false);
								list.add(joinDetails);
							}
						}
					}
					else {
						joinDetails = new JoinDetails("userId", "user_id", "Long", "userName", "String", StringUtils.uncapitalize(authTable),
								"reportversions", true, "id", "id", "Long", StringUtils.uncapitalize(authTable), "Reportversion", false);
						list.add(joinDetails);
					}
					relation = new RelationDetails(authTable, "OneToMany", "reportversion", "Reportversion", "reportversion", "reportversions", true, list, fieldsList);

					relations.put(USER_REPORTVERSION,relation);	
				}
			}
		}

		return relations;
	}

	public EntityDetails getUserTableInfo(EntityDetails details, String authTable, AuthenticationType authType, Boolean reporting, 
			Boolean userInput, Boolean userOnly)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}
		if(!userInput) {
			details.setEntityTableName("f_user");
		}

		details.setIdClass(authTable+ "Id");
		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getUserTableFields(authType, authTable, reporting, userInput, userOnly);

		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		for(Map.Entry<String, FieldDetails> fd : fields.entrySet()) {
			if(!fieldsList.contains(fd.getValue()))
			{
				fieldsList.add(fd.getValue());
			}
		}
		details.setFieldsMap(fields);
		details.setRelationsMap(getUserRelations(relations, authTable, fieldsList, reporting, authType, userInput, 
				details.getAuthenticationFieldsMap(), details.getEntitiesDescriptiveFieldMap(), userOnly));
		Map<String, FieldDetails> descriptiveField = new HashMap<String, FieldDetails>();
		if(!userInput) {
			descriptiveField.put(authTable, fields.get("userName"));
		}
		return details;
	}

	public List<FieldDetails> getRolepermissionFields()
	{
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field = new FieldDetails("roleId", "role_id", "Long", false, false, true, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("permissionId", "permission_id", "Long", false, false, true, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("permission", "permission" , "Permission", false, false, false, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("role", "role" , "Role", false, false, false, 255, null, null, null, null);
		fieldsList.add(field);

		return fieldsList;
	}

	public Map<String, RelationDetails> getRolepermissionRelations(Map<String, RelationDetails> relations, List<FieldDetails> roleFieldsList, List<FieldDetails> permissionFieldsList) {

		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(ROLEPERMISSION_PERMISSION, false);
		checkRelationExists.put(ROLEPERMISSION_ROLE, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();

		if(relations !=null  && !relations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : relations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().contains(ROLEPERMISSION_PERMISSION)) {
					checkRelationExists.put(ROLEPERMISSION_PERMISSION, true);
					joinDetails = new JoinDetails("permissionId", "permission_id", "Long", "displayName", "String", null, 
							"rolepermissions", false, "id", "id", "Long", "permission", "Permission", false);
					list.add(joinDetails);

					relation = new RelationDetails("Rolepermission", "ManyToOne", "permission", "Permission", "permission", "permission", false, list, permissionFieldsList);
					rel.setValue(relation);
				}

				if(rel.getKey().contains(ROLEPERMISSION_ROLE)) {
					checkRelationExists.put(ROLEPERMISSION_ROLE, true);					
					joinDetails = new JoinDetails("roleId", "role_id", "Long", "displayName", "String", null, "rolepermissions", false, "id", "id", "Long", "role", "Role", false);
					list.add(joinDetails);
					relation = new RelationDetails("Rolepermission", "ManyToOne", "role", "Role", "role", "role", false, list, roleFieldsList);

					rel.setValue(relation);
				}
			}
		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {

			list = new ArrayList<JoinDetails>();
			if(item.getKey().equals(ROLEPERMISSION_PERMISSION) && !item.getValue()) {
				joinDetails = new JoinDetails("permissionId", "permission_id", "Long", "displayName", "String", null, 
						"rolepermissions", false, "id", "id", "Long", "permission", "Permission", false);
				list.add(joinDetails);

				relation = new RelationDetails("Rolepermission", "ManyToOne", "permission", "Permission", "permission", "permission", false, list, permissionFieldsList);
				relations.put(ROLEPERMISSION_PERMISSION,relation);
			}

			if(item.getKey().equals(ROLEPERMISSION_ROLE) && !item.getValue()) {

				joinDetails = new JoinDetails("roleId", "role_id", "Long", "displayName", "String", null, "rolepermissions", false, "id", "id", "Long", "role", "Role", false);
				list.add(joinDetails);
				relation = new RelationDetails("Rolepermission", "ManyToOne", "role", "Role", "role", "role", false, list, roleFieldsList);

				relations.put(ROLEPERMISSION_ROLE,relation);
			} 
		}

		return relations;
	}

	public EntityDetails getRolePermissionTableInfo(EntityDetails details, String authTable, AuthenticationType authType, Boolean userOnly)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		details.setEntityTableName("rolepermission");
		details.setIdClass("RolepermissionId");

		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getRolepermissionFields();

		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		details.setFieldsMap(fields);
		details.setRelationsMap(getRolepermissionRelations(relations, getRoleFields(authTable, authType, userOnly), getPermissionFields(authTable)));

		return details;
	}

	public List<FieldDetails> getUserpermissionFields(String authTable, EntityDetails authDetails, Boolean userInput) {

		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field = new FieldDetails("permissionId", "permission_id", "Long", false, false, true, 255, null, null, null, null);
		fieldsList.add(field);
		field = new FieldDetails("revoked", null, "Boolean", false, true, false, 255, null, null, null, null);
		fieldsList.add(field);

		for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
		{
			if(entry.getValue().getIsPrimaryKey()) {
				String annoCol =entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
				if(userInput) {
					field = new FieldDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), authDetails.getEntityTableName() + "_" + annoCol, entry.getValue().getFieldType(), false, false, true, 255, null, null, null, null);
				}
				else {
					field = new FieldDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), StringUtils.uncapitalize(authTable) + "_" + annoCol, entry.getValue().getFieldType(), false, false, true, 255, null, null, null, null);
				}
				fieldsList.add(field);
			}
		}

		field = new FieldDetails(StringUtils.uncapitalize(authTable), null, authTable, false, false, false, 255, null, null, null, null);
		fieldsList.add(field);

		field = new FieldDetails("permission", null, "Permission", false, false, false, 255, null, null, null, null);
		fieldsList.add(field);

		return fieldsList;
	}

	public Map<String, RelationDetails> getUserpermissionRelations(Map<String, RelationDetails> relations,EntityDetails authDetails, List<FieldDetails> permissionFieldsList, String authTable, Boolean userInput, FieldDetails authDescField) {

		List<FieldDetails> authFields = getMandatoryFieldsListFromMap(authDetails.getFieldsMap());
		final String USERPERMISSION_USER = authTable + "permission-" + authTable;
		final String USERPERMISSION_PERMISSION = authTable + "permission-" + "Permission";
		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(USERPERMISSION_USER, false);
		checkRelationExists.put(USERPERMISSION_PERMISSION, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();

		if(relations !=null  && !relations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : relations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().contains(USERPERMISSION_USER)) {
					checkRelationExists.put(USERPERMISSION_USER, true);
					int count = 0;
					for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
					{
						if(entry.getValue().getIsPrimaryKey()) {
							String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
							String descCol = rel.getValue().getJoinDetails().get(count).getDescriptiveCol();
							if(descCol ==null) {
								if(authDetails.getAuthenticationFieldsMap() !=null && !authDetails.getAuthenticationFieldsMap().isEmpty())
								{
									descCol = authDetails.getAuthenticationFieldsMap().get("UserName").getFieldName();
								}
								else {
									descCol = "userName";
								}
							}
							String descType = rel.getValue().getJoinDetails().get(count).getDescriptiveColType();
							if(descType == null) {
								descType = "String";
							}
							if(userInput) {
								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), authDetails.getEntityTableName() + "_" + annoCol,
										entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "permissions", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "permission", authTable, false);
							}
							else {
								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), StringUtils.uncapitalize(authTable) + "_" + annoCol,
										entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "permissions", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "permission", authTable, false);
							}
							count ++;
							list.add(joinDetails);
						}
					}
					if(userInput) {
						relation = new RelationDetails(authTable + "permission", "ManyToOne", authDetails.getEntityTableName(), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, authFields);
					}
					else {
						relation = new RelationDetails(authTable + "permission", "ManyToOne", StringUtils.uncapitalize(authTable), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, authFields);

					}
					rel.setValue(relation);
				}
				if(rel.getKey().contains(USERPERMISSION_PERMISSION)) {
					checkRelationExists.put(USERPERMISSION_PERMISSION, true);
					String descCol = rel.getValue().getJoinDetails().get(0).getDescriptiveCol();
					String descType = rel.getValue().getJoinDetails().get(0).getDescriptiveColType();

					if(descCol == null) {
						descCol = "displayName";
					}

					if(descType == null) {
						descType = "String";
					}

					joinDetails = new JoinDetails("permissionId", "permission_id", "Long", descCol,descType, null, authTable+"permissions", false, "id", "id", "Long", "permission", "Permission", false);
					list.add(joinDetails);

					relation = new RelationDetails(authTable + "permission", "ManyToOne", "permission", "Permission", "permission", "permission", false, list, permissionFieldsList);
					rel.setValue(relation);

				}
			}

		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {
			list = new ArrayList<JoinDetails>();

			if(item.getKey().equals(USERPERMISSION_USER) && !item.getValue()) {

				for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
				{
					if(entry.getValue().getIsPrimaryKey()) {
						String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
						String descCol = "userName";

						if(authDetails.getAuthenticationFieldsMap() !=null && !authDetails.getAuthenticationFieldsMap().isEmpty())
						{
							descCol = authDetails.getAuthenticationFieldsMap().get("UserName").getFieldName();
						}

						String descType = "String";
						if(authDescField !=null && authDescField.getFieldName() !=null) {
							descCol = authDescField.getFieldName();
							descType = authDescField.getFieldType();
						}

						if(userInput) {
							joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), authDetails.getEntityTableName() + "_" + annoCol,
									entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "permissions", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "permission", authTable, false);
						}
						else {
							joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), StringUtils.uncapitalize(authTable) + "_" + annoCol,
									entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "permissions", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "permission", authTable, false);
						}
						list.add(joinDetails);
					}
				}
				Collections.sort(list,(p1,p2)->{return p1.getJoinColumn().compareTo(p2.getJoinColumn());});
				relation = new RelationDetails(authTable + "permission", "ManyToOne", CaseFormat.LOWER_CAMEL.to(CaseFormat.LOWER_UNDERSCORE, authTable), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, authFields);
				relations.put(USERPERMISSION_USER,relation);
			}

			if(item.getKey().equals(USERPERMISSION_PERMISSION) && !item.getValue()) {
				String descCol = "displayName";
				String descType = "String";

				joinDetails = new JoinDetails("permissionId", "permission_id", "Long", descCol,descType, null, authTable+"permissions", false, "id", "id", "Long", "permission", "Permission", false);
				list.add(joinDetails);

				relation = new RelationDetails(authTable + "permission", "ManyToOne", "permission", "Permission", "permission", "permission", false, list, permissionFieldsList);

				relations.put(USERPERMISSION_PERMISSION,relation);
			} 
		}

		return relations;
	}

	public EntityDetails getUserPermissionTableInfo(EntityDetails details, String authTable, EntityDetails authDetails, Boolean userInput, FieldDetails authDescField)
	{

		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		if(userInput) {
			details.setEntityTableName(authDetails.getEntityTableName() + "permission");
		} else {
			details.setEntityTableName(authTable.toLowerCase() + "permission");
		}
		details.setIdClass(authTable + "permissionId");

		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getUserpermissionFields(authTable, authDetails, userInput);
		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		Map<String, FieldDetails> sortedMap = new TreeMap<String, FieldDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedMap.putAll(fields);
		details.setFieldsMap(sortedMap);

		Map<String, RelationDetails> sortedRelationsMap = new TreeMap<String, RelationDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedRelationsMap.putAll(getUserpermissionRelations(relations, authDetails, getPermissionFields(authTable) ,authTable, userInput, authDescField));
		details.setRelationsMap(sortedRelationsMap);

		return details;
	}

	public List<FieldDetails> getMandatoryFieldsListFromMap(Map<String, FieldDetails> map) {
		List<FieldDetails> list = new ArrayList<FieldDetails>();
		for(Map.Entry<String, FieldDetails> entry : map.entrySet()) {
			if(!entry.getValue().getIsNullable())
				list.add(entry.getValue());
		}

		return list;
	}

	public Map<String, RelationDetails> getUserroleRelations(Map<String, RelationDetails> relations,EntityDetails authDetails, List<FieldDetails> roleFieldsList, String authTable, Boolean userInput, FieldDetails authDescField) {

		List<FieldDetails> authFields = getMandatoryFieldsListFromMap(authDetails.getFieldsMap());

		final String USERROLE_USER = authTable + "role-" + authTable;
		final String USERROLE_ROLE = authTable + "role-" + "Role";
		Map<String, Boolean> checkRelationExists = new HashMap<String, Boolean>();
		checkRelationExists.put(USERROLE_USER, false);
		checkRelationExists.put(USERROLE_ROLE, false);

		RelationDetails relation = new RelationDetails();
		List<JoinDetails> list = new ArrayList<JoinDetails>();
		JoinDetails joinDetails = new JoinDetails();

		if(relations !=null  && !relations.isEmpty()) {
			for(Map.Entry<String, RelationDetails> rel : relations.entrySet())
			{
				list = new ArrayList<JoinDetails>();
				if(rel.getKey().contains(USERROLE_USER)) {
					checkRelationExists.put(USERROLE_USER, true);
					int count = 0;
					for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
					{
						if(entry.getValue().getIsPrimaryKey()) {
							String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
							String descCol = rel.getValue().getJoinDetails().get(count).getDescriptiveCol();

							if(descCol == null) {
								if(authDetails.getAuthenticationFieldsMap() !=null && !authDetails.getAuthenticationFieldsMap().isEmpty())
								{
									descCol = authDetails.getAuthenticationFieldsMap().get("UserName").getFieldName();
								}
								else {
									descCol = "userName";
								}
							}
							String descType = rel.getValue().getJoinDetails().get(count).getDescriptiveColType();
							if(descType == null) {
								descType = "String";
							}
							if(userInput) {
								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), authDetails.getEntityTableName() + "_" + annoCol,
										entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "roles", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "role", authTable, false);
							}
							else {
								joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), StringUtils.uncapitalize(authTable) + "_" + annoCol,
										entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "roles", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "role", authTable, false);
							}
							count ++;
							list.add(joinDetails);
						}
					}
					if(userInput) {
						relation = new RelationDetails(authTable + "role", "ManyToOne", authDetails.getEntityTableName(), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, authFields);
					}
					else {
						relation = new RelationDetails(authTable + "role", "ManyToOne", StringUtils.uncapitalize(authTable), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, authFields);
					}
					rel.setValue(relation);
				}
				if(rel.getKey().contains(USERROLE_ROLE)) {
					checkRelationExists.put(USERROLE_ROLE, true);
					String descCol = rel.getValue().getJoinDetails().get(0).getDescriptiveCol();
					String descType = rel.getValue().getJoinDetails().get(0).getDescriptiveColType();
					if(descCol ==null) {
						descCol = "displayName";
					}
					if(descType == null) {
						descType = "String";
					}
					joinDetails = new JoinDetails("roleId", "role_id", "Long", descCol,descType, null, authTable+"roles", false, "id", "id", "Long", "role", "Role", false);
					list.add(joinDetails);

					relation = new RelationDetails(authTable + "role", "ManyToOne", "role", "Role", "role", "role", false, list, roleFieldsList);
					rel.setValue(relation);

				}
			}

		}

		for(Map.Entry<String,Boolean> item : checkRelationExists.entrySet()) {

			list = new ArrayList<JoinDetails>();
			if(item.getKey().equals(USERROLE_USER) && !item.getValue()) {

				for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
				{
					if(entry.getValue().getIsPrimaryKey()) {
						String annoCol = entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
						String descCol = "userName";

						if(authDetails.getAuthenticationFieldsMap() !=null && !authDetails.getAuthenticationFieldsMap().isEmpty())
						{
							descCol = authDetails.getAuthenticationFieldsMap().get("UserName").getFieldName();
						}
						String descType = "String";

						if(authDescField !=null && authDescField.getFieldName() !=null) {
							descCol = authDescField.getFieldName();
							descType = authDescField.getFieldType();
						}
						if(userInput) {
							joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), authDetails.getEntityTableName() + "_" + annoCol,
									entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "roles", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "role", authTable, false);
						}
						else {
							joinDetails = new JoinDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), StringUtils.uncapitalize(authTable) + "_" + annoCol,
									entry.getValue().getFieldType(), descCol, descType, null, StringUtils.uncapitalize(authTable) + "roles", false, CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, annoCol), annoCol, entry.getValue().getFieldType(), "role", authTable, false);
						}
						list.add(joinDetails);
					}
				}
				Collections.sort(list,(p1,p2)->{return p1.getJoinColumn().compareTo(p2.getJoinColumn());});
				relation = new RelationDetails(authTable + "role", "ManyToOne", CaseFormat.LOWER_CAMEL.to(CaseFormat.LOWER_UNDERSCORE, authTable), authTable, camelCaseToKebabCase(authTable), StringUtils.uncapitalize(authTable), false, list, authFields);
				relations.put(USERROLE_USER,relation);
			}

			if(item.getKey().equals(USERROLE_ROLE) && !item.getValue()) {
				String descCol = "displayName";
				String descType = "String";
				joinDetails = new JoinDetails("roleId", "role_id", "Long", descCol,descType, null, authTable + "roles", false, "id", "id", "Long", "role", "Role", false);
				list.add(joinDetails);

				relation = new RelationDetails(authTable + "role", "ManyToOne", "role", "Role", "role", "role", false, list, roleFieldsList);
				relations.put(USERROLE_ROLE,relation);
			} 
		}

		return relations;
	}

	public List<FieldDetails> getUserroleFields(String authTable, EntityDetails authDetails, Boolean userInput) {
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		FieldDetails field = new FieldDetails("roleId", "role_id", "Long", false, false, true, 255, null, null, null, null);
		fieldsList.add(field);

		for(Map.Entry<String, FieldDetails> entry : authDetails.getFieldsMap().entrySet())
		{
			if(entry.getValue().getIsPrimaryKey()) {
				String annoCol =entry.getValue().getAnnoColName() != null ? entry.getValue().getAnnoColName() : StringUtils.uncapitalize(entry.getValue().getFieldName());
				if(userInput) {
					field = new FieldDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), authDetails.getEntityTableName() + "_" + annoCol, entry.getValue().getFieldType(), false, false, true, 255, null, null, null, null);
				} else {
					field = new FieldDetails(StringUtils.uncapitalize(authTable) + StringUtils.capitalize(entry.getKey()), StringUtils.uncapitalize(authTable) + "_" + annoCol, entry.getValue().getFieldType(), false, false, true, 255, null, null, null, null);
				}
				fieldsList.add(field);
			}
		}

		field = new FieldDetails(StringUtils.uncapitalize(authTable), null, authTable, false, false, false, 255, null, null, null, null);
		fieldsList.add(field);

		field = new FieldDetails("role", null, "Role", false, false, false, 255, null, null, null, null);
		fieldsList.add(field);

		return fieldsList;
	}

	public EntityDetails getUserRoleTableInfo(EntityDetails details, String authTable, EntityDetails authDetails, Boolean userInput, FieldDetails authDescField,
			AuthenticationType authType, Boolean userOnly)
	{
		Map<String, FieldDetails> fields =	new HashMap<String, FieldDetails>();
		if(details.getFieldsMap() !=null || details.getFieldsMap().isEmpty()) {
			fields = details.getFieldsMap();
		}

		if(userInput) {
			details.setEntityTableName(authDetails.getEntityTableName() + "role");
		} else {
			details.setEntityTableName(authTable.toLowerCase() + "role");
		}
		details.setIdClass(authTable+ "roleId");
		Map<String, RelationDetails> relations = new HashMap<String, RelationDetails>();
		if(details.getRelationsMap() !=null || details.getRelationsMap().isEmpty()) {
			relations = details.getRelationsMap();
		}

		List<FieldDetails> fieldsList = getUserroleFields(authTable,authDetails,userInput);

		for(FieldDetails f : fieldsList)
		{
			fields.put(f.getFieldName(), f);
		}

		Map<String, FieldDetails> sortedMap = new TreeMap<String, FieldDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedMap.putAll(fields);
		details.setFieldsMap(fields);

		Map<String, RelationDetails> sortedRelationsMap = new TreeMap<String, RelationDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedRelationsMap.putAll(getUserroleRelations(relations, authDetails, getRoleFields(authTable, authType, userOnly), authTable,userInput, authDescField));
		details.setRelationsMap(sortedRelationsMap);

		return details;
	}

	public String camelCaseToKebabCase(String name)
	{
		String[] splittedNames = StringUtils.splitByCharacterTypeCamelCase(name);
		splittedNames[0] = StringUtils.lowerCase(splittedNames[0]);

		for (int i = 0; i < splittedNames.length; i++) {
			splittedNames[i] = StringUtils.lowerCase(splittedNames[i]);
		}
		return StringUtils.join(splittedNames, "-");
	}


}
