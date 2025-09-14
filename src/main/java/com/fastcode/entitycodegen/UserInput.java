package com.fastcode.entitycodegen;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.codegen.CodeGeneratorUtils;

@Component
public class UserInput {

	
	@Autowired
	CodeGeneratorUtils codegenUtils;
	
	String packageName;
	String groupArtifactId;
	String destinationPath;
	String schemaName;
	String connectionStr;
	List<String> tablesList;
	Boolean doUpgrade=false;
	Boolean usersOnly = false;
	String logonName;
	AuthenticationInfo authenticationInfo = new AuthenticationInfo();

	public AuthenticationInfo getAuthenticationInfo() {
		return authenticationInfo;
	}
	public void setAuthenticationInfo(AuthenticationInfo authenticationInfo) {
		this.authenticationInfo = authenticationInfo;
	}
	public String getLogonName() {
		return logonName;
	}
	public void setLogonName(String logonName) {
		this.logonName = logonName;
	}
	public Boolean getUsersOnly() {
		return usersOnly;
	}
	public void setUsersOnly(Boolean usersOnly) {
		this.usersOnly = usersOnly; 
	}
	public String getGroupArtifactId() {
		return groupArtifactId;
	}
	public void setGroupArtifactId(String groupArtifactId) {
		this.groupArtifactId = groupArtifactId;
	}
	public String getPackageName() {
		return packageName;
	}
	public void setPackageName(String packageName) {
		this.packageName = packageName;
	}
	public String getDestinationPath() {
		return destinationPath;
	}
	public void setDestinationPath(String destinationPath) {
		this.destinationPath = destinationPath;
	}
	public String getSchemaName() {
		return schemaName;
	}
	public void setSchemaName(String schemaName) {
		this.schemaName = schemaName;
	}
	public String getConnectionStr() {
		return connectionStr;
	}
	public void setConnectionStr(String connectionStr) {
		this.connectionStr = connectionStr;
	}

	public List<String> getTablesList() {
		return tablesList;
	}
	public void setTablesList(List<String> tablesList) {
		this.tablesList = tablesList;
	}
	public Boolean getUpgrade() { 
		return doUpgrade; 
	}
	public void setUpgrade(Boolean doUpgrade) {
		this.doUpgrade = doUpgrade; 
	}

	public List<FieldDetails> getFilteredFieldsList(List<FieldDetails> fields, boolean forDescriptiveField, Map<String, EnumDetails> enumDetailsMap)
	{
		//String[] types = {"long", "short", "integer", "double", "float", "string", "timestamp", "boolean", "date" , "java.sql.Time", };
		
		List<FieldDetails> fieldsList = new ArrayList<>();
		for (FieldDetails f : fields) {
			if(f.getFieldType().toLowerCase().equalsIgnoreCase("Class [B") && f.getLength() == 1) {
				f.setFieldType("Boolean");
			}
			if(codegenUtils.getSupportedTypesList().contains(f.getFieldType()) || (!forDescriptiveField && f.getIsByteField()) || codegenUtils.isEnumeratedType(enumDetailsMap, f.getFieldType())) {
				fieldsList.add(f);
			}
		}
		return fieldsList;
	}

	public FieldDetails getEntityDescriptionField(String entityName, List<FieldDetails> fields, Map<String,String> descriptiveFields, Map<String, EnumDetails> enumDetailsMap) {

		List<FieldDetails> fieldsList = getFilteredFieldsList(fields, true, enumDetailsMap);
		FieldDetails selected= null;

		for (Map.Entry<String, String> entry : descriptiveFields.entrySet()) {
			if(entityName.equals(entry.getKey()))
			{
				for (FieldDetails f : fieldsList) {
					if(f.getFieldName().equals(entry.getValue()))
					{
						selected = f;
					}
				}
			}
		}

		return selected;
	}

}

