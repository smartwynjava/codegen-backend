package com.fastcode.entitycodegen;

import static com.fastcode.codegen.CodegenConstants.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import javax.persistence.Column;
import javax.persistence.JoinColumn;
import javax.persistence.JoinColumns;
import javax.persistence.OneToMany;
import javax.persistence.OneToOne;
import javax.persistence.Temporal;
import javax.persistence.TemporalType;

import org.apache.commons.lang3.StringUtils;
import org.assertj.core.util.Arrays;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import java.lang.annotation.Annotation;
import java.lang.reflect.Field;
import java.sql.Connection;
import java.sql.SQLException;

import com.fastcode.application.apps.dto.ByteMappingEnum;
import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.commons.logging.LoggingHelper;
import com.google.common.base.CaseFormat;

import lombok.Getter;
import lombok.Setter;

@Component
@Getter @Setter
public class EntityDetails {

	@Autowired
	private LoggingHelper logHelper; 

	@Autowired
	private EntityGeneratorUtils entityGeneratorUtils;

	//Connection conn;

	int count = 1;
	Map<String, FieldDetails> fieldsMap = new HashMap<>();
	Map<String, FieldDetails> allFieldsMap = new HashMap<>();
	Map<String, RelationDetails> allRelationsMap = new HashMap<>();
	Map<String, RelationDetails> relationsMap = new HashMap<>();
	List<String> compositeKeyClasses = new ArrayList<>();
	Map<String,String> primaryKeys = new HashMap<>();

	Map<String, FieldDetails> entitiesDescriptiveFieldMap = new HashMap<>();
	Map<String, FieldDetails> authenticationFieldsMap = null;
	Map<String, String> sortFieldsMap =null;
	Map<String, EnumDetails> enumDetailsMap= new HashMap<>();
	String entityTableName;
	String idClass;

	int backendCodeCount = 0;
	int frontendCodeCount = 0;
	int backendUnitTestCount = 0;
	int backendIntegrationTestCount = 0;
	int frontendUnitTestCount = 0;
	int frontendIntegrationTestCount = 0;

	public Map<String, FieldDetails> getAllFieldsMap() {
		return allFieldsMap;
	}

	public void setAllFieldsMap(Map<String, FieldDetails> allFieldsMap) {
		this.allFieldsMap = allFieldsMap;
	}

	public Map<String, RelationDetails> getAllRelationsMap() {
		return allRelationsMap;
	}

	public void setAllRelationsMap(Map<String, RelationDetails> allRelationsMap) {
		this.allRelationsMap = allRelationsMap;
	}

	public String getIdClass() {
		return idClass;
	}

	public void setIdClass(String idClass) {
		this.idClass = idClass;
	}

	public Map<String, String> getPrimaryKeys() {
		return primaryKeys;
	}

	public void setPrimaryKeys(Map<String, String> primaryKeys) {
		this.primaryKeys = primaryKeys;
	}

	public String getEntityTableName() {
		return entityTableName;
	}

	public void setEntityTableName(String entityTableName) {
		this.entityTableName = entityTableName;
	}

	public Map<String, FieldDetails> getAuthenticationFieldsMap() {
		return authenticationFieldsMap;
	}

	public void setAuthenticationFieldsMap(Map<String, FieldDetails> authenticationFieldsMap) {
		this.authenticationFieldsMap = authenticationFieldsMap;
	}

	public Map<String, FieldDetails> getEntitiesDescriptiveFieldMap() {
		return entitiesDescriptiveFieldMap;
	}

	public void setEntitiesDescriptiveFieldMap(Map<String, FieldDetails> entitiesDescriptiveFieldMap) {
		this.entitiesDescriptiveFieldMap = entitiesDescriptiveFieldMap;
	}

	public Map<String, String> getSortFieldsMap() {
		return sortFieldsMap;
	}

	public void setSortFieldsMap(Map<String, String> sortFieldsMap) {
		this.sortFieldsMap = sortFieldsMap;
	}

	public EntityDetails()
	{

	}

	public EntityDetails(Map<String, FieldDetails> fieldsMap, Map<String, RelationDetails> relationsMap,String tableName, String idClass) {
		super();
		this.fieldsMap = fieldsMap;
		this.relationsMap = relationsMap;
		this.entityTableName = tableName;
		this.idClass = idClass;
	}

	public Map<String, FieldDetails> getFieldsMap() {
		return fieldsMap;
	}

	public void setFieldsMap(Map<String, FieldDetails> fieldsMap) {
		this.fieldsMap = fieldsMap;
	}

	public Map<String, RelationDetails> getRelationsMap() {
		return relationsMap;
	}

	public void setRelationsMap(Map<String, RelationDetails> relationsMap) {
		this.relationsMap = relationsMap;
	}

	public List<String> getCompositeKeyClasses() {
		return compositeKeyClasses;
	}

	public void setCompositeKeyClasses(List<String> compositeKeyClasses) {
		this.compositeKeyClasses = compositeKeyClasses;
	}

	public String getTableName(Annotation[] classAnnotations)
	{
		String tableName = null;
		for (Annotation ann : classAnnotations) {
			if(ann.annotationType().toString().equals("interface javax.persistence.Table"))
			{
				javax.persistence.Table tableAnn =(javax.persistence.Table)ann;
				tableName = tableAnn.name();

				if (tableName.contains("\"")) {
					tableName = tableName.replace("\"", "\\\"");
				}

			}
		}
		return tableName;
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

	public EntityDetails retreiveEntityFieldsAndRships(String className,List<Class<?>> classList, Map<String, String> connectionProps, GenerationInfo info, Connection conn) throws Throwable { 


		String authTable = info.getAuthenticationInfo().getAuthenticationTable();
		String database = "";
		if(connectionProps != null) {
			if(conn==null || conn.isClosed()) {
				conn = entityGeneratorUtils.getDbConnection(connectionProps);
			} 
			
			database = connectionProps.get("database");
		}
		
		Map<String, FieldDetails> fieldsMap = new HashMap<>();
		Map<String, RelationDetails> relationsMap = new HashMap<>();

		//		Map<String, Boolean> autoIncrementFieldsMap = null;
		//		Map<String, Boolean> nullableFieldsMap  = null;
		//		Map<String, String> colDefMap  = null;
		//		if(metaDetails!=null) {
		//			autoIncrementFieldsMap = metaDetails.getAutoIncrementFieldsMap();
		//			nullableFieldsMap  = metaDetails.getNullableFieldsMap();
		//			colDefMap = metaDetails.getColDefinitionMap();
		//		}

		String tableName = null;
		String idClass = className+"Id";
		for (Class<?> currentClass : classList) {
			String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1);
			if (entityName.equals(className)) {
				try {
					Class<?> myClass = currentClass;
					Object classObj = (Object) myClass.newInstance();
					Annotation[] classAnnotations= classObj.getClass().getAnnotations();

					tableName = getTableName(classAnnotations);
					//					if(tableName.contains("\""))
					//					{
					//						tableName = tableName.replace("\"", "\\\"");
					//					}

					MetaDataDetails  metaDetails;
					if(connectionProps !=null) {
						metaDetails = entityGeneratorUtils.getSchema(conn, connectionProps,info.getSchema(),info.getDatabaseName(), tableName, authTable, className);
						enumDetailsMap = metaDetails.getEnumDetailsMap();
					}
					else
					{
						metaDetails = null;
					}
					Field[] fields = classObj.getClass().getDeclaredFields();

					for (Field field : fields) { 
						FieldDetails details = new FieldDetails();

						List<FieldDetails> fieldsList = getFields(className, classList, info, metaDetails);
						for(FieldDetails d : fieldsList)
						{

							if(d.getFieldName().equals(field.getName()))
							{

								if(metaDetails !=null) {
									if(metaDetails.getAutoIncrementFieldsMap() != null && metaDetails.getAutoIncrementFieldsMap().containsKey(d.getFieldName()))
									{
										d.setIsAutogenerated(true);
									}

									if(metaDetails.getNullableFieldsMap() != null && metaDetails.getNullableFieldsMap().containsKey(d.getFieldName()))
									{
										d.setIsNullable(false);
									}

									if(metaDetails.getColDefinitionMap() != null && metaDetails.getColDefinitionMap().containsKey(d.getFieldName().toLowerCase())) {
										d.setColDefinition(metaDetails.getColDefinitionMap().get(d.getFieldName().toLowerCase()));
									}

									if(database.equalsIgnoreCase("mysql")) {
										if(metaDetails.getColSizeMap() != null && (d.getFieldType().equalsIgnoreCase("double") || d.getFieldType().equalsIgnoreCase("bigdecimal") || d.getFieldType().equalsIgnoreCase("float") || d.getFieldType().equalsIgnoreCase("boolean"))) {
											d.setLength(Integer.parseInt(metaDetails.getColSizeMap().get(d.getFieldName().toLowerCase())));
										}

										if(metaDetails.getDecimalDigitMap() != null && (d.getFieldType().equalsIgnoreCase("double") || d.getFieldType().equalsIgnoreCase("bigdecimal") || d.getFieldType().equalsIgnoreCase("float"))) {
											d.setDecimalDigit(Integer.parseInt(metaDetails.getDecimalDigitMap().get(d.getFieldName().toLowerCase())));
										}
									}

									if(database.equalsIgnoreCase("h2") && d.getFieldType().toLowerCase().equalsIgnoreCase("Class [B") && d.getLength() == 1) {
										d.setFieldType("Boolean");
									}

									if(d.getColDefinition() !=null && d.getColDefinition().equalsIgnoreCase("bigserial") && authTable !=null && authTable.equalsIgnoreCase(CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.UPPER_CAMEL, tableName))) {
										d.setColDefinition("bigint");
									}
								}
								details = d;

							}
						}

						RelationDetails relation = new RelationDetails();
						List<JoinDetails> joinDetailsList= new ArrayList<JoinDetails>();
						JoinDetails joinDetails=new JoinDetails();

						Annotation[] annotations = field.getAnnotations();
						relation.setcName(className);
						for (Annotation a : annotations) {

							if (a.annotationType().toString().equals("interface javax.persistence.ManyToOne")) {
								relation.setRelation("ManyToOne");
								relation.setfName(details.getFieldName());
								relation.seteName(StringUtils.capitalize(details.getFieldType()));
								relation.seteModuleName(camelCaseToKebabCase(details.getFieldType()));
								relation.setJoinTableAnno(findRelationTableAnno(details.getFieldType(), classList));

								joinDetails.setJoinEntityName(details.getFieldType());
							}
							if (a.annotationType().toString().equals("interface javax.persistence.OneToOne")) {
								relation.setRelation("OneToOne");
								OneToOne oneToOne= (javax.persistence.OneToOne) a;
								relation.setfName(details.getFieldName());
								relation.seteName(details.getFieldType());
								relation.seteModuleName(camelCaseToKebabCase(details.getFieldType()));
								relation.setJoinTableAnno(findRelationTableAnno(details.getFieldType(), classList));
								joinDetails.setJoinEntityName(details.getFieldType());

								String mappedBy = oneToOne.mappedBy();

								if(!mappedBy.isEmpty())
								{
									relation.setIsParent(true);	
								}

								joinDetails.setMappedBy(mappedBy);
							}

							if (a.annotationType().toString().equals("interface javax.persistence.JoinColumns")) {

								JoinColumns joinColumnsAnnotation = (javax.persistence.JoinColumns) a;
								JoinColumn[] joinColumnArray = joinColumnsAnnotation.value();
								for (JoinColumn j : joinColumnArray) {

									joinDetails=new JoinDetails();
									joinDetails.setJoinEntityName(details.getFieldType());
									String joinColumnName  = j.name();
									if(joinColumnName.isEmpty()) {
										joinColumnName = details.getFieldName();
									}
									//	String referenceCol= CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, j.referencedColumnName()); 
									String referenceCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL,j.referencedColumnName().replace("\"", ""));
									String name=CaseFormat.LOWER_UNDERSCORE .to(CaseFormat.LOWER_CAMEL, joinColumnName.replace("\"", ""));

									if(referenceCol.isEmpty())
									{
										joinDetails.setReferenceColumn(name); 
										joinDetails.setAnnoReferenceCol(joinColumnName);
									}
									else {
										joinDetails.setReferenceColumn(referenceCol);
										joinDetails.setAnnoReferenceCol( j.referencedColumnName());
									}

									String annoJoinCol = joinColumnName;
									if(!annoJoinCol.isEmpty())
									{
										if(annoJoinCol.contains("\""))
										{
											annoJoinCol = annoJoinCol.replace("\"", "\\\"");
										}
									}
									joinDetails.setAnnoJoinColumn(annoJoinCol);
									joinDetails.setJoinColumn(name); 
									if(joinDetails.getJoinColumn().contains("_")) {
										String camelcaseCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, joinDetails.getJoinColumn());
										joinDetails.setJoinColumn(camelcaseCol);
									}

									joinDetails.setIsJoinColumnOptional(j.nullable());
									joinDetails.setIsAutogenerated(details.getIsAutogenerated());

									joinDetails.setJoinColumnDefinition(j.columnDefinition());
									joinDetails.setJoinColumnType(findColumnType(joinDetails.getReferenceColumn(),relation.geteName(), classList));

									joinDetails.setReferenceColumnType(joinDetails.getJoinColumnType());
									//	joinDetails.setReferenceColumnType(findColumnType(joinDetails.getReferenceColumn(), relation.geteName(), classList));
									if(joinDetails.getJoinColumn() !=null) {
										joinDetailsList.add(joinDetails);
									}
								}
							}

							if (a.annotationType().toString().equals("interface javax.persistence.JoinColumn")) {

								JoinColumn joinCol= (javax.persistence.JoinColumn) a;
								String joinColumnName = joinCol.name();
								if(joinColumnName.isEmpty()) {
									joinColumnName = details.getFieldName();
								}
								String annoJoinCol = joinColumnName;
								if(!annoJoinCol.isEmpty())
								{
									if(annoJoinCol.contains("\""))
									{
										annoJoinCol = annoJoinCol.replace("\"", "\\\"");
									}
								}
								joinDetails.setAnnoJoinColumn(annoJoinCol);
								joinDetails.setJoinColumn(joinColumnName.replace("\"", ""));
								if(joinDetails.getJoinColumn().contains("_")) {
									String camelcaseCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, joinDetails.getJoinColumn());
									joinDetails.setJoinColumn(camelcaseCol);
								}
								joinDetails.setIsJoinColumnOptional(joinCol.nullable());

								String columnType = joinCol.columnDefinition();
								String refrenceCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL,joinCol.referencedColumnName().replace("\"", ""));

								joinDetails.setJoinColumnType(mapDatabaseTypeToJavaClass(database, columnType));

								if (joinDetails.getJoinColumn() != null) {
									joinDetails.setIsAutogenerated(details.getIsAutogenerated());

									if(refrenceCol == null || refrenceCol.isEmpty()) {
										Map<String, String> pKeyMap = findPrimaryKey(relation.geteName(), classList);

										for(Map.Entry<String, String> pk : pKeyMap.entrySet())
										{
											String referenceColumn = pk.getKey();
											if(columnType.isEmpty() || joinDetails.getJoinColumnType().equals("") )
												joinDetails.setJoinColumnType(pk.getValue());
											if (!referenceColumn.isEmpty()) {
												joinDetails.setReferenceColumn(referenceColumn);
												joinDetails.setReferenceColumnType(pk.getValue());

											}
										}
									}
									else {
										if(columnType.isEmpty() || joinDetails.getJoinColumnType().equals("") ) {
											joinDetails.setJoinColumnType(findColumnType(joinDetails.getJoinColumn(), className, classList));
										}
										joinDetails.setReferenceColumn(refrenceCol);
										joinDetails.setReferenceColumnType(findColumnType(refrenceCol, relation.geteName(), classList));
										if(joinDetails.getJoinColumnType() == null) {
											joinDetails.setJoinColumnType(joinDetails.getReferenceColumnType());
											joinDetails.setMethodName(relation.getcName() + "UniqueKey");
											joinDetails.setIsUniqueFk(true);
										}
									}
								}
							}

							if (a.annotationType().toString().equals("interface javax.persistence.OneToMany")) {
								String relationalEntity = a.toString();
								OneToMany oneToMany=(javax.persistence.OneToMany) a;

								String entityPackage = "";
								String targetEntity = "";
								String[] word = relationalEntity.split("[\\(,//)]");
								for (String s : word) {
									if (s.contains("targetEntity")) {

										String[] value;
										if(s.contains(" ")) {
											value = s.split(" ");
										}
										else {
											value = s.split("=");
										}
										if(value.length>1)
										{
											entityPackage = value[1];
										}
										if(entityPackage.contains(".class")) {
											targetEntity = entityPackage.substring(0,entityPackage.lastIndexOf('.'));
											targetEntity = targetEntity.substring(targetEntity.lastIndexOf(".")+1);
										}
										else {
											targetEntity = entityPackage.substring(entityPackage.lastIndexOf(".")+1);
										}
									}
								}

								relation.setRelation(ONE_TO_MANY);
								relation.setfName(details.getFieldName());
								details.setFieldName(targetEntity.toLowerCase());
								details.setFieldType(targetEntity);
								relation.seteName(StringUtils.capitalize(targetEntity));
								relation.seteModuleName(camelCaseToKebabCase(targetEntity));
								relation.setJoinTableAnno(findRelationTableAnno(details.getFieldType(), classList));
								joinDetails.setJoinEntityName(details.getFieldType());

								String mappedBy = oneToMany.mappedBy();
								joinDetails.setMappedBy(mappedBy);

								joinDetails.setJoinColSetFieldName(mappedBy);
							}

						}

						if (relation.geteName() != null) {
							if(joinDetailsList.isEmpty())
								joinDetailsList.add(joinDetails);

							joinDetailsList.sort( (u1, u2) -> { 
								return u1.getJoinColumn().toLowerCase().compareTo(u2.getJoinColumn().toLowerCase());}); 
							relation.setJoinDetails(joinDetailsList);
							List<FieldDetails> fList = getFields(relation.geteName(), classList, info, metaDetails);
							for(FieldDetails f : fList) {
								if(metaDetails !=null) {
									
									if(metaDetails.getAutoIncrementFieldsMap() != null && metaDetails.getAutoIncrementFieldsMap().containsKey(f.getFieldName()))
										f.setIsAutogenerated(true);

									if(metaDetails.getNullableFieldsMap() != null && metaDetails.getNullableFieldsMap().containsKey(f.getFieldName()))
									{
										f.setIsNullable(false);
									}
								}
							}
							relation.setfDetails(fList);
							relationsMap.put(StringUtils.capitalize(className) + "-" + StringUtils.capitalize(relation.geteName()) + count, relation);
							count++;
						}

						details.setFieldRelation(relation.getRelation());
						if(details.getFieldName() !=null) {
							fieldsMap.put(details.getFieldName(), details);
						}

					}
				} catch (InstantiationException e) {
				//	finalize(conn);
					logHelper.getLogger().error("InstantiationException : ", e.getMessage());
					e.printStackTrace();
				} catch (IllegalAccessException e) {
				//	finalize(conn);
					logHelper.getLogger().error("IllegalAccessException : ", e.getMessage());
					e.printStackTrace();
				} catch (SQLException e) {
					finalize(conn);
					logHelper.getLogger().error("SQL Exception: ", e.getMessage());
					e.printStackTrace();
					throw new Exception("SQL Exception while generation "+ e.getMessage());
				} catch (NumberFormatException e) {
					logHelper.getLogger().error("Error while parsing: ", e.getMessage());
					e.printStackTrace();
				} catch (Exception e) {
					finalize(conn);
					logHelper.getLogger().error("Exception : ", e.getMessage());
					e.printStackTrace();
					throw new Exception("Error while generation "+ e.getMessage());
				}
			}
		}

		Map<String, FieldDetails> sortedMap = new TreeMap<String, FieldDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedMap.putAll(fieldsMap);

		Map<String, RelationDetails> sortedRelationsMap = new TreeMap<String, RelationDetails>(String.CASE_INSENSITIVE_ORDER);
		sortedRelationsMap.putAll(relationsMap);

		EntityDetails entityDetails =  new EntityDetails(sortedMap, sortedRelationsMap,tableName, idClass);
		entityDetails.setEnumDetailsMap(enumDetailsMap);

		return entityDetails;
	}


	public String findColumnType(String refCol, String className, List<Class<?>> classList) {

		String fieldType = null;
		for (Class<?> currentClass : classList) {
			String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1);
			if (entityName.equals(className)) {

				Field[] fields = getFieldsListFromClass(currentClass);
				for (Field field : fields) {
					Annotation[] annotations = field.getDeclaredAnnotations();

					if(field.getName().toLowerCase().equals(refCol.toLowerCase())) {

						String str = field.getType().toString();
						int index = str.lastIndexOf('.') + 1;
						fieldType = str.substring(index);
						if(fieldType.equalsIgnoreCase("int"))
						{
							fieldType="Integer";
						}
						fieldType = fieldType.substring(0, 1).toUpperCase() + fieldType.substring(1);

						for (Annotation a : annotations) {
							if (a.annotationType().toString().equals("interface javax.persistence.Temporal")) {

								Temporal temporal = (javax.persistence.Temporal) a;
								TemporalType t = temporal.value();
								if(t.toString().equals("TIME"))
								{
									fieldType = "java.sql.Time";

								}
							}
						}
					}
				}
			}
		}

		return fieldType;

	}

	public String findRelationTableAnno(String className, List<Class<?>> classList) {
		String tableName = null;

		for (Class<?> currentClass : classList) {
			String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1);
			if (entityName.equals(className)) {

				Class<?> myClass = currentClass;
				Object classObj;
				try {
					classObj = (Object) myClass.newInstance();

					Annotation[] classAnnotations= classObj.getClass().getAnnotations();

					tableName = getTableName(classAnnotations);
					//					if(tableName.contains("\""))
					//					{
					//						tableName = tableName.replace("\"", "\\\"");
					//					}

					return tableName;
				} catch (InstantiationException e) {
					// TODO Auto-generated catch block
					e.printStackTrace();
				} catch (IllegalAccessException e) {
					// TODO Auto-generated catch block
					e.printStackTrace();
				}
			}
		}

		return tableName;
	}

	public Map<String,String> findPrimaryKey(String className, List<Class<?>> classList) {
		String primaryKey = null;
		String fieldType = null;
		Map<String,String> pKeyMap = new HashMap<String,String>();

		for (Class<?> currentClass : classList) {
			String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1);
			if (entityName.equals(className)) {

				Field[] fields = getFieldsListFromClass(currentClass);
				for (Field field : fields) {
					Annotation[] annotations = field.getDeclaredAnnotations();

					for (Annotation a : annotations) {
						if (a.annotationType().toString().equals("interface javax.persistence.Id")) {
							primaryKey = field.getName();
							String str = field.getType().toString();
							int index = str.lastIndexOf('.') + 1;
							fieldType = str.substring(index);
							if(fieldType.equalsIgnoreCase("int"))
							{
								fieldType="Integer";
							}
							fieldType = fieldType.substring(0, 1).toUpperCase() + fieldType.substring(1);

							pKeyMap.put(primaryKey,fieldType);

						}

						if (a.annotationType().toString().equals("interface javax.persistence.Temporal")) {

							Temporal temporal = (javax.persistence.Temporal) a;
							TemporalType t = temporal.value();
							if(t.toString().equals("TIME") && primaryKey !=null)
							{
								fieldType = "java.sql.Time";
								pKeyMap.put(primaryKey,fieldType);
							}
						}
					}
				}


			}
		}
		return pKeyMap;
	}

	public Field[] getFieldsListFromClass(Class<?> myClass)
	{

		Object classObj;
		try {
			classObj = (Object) myClass.newInstance();
			Field[] fields = classObj.getClass().getDeclaredFields();
			return fields;
		} catch (InstantiationException e) {
			logHelper.getLogger().error("InstantiationException : ", e.getMessage());
			throw new InternalError("Internal Error Occured");
		} catch (IllegalAccessException e) {
			logHelper.getLogger().error("IllegalAccessException : ", e.getMessage());
			throw new InternalError("Internal Error Occured");
		}

	}

	public List<FieldDetails> getFields(String className, List<Class<?>> classList, GenerationInfo info,MetaDataDetails  metaDetails) throws InstantiationException, IllegalAccessException {
		List<FieldDetails> fieldsList = new ArrayList<FieldDetails>();
		String authTable = info.getAuthenticationInfo().getAuthenticationTable();

		String database = "";
		String tableName;
		Map<String, String> connectionProps = entityGeneratorUtils.parseConnectionString(info);
		if(connectionProps != null) {
			database = connectionProps.get("database");
		}
		
		for (Class<?> currentClass : classList) {
			String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1);
			if (entityName.equals(className)) {
				Class<?> myClass = currentClass;
				Object classObj = (Object) myClass.newInstance();
				Annotation[] classAnnotations= classObj.getClass().getAnnotations();
				tableName = getTableName(classAnnotations);

				Field[] fields = getFieldsListFromClass(currentClass);
				for (Field field : fields) {
					if(!field.getName().equalsIgnoreCase("versiono")) {
						FieldDetails details = new FieldDetails();
						String str = field.getType().toString();
						int index = str.lastIndexOf(".") + 1;
						details.setFieldName(field.getName());

						String fieldType=str.substring(index);

						if(fieldType.equals("int"))
						{
							fieldType="Integer"; 
						}
						fieldType = fieldType.substring(0, 1).toUpperCase() + fieldType.substring(1);

						details.setFieldType(fieldType);
						Annotation[] annotations = field.getAnnotations();

						for (Annotation a : annotations) {

							if (a.annotationType().toString().equals("interface javax.persistence.Column")) {
								Column column=(javax.persistence.Column) a;
								String colName = column.name();
								if(!colName.isEmpty())
								{
									if(colName.contains("\""))
									{
										colName = colName.replace("\"", "\\\"");
									}

									details.setAnnoColName(colName);
								}
								if(column.length() > 10485760 ) {	
									details.setLength(0);
								} else {
									details.setLength(column.length());
								}
								if(details.getIsNullable()) {
									details.setIsNullable(column.nullable());
								}
								//								System.out.println("FieldName " + details.getFieldName() + "  coldef = " + column.columnDefinition()
								//								+ " typee = " + details.getFieldType());
								if(column.columnDefinition() !=null ) {
									if(column.columnDefinition().equals("_int4")) {
										details.setColDefinition(column.columnDefinition());
										details.setFieldType("List<Integer>");
										details.setArrayType("list-array");
									}
									if(column.columnDefinition().equals("_varchar") || column.columnDefinition().equals("_text")) {
										details.setColDefinition(column.columnDefinition());
										details.setFieldType("List<String>");
										details.setArrayType("list-array");
									}
									if(column.columnDefinition().equals("_int8")) {
										details.setColDefinition(column.columnDefinition());
										details.setFieldType("List<Long>");
										details.setArrayType("list-array");
									}
									if(column.columnDefinition().equals("_float8") ) {
										details.setColDefinition(column.columnDefinition());
										details.setFieldType("List<Double>");
										details.setArrayType("list-array");
									}
									if(column.columnDefinition().equals("_uuid") ) {
										details.setColDefinition(column.columnDefinition());
										details.setFieldType("List<UUID>");
										details.setArrayType("list-array");
									}
									if(column.columnDefinition().equals("_boolean") || column.columnDefinition().equals("_bool") ) {
										details.setColDefinition(column.columnDefinition());
										details.setFieldType("List<Boolean>");
										details.setArrayType("list-array");
									}
								}

							}
							if (a.annotationType().toString().equals("interface javax.persistence.Id")) {
								details.setIsPrimaryKey(true);
								details.setIsNullable(false);
							}

							if (a.annotationType().toString().equals("interface javax.persistence.Temporal")) {

								Temporal temporal = (javax.persistence.Temporal) a;
								TemporalType t = temporal.value();
								details.setTemporalType(t.toString());
								if(t.toString().equals("TIME"))
								{
									details.setFieldType("java.sql.Time");
								}

							}
						}

						if(metaDetails != null) {
							
							if(metaDetails.getAutoIncrementFieldsMap() != null && metaDetails.getAutoIncrementFieldsMap().containsKey(details.getFieldName()))
							{
								details.setIsAutogenerated(true);
							}

							if(metaDetails.getNullableFieldsMap() != null && metaDetails.getNullableFieldsMap().containsKey(details.getFieldName()))
							{
								details.setIsNullable(false);
							}

							if(metaDetails.getColDefinitionMap() != null && metaDetails.getColDefinitionMap().containsKey(details.getFieldName().toLowerCase())) {
								details.setColDefinition(metaDetails.getColDefinitionMap().get(details.getFieldName().toLowerCase()));
								if(entityGeneratorUtils.getSupportedByteArrayTypes(info.getDatasourceType())
										.contains(metaDetails.getColDefinitionMap().get(details.getFieldName().toLowerCase()))
										) {
									if(info.getByteFieldsMapping() !=null && info.getByteFieldsMapping().get(className) != null) {
											
										String mappedFieldType = info.getByteFieldsMapping().get(className).get(field.getName()).getLabel();
										if(mappedFieldType.equals(ByteMappingEnum.BINARY_FILE.getLabel())) {
											mappedFieldType = "byte[]";
										}
										details.setFieldType(mappedFieldType);
									}
									details.setIsByteField(true);
								}

							}

							if(database.equalsIgnoreCase("mysql")) {
								if(metaDetails.getColSizeMap() != null && metaDetails.getColSizeMap().get(details.getFieldName().toLowerCase()) !=null && (details.getFieldType().equalsIgnoreCase("double") || details.getFieldType().equalsIgnoreCase("bigdecimal") || details.getFieldType().equalsIgnoreCase("float") || details.getFieldType().equalsIgnoreCase("boolean"))) {
									details.setLength(Integer.parseInt(metaDetails.getColSizeMap().get(details.getFieldName().toLowerCase())));
								}

								if(metaDetails.getDecimalDigitMap() != null && metaDetails.getDecimalDigitMap().get(details.getFieldName().toLowerCase()) !=null  && (details.getFieldType().equalsIgnoreCase("double") || details.getFieldType().equalsIgnoreCase("bigdecimal") || details.getFieldType().equalsIgnoreCase("float"))) {
									details.setDecimalDigit(Integer.parseInt(metaDetails.getDecimalDigitMap().get(details.getFieldName().toLowerCase())));
								}
							}

							if(database.equalsIgnoreCase("h2") && details.getFieldType().toLowerCase().equalsIgnoreCase("Class [B") && details.getLength() == 1) {
								details.setFieldType("Boolean");
							}

							if(details.getColDefinition() !=null && details.getColDefinition().equalsIgnoreCase("bigserial") && authTable !=null && authTable.equalsIgnoreCase(tableName)) {
								details.setColDefinition("bigint");
							}
							
							if(!metaDetails.getEnumDetailsMap().isEmpty()) {
								for(EnumDetails md : metaDetails.getEnumDetailsMap().values()) {

									if(md.getEnumTable().equalsIgnoreCase(entityName.toLowerCase()) && md.getEnumColumn().equalsIgnoreCase(details.getFieldName().toLowerCase())) {
										details.setFieldType(StringUtils.capitalize(md.getEnumName()));
										if(database.equalsIgnoreCase("postgres")) {
											details.setColDefinition(md.getEnumName());
										}
										details.setEnumValues(md.getEnumValues());
										details.setEnum(true);
									}
								}
							}
						}


						fieldsList.add(details);
					}


				}
			}
		}

		//		if(conn !=null) {
		//		conn.close();
		//		}
		//	    try {
		//			finalize();
		//		} catch (Throwable e) {
		//			// TODO Auto-generated catch block
		//			e.printStackTrace();
		//		}

		return fieldsList;
	}

	public String mapDatabaseTypeToJavaClass(String database, String databaseType)
	{
		databaseType = databaseType.toLowerCase();
		if(database.equals("postgresql")) {

			String[] longTypearr = {"bigserial", "int8", "bigint"};
			List longTypeList = Arrays.asList(longTypearr);

			String[] integerTypearr = {"serial", "int4", "int", "int unsigned", "integer", "smallserial", "smallint"};
			List integerTypeList = Arrays.asList(integerTypearr);

			String[] doubleTypearr = {"decimal", "float8", "money", "double precision"};
			List doubleTypeList = Arrays.asList(doubleTypearr);

			String[] stringTypearr = {"bpchar", "cidr", "inet", "bit varying", "macaddr", "varchar", "json", "jsonb", "xml"};
			List stringTypeList = Arrays.asList(stringTypearr);


			if (longTypeList.contains(databaseType)) {
				return "Long";
			}
			else if(integerTypeList.contains(databaseType)) {
				return "Integer";
			}
			else if(databaseType.equals("smallserial") || databaseType.equalsIgnoreCase("int2")) {
				return "Short";
			}
			else if(doubleTypeList.contains(databaseType)) {
				return "Double";
			}
			else if(databaseType.equalsIgnoreCase("numeric")) {
				return "BigDecimal";
			}
			else if(databaseType.equalsIgnoreCase("real") || databaseType.equalsIgnoreCase("float4")) {
				return "Float";
			}
			else if(databaseType.equalsIgnoreCase("timestamp")) {
				return "LocalDateTime";
			}
			else if(databaseType.equalsIgnoreCase("timestamptz")) {
				return "OffsetDateTime";
			}
			else if(databaseType.equalsIgnoreCase("timetz")) {
				return "OffsetTime";
			}
			else if(databaseType.equalsIgnoreCase("date")) {
				return "LocalDate";
			}
			else if(databaseType.equalsIgnoreCase("Time")) {
				return "LocalTime";
			}

			else if(stringTypeList.contains(databaseType)) {
				return "String";
			}
			else if(databaseType.equalsIgnoreCase("boolean") || databaseType.equalsIgnoreCase("bool") || databaseType.equalsIgnoreCase("bit")) {
				return "Boolean";
			}
			else if(databaseType.equalsIgnoreCase("uuid")) {
				return "UUID";
			}
			else if(databaseType.equalsIgnoreCase("_int4")) {
				return "List<Integer>";
			}
			else if(databaseType.equalsIgnoreCase("_varchar") || databaseType.equalsIgnoreCase("_text")) {
				return "List<String>";
			}
			else if(databaseType.equalsIgnoreCase("_int8")) {
				return "List<Long>";
			}
			else if(databaseType.equalsIgnoreCase("_float8")) {
				return "List<Double>";
			}
			else if(databaseType.equalsIgnoreCase("_uuid")) {
				return "List<UUID>";
			}
			else if(databaseType.equalsIgnoreCase("_boolean") || databaseType.equalsIgnoreCase("_bool")) {
				return "List<Boolean>";
			}
			else if(databaseType.equalsIgnoreCase("bytea") || databaseType.equalsIgnoreCase("_bytea")) {
				return "byte[]";
			}
		}

		else if(database.equals("mysql")) {
			databaseType = databaseType.toUpperCase();
			String[] longTypearr = {"BIGINT"};
			List longTypeList = Arrays.asList(longTypearr);

			String[] integerTypearr = {"INT", "INT UNSIGNED","MEDIUMINT", "MEDIUMINT UNSIGNED", "INTEGER","INTEGER UNSIGNED"};
			List integerTypeList = Arrays.asList(integerTypearr);

			String[] booleanTypearr = {"BIT(1)", "TINYINT(1)"};
			List booleanTypeList = Arrays.asList(booleanTypearr);
			
			String[] byteArray = {"binary", "varbinary", "blob", "longblob", "mediumblob" , "tinyblob"};
			List byteArrayTypeList = Arrays.asList(byteArray);
			
			if (byteArrayTypeList.contains(databaseType)) {
				return "byte[]";				
			}
			else if (longTypeList.contains(databaseType)) {
				return "Long";				
			}
			else if (databaseType.equalsIgnoreCase("TINYINT") || databaseType.equalsIgnoreCase("TINYINT UNSIGNED") || databaseType.equalsIgnoreCase("SMALLINT") || databaseType.equalsIgnoreCase("SMALLINT UNSIGNED")) {
				return "Short";
			}
			else if(integerTypeList.contains(databaseType)) {
				return "Integer";
			}
			else if(booleanTypeList.contains(databaseType)) {
				return "Boolean";
			}
			else if (databaseType.equalsIgnoreCase("DECIMAL") || databaseType.equalsIgnoreCase("DOUBLE"))
			{
				return "BigDecimal";
			}
			else if (databaseType.equalsIgnoreCase("FLOAT"))
			{
				return "Float";
			}
			else if (databaseType.equalsIgnoreCase("BIGINT UNSIGNED"))
			{
				return "BigInteger";
			}
			else if (databaseType.equalsIgnoreCase("DATETIME") || databaseType.equalsIgnoreCase("TIMESTAMP"))
			{
				return "LocalDateTime";
			}
			else if (databaseType.equalsIgnoreCase("YEAR") || databaseType.equalsIgnoreCase("DATE"))
			{
				return "LocalDate";
			}
			else if (databaseType.equalsIgnoreCase("TIME"))
			{
				return "LocalTime";
			}

		}
		else if(database.equals("sqlserver")) {
			if (databaseType.equalsIgnoreCase("nvarchar") || databaseType.equalsIgnoreCase("nchar") || databaseType.equalsIgnoreCase("ntext"))
			{
				return "String";
			}

			else if (databaseType.equalsIgnoreCase("int identity"))
			{
				return "Integer";
			}

			else if (databaseType.equalsIgnoreCase("bigint"))
			{
				return "BigInteger";
			}

			else if(databaseType.equalsIgnoreCase("timestamp") || databaseType.equalsIgnoreCase("datetime") || databaseType.equalsIgnoreCase("datetime2") || databaseType.equalsIgnoreCase("smalldatetime")) {
				return "LocalDateTime";
			}
			else if(databaseType.equalsIgnoreCase("datetimeoffset")) {
				return "OffsetDateTime";
			}
			else if(databaseType.equalsIgnoreCase("date")) {
				return "LocalDate";
			}
			else if(databaseType.equalsIgnoreCase("time")) {
				return "LocalTime";
			}

			else if (databaseType.equalsIgnoreCase("smallint") || databaseType.equalsIgnoreCase("tinyint"))
			{
				return "Short";
			}

			else if (databaseType.equalsIgnoreCase("bit"))
			{
				return "Boolean";
			}

			else if (databaseType.equalsIgnoreCase("money") || databaseType.equalsIgnoreCase("real"))
			{
				return "Double";
			}
		}

		else if(database.equals("oracle")) {

			if (databaseType.equalsIgnoreCase("NVARCHAR2"))
			{
				return "String";
			}
			else if (databaseType.equalsIgnoreCase("BINARY_FLOAT"))
			{
				return "Float";
			}
			else if (databaseType.equalsIgnoreCase("BINARY_DOUBLE") || databaseType.equalsIgnoreCase("FLOAT"))
			{
				return "Double";
			}
			else if (databaseType.equalsIgnoreCase("NUMBER"))
			{
				return "BigDecimal";
			}
			else if (databaseType.equalsIgnoreCase("DATE"))
			{
				return "LocalDate";
			}
			else if (databaseType.equalsIgnoreCase("TIMESTAMP(6)"))
			{
				return "LocalDateTime";
			}
			else if (databaseType.equalsIgnoreCase("TIMESTAMP(6) WITH TIME ZONE") || databaseType.equalsIgnoreCase("TIMESTAMP(6) WITH LOCAL TIME ZONE") )
			{
				return "OffsetDateTime";
			}
		}

		return "";
	}

	public Map<String, RelationDetails> FindOneToManyJoinColFromChildEntity ( 
			Map<String, RelationDetails> relationMap, List<Class<?>> classList, String database) { 
		for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) { 
			if (entry.getValue().getRelation().equals(ONE_TO_MANY)) { 

				for (Class<?> currentClass : classList) { 
					String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1); 
					if (entityName.equals(entry.getValue().geteName())) {

						Field[] fields = getFieldsListFromClass(currentClass);

						List<JoinDetails> joinDetailsList = new ArrayList<JoinDetails>();

						for (Field field : fields) { 
							JoinDetails joinDetails = new JoinDetails();

							String fieldname = field.getName();

							Annotation[] annotations = field.getAnnotations(); 

							for (Annotation a : annotations) { 

								if (a.annotationType().toString().equals("interface javax.persistence.JoinColumns")) {

									JoinColumns joinColumnsAnnotation = (javax.persistence.JoinColumns) a;
									JoinColumn[] joinColumnArray = joinColumnsAnnotation.value();

									for (JoinColumn jCol : joinColumnArray) {
										joinDetails=new JoinDetails();
										String joinColumnName = jCol.name();
										if(joinColumnName.isEmpty()) {
											joinColumnName = fieldname;
										}
										String annoJoinCol = joinColumnName;
										if(!annoJoinCol.isEmpty())
										{
											if(annoJoinCol.contains("\""))
											{
												annoJoinCol = annoJoinCol.replace("\"", "\\\"");
											}
										}
										joinDetails.setAnnoJoinColumn(annoJoinCol);
										joinDetails.setJoinEntityName(StringUtils.capitalize(entry.getValue().geteName()));
										joinDetails.setJoinColEntityName(fieldname);

						//				String ref=CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, jCol.referencedColumnName()); 
										String referenceCol = jCol.referencedColumnName().replace("\"", "");
										String name=CaseFormat.LOWER_UNDERSCORE .to(CaseFormat.LOWER_CAMEL, joinColumnName);

										if(referenceCol.isEmpty())
										{
											joinDetails.setReferenceColumn(name); 
											joinDetails.setAnnoReferenceCol(joinColumnName);
										}
										else {
											joinDetails.setReferenceColumn(referenceCol);
											joinDetails.setAnnoReferenceCol(jCol.referencedColumnName());
										}

										joinDetails.setJoinColumn(joinColumnName.replace("\"", ""));
										if(joinDetails.getJoinColumn().contains("_")) {
											String camelcaseCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, joinDetails.getJoinColumn());
											joinDetails.setJoinColumn(camelcaseCol);
										}
										joinDetails.setIsJoinColumnOptional(jCol.nullable());

							//			String columnType =jCol.columnDefinition();
										//
										//										joinDetails.setJoinColumnType(mapDatabaseTypeToJavaClass(database, columnType));
										joinDetails.setJoinColumnType(findColumnType(joinDetails.getReferenceColumn(),entry.getValue().getcName(), classList));

										joinDetails.setReferenceColumnType(joinDetails.getJoinColumnType());
										//		joinDetails.setReferenceColumnType(findColumnType(joinDetails.getReferenceColumn(), entry.getValue().geteName(), classList));

										if(joinDetails.getJoinColumn() !=null) {
											joinDetailsList.add(joinDetails);
										}

									}
									entry.getValue().setJoinDetails(joinDetailsList);

								}
								if (a.annotationType().toString().equals("interface javax.persistence.JoinColumn")) { 

									JoinColumn joinCol =  (javax.persistence.JoinColumn) a;
									joinDetails.setJoinEntityName(entry.getValue().geteName());
									String joinColumnName = joinCol.name();
									if(joinColumnName.isEmpty()) {
										joinColumnName = fieldname;
									}
									if (fieldname.toLowerCase().contains((entry.getValue().getcName().toLowerCase()))) {
										joinDetails.setJoinColumn(joinColumnName.replace("\"", ""));
										if(joinDetails.getJoinColumn().contains("_")) {
											String camelcaseCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, joinDetails.getJoinColumn());
											joinDetails.setJoinColumn(camelcaseCol);
										}

									}

									String annoJoinCol = joinColumnName;
									if(!annoJoinCol.isEmpty())
									{
										if(annoJoinCol.contains("\""))
										{
											annoJoinCol = annoJoinCol.replace("\"", "\\\"");
										}
									}
									joinDetails.setAnnoJoinColumn(annoJoinCol);
									joinDetails.setJoinColEntityName(fieldname);
									joinDetails.setIsJoinColumnOptional(joinCol.nullable()); 

									String columnType = joinCol.columnDefinition(); 
									String refrenceCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL,joinCol.referencedColumnName().replace("\"", ""));
									joinDetails.setJoinColumnDefinition(columnType);
									joinDetails.setJoinColumnType(mapDatabaseTypeToJavaClass(database, columnType));

									if (joinDetails.getJoinColumn() != null) {
										if(refrenceCol == null || refrenceCol.isEmpty()) {
											Map<String, String> pKeyMap = findPrimaryKey(entry.getValue().getcName(), classList);

											for(Map.Entry<String, String> pk : pKeyMap.entrySet())
											{
												String referenceColumn = pk.getKey();
												if(columnType.isEmpty())
													joinDetails.setJoinColumnType(pk.getValue());
												if (!referenceColumn.isEmpty())
													joinDetails.setReferenceColumn(referenceColumn);
											}

										} else  {
											if(columnType.isEmpty() || joinDetails.getJoinColumnType().equals("") )
												joinDetails.setJoinColumnType(findColumnType(joinDetails.getJoinColumn(), entry.getValue().getcName(), classList));
											joinDetails.setReferenceColumn(refrenceCol);
											joinDetails.setReferenceColumnType(findColumnType(refrenceCol, entry.getValue().getcName(), classList));
											if(joinDetails.getJoinColumnType() == null) {
												joinDetails.setJoinColumnType(joinDetails.getReferenceColumnType());
												joinDetails.setMethodName(entry.getValue().geteName() + "UniqueKey");
												joinDetails.setIsUniqueFk(true);
											}
										}

										String s =  entry.getValue().getfName().toLowerCase().replace(entry.getValue().geteName().toLowerCase(),"");
										String s1 = fieldname.toLowerCase().replace(entry.getValue().getcName().toLowerCase(),"");
										s = s.replace("s","");
										s1 = s1.replace("s", "");
										if(s.equals(s1)) {

											joinDetailsList.add(joinDetails);
											entry.getValue().setJoinDetails(joinDetailsList);
										}
									}
								} 
							} 
						} 
					} 
				} 
			} 

		} 
		return relationMap; 
	} 

	public Map<String, RelationDetails> findManyToOneRelationFieldNameFromParentEntity ( 
			Map<String, RelationDetails> relationMap, List<Class<?>> classList) { 
		for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) { 
			if (entry.getValue().getRelation().equals(MANY_TO_ONE)) { 

				for (Class<?> currentClass : classList) { 
					String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1); 
					if (entityName.equals(entry.getValue().geteName())) {

						Field[] fields = getFieldsListFromClass(currentClass);
						List<JoinDetails> joinDetailsList = entry.getValue().getJoinDetails();

						for (Field field : fields) { 


							String fieldname = field.getName();

							Annotation[] annotations = field.getAnnotations(); 

							for (Annotation a : annotations) { 
								if (a.annotationType().toString().equals("interface javax.persistence.OneToMany")) {

									OneToMany otm =  (javax.persistence.OneToMany) a;
									String targetEntity = otm.targetEntity().toString().substring(otm.targetEntity().toString().lastIndexOf('.') + 1);
									for(JoinDetails j : joinDetailsList)
									{
										if(j.getJoinEntityName().equals(entry.getValue().geteName()) && entry.getValue().getcName().equals(targetEntity))
										{
											//											String s =  entry.getValue().getfName().toLowerCase().replace(entry.getValue().geteName().toLowerCase(),"");
											//											String s1 = fieldname.toLowerCase().replace(entry.getValue().getcName().toLowerCase(),"");
											//											
											//											s = s.replace("s","");
											//											s1 = s1.replace("s", "");
											//											if(!s.isEmpty()) {
											//												char lastCharS = s.charAt(s.length() - 1);
											//												if(Character.isDigit(lastCharS) || lastCharS == 's')
											//												{
											//													s = s.substring(0,s.length() - 1 );
											//												}
											//											}
											//											if(!s1.isEmpty()) {
											//												char lastCharS1 = s1.charAt(s1.length() - 1);
											//												if(Character.isDigit(lastCharS1) || lastCharS1 == 's')
											//												{
											//													s1 = s1.substring(0,s1.length() - 1 );
											//												}
											//											}
											if(entry.getValue().getfName().equals(otm.mappedBy())) {
												j.setJoinColSetFieldName(fieldname);

											}
											if(entry.getValue().getcName().equals(entry.getValue().geteName()) && fieldname.toLowerCase().contains(entry.getValue().getfName().toLowerCase())) {
												j.setJoinColSetFieldName(fieldname);
											}
										}
									}
								}
							}
						} 
					}
				}
			}
		}
		return relationMap; 
	} 

	public Map<String, RelationDetails> findOneToOneRelationFieldNameFromParentEntity ( 
			Map<String, RelationDetails> relationMap, List<Class<?>> classList) { 
		for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) { 
			if (entry.getValue().getRelation().equals(ONE_TO_ONE) && !entry.getValue().getIsParent()) { 

				for (Class<?> currentClass : classList) { 
					String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1); 
					if (entityName.equals(entry.getValue().geteName())) {

						Field[] fields = getFieldsListFromClass(currentClass);
						List<JoinDetails> joinDetailsList = entry.getValue().getJoinDetails();

						for (Field field : fields) { 


							String fieldname = field.getName();

							Annotation[] annotations = field.getAnnotations(); 

							for (Annotation a : annotations) { 
								if (a.annotationType().toString().equals("interface javax.persistence.OneToOne")) {

									for(JoinDetails j : joinDetailsList)
									{
										if(j.getJoinEntityName().equals(entry.getValue().geteName()))
										{

											String s =  entry.getValue().getfName().toLowerCase().replace(entry.getValue().geteName().toLowerCase(),"");
											String s1 = fieldname.toLowerCase().replace(entry.getValue().getcName().toLowerCase(),"");
											if(!s.isEmpty()) {
												char lastCharS = s.charAt(s.length() - 1);
												if(Character.isDigit(lastCharS) || lastCharS == 's')
												{
													s = s.substring(0,s.length() - 1 );
												}
											}
											if(!s1.isEmpty()) {
												char lastChar = s1.charAt(s1.length() - 1);
												if(Character.isDigit(lastChar) || lastChar == 's')
												{
													s1 = s1.substring(0,s1.length() - 1 );
												}
											}
											if(s.equals(s1)) {
												j.setJoinColSetFieldName(fieldname);
											}
											if(entry.getValue().getcName().equals(entry.getValue().geteName()) && fieldname.toLowerCase().contains(entry.getValue().getfName().toLowerCase())) {
												j.setJoinColSetFieldName(fieldname);
											}
										}
									}
								}
							}
						} 
					}
				}
			}
		}
		return relationMap; 
	} 


	public Map<String, RelationDetails> FindOneToOneJoinColFromChildEntity( 
			Map<String, RelationDetails> relationMap, List<Class<?>> classList, String database) { 
		for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) { 
			if (entry.getValue().getRelation().equals(ONE_TO_ONE) && entry.getValue().getIsParent()) { 
				for (Class<?> currentClass : classList) { 
					String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1); 
					if (entityName.equals(entry.getValue().geteName())) {

						Field[] fields = getFieldsListFromClass(currentClass);
						List<JoinDetails> joinDetailsList = new ArrayList<JoinDetails>();
						List<JoinDetails> childJoinDetailsList=entry.getValue().getJoinDetails();
						for (Field field : fields) { 
							JoinDetails joinDetails = new JoinDetails();

							String mappedBy=null;

							String str = field.getType().toString();
							int index = str.lastIndexOf('.') + 1;
							String fieldname=field.getName();
							String fieldType=str.substring(index);
							if(fieldType.equals("int"))
							{
								fieldType="Integer";
							}
							fieldType=fieldType.substring(0, 1).toUpperCase() + fieldType.substring(1);

							//	if(codegenUtils.getSupportedTypesList().contains(fieldType)) {

							for(JoinDetails jd: childJoinDetailsList)
							{
								if(jd.getJoinEntityName().equals(fieldname))
								{
									mappedBy=jd.getMappedBy();
								}
								//	}

								Annotation[] annotations = field.getAnnotations(); 

								for (Annotation a : annotations) { 
									if (a.annotationType().toString().equals("interface javax.persistence.JoinColumns")) {

										JoinColumns joinColumnsAnnotation = (javax.persistence.JoinColumns) a;
										JoinColumn[] joinColumnArray = joinColumnsAnnotation.value();

										for (JoinColumn j : joinColumnArray) {
											joinDetails=new JoinDetails();

											joinDetails.setJoinEntityName(entry.getValue().geteName());
											String joinColumnName  = j.name();
											if(joinColumnName.isEmpty()) {
												joinColumnName = fieldname;
											}
											//	String referenceCol=CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, j.referencedColumnName()); 
											String referenceCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL,j.referencedColumnName().replace("\"", ""));
											String name=CaseFormat.LOWER_UNDERSCORE .to(CaseFormat.LOWER_CAMEL, joinColumnName);

											if(referenceCol.isEmpty())
											{
												joinDetails.setReferenceColumn(name); 
												joinDetails.setAnnoReferenceCol(joinColumnName);
											}
											else {
												joinDetails.setReferenceColumn(referenceCol);
												joinDetails.setAnnoReferenceCol(j.referencedColumnName());
											}
											String annoJoinCol = joinColumnName;
											if(!annoJoinCol.isEmpty())
											{
												if(annoJoinCol.contains("\""))
												{
													annoJoinCol = annoJoinCol.replace("\"", "\\\"");
												}
											}
											joinDetails.setAnnoJoinColumn(annoJoinCol);
											//										joinDetails.setJoinColumn(CaseFormat.LOWER_UNDERSCORE 
											//												.to(CaseFormat.LOWER_CAMEL,j.name().replace("\"", ""))); 
											joinDetails.setJoinColumn(joinColumnName.replace("\"", ""));
											if(joinDetails.getJoinColumn().contains("_")) {
												String camelcaseCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, joinDetails.getJoinColumn());
												joinDetails.setJoinColumn(camelcaseCol);
											}
											joinDetails.setIsJoinColumnOptional(j.nullable());
											//String columnType = j.columnDefinition();
											//	joinDetails.setJoinColumnDefinition(j.columnDefinition());

											//	joinDetails.setJoinColumnType(findColumnType(joinDetails.getJoinColumn(),entry.getValue().geteName(), classList));
											joinDetails.setJoinColumnType(findColumnType(joinDetails.getReferenceColumn(),entry.getValue().getcName(), classList));

											joinDetails.setReferenceColumnType(joinDetails.getJoinColumnType());
											//	joinDetails.setReferenceColumnType(findColumnType(joinDetails.getReferenceColumn(), relation.geteName(), classList));

											//			joinDetails.setJoinColumnType(mapDatabaseTypeToJavaClass(database, columnType));
											if(joinDetails !=null) {
												if(mappedBy!=null)
													joinDetails.setMappedBy(mappedBy);
												joinDetailsList.add(joinDetails);
											}

										}
										entry.getValue().setJoinDetails(joinDetailsList);

									}
									if (a.annotationType().toString() .equals("interface javax.persistence.JoinColumn")) { 
										JoinColumn joinCol=(javax.persistence.JoinColumn) a;

										joinDetails.setJoinEntityName(StringUtils.capitalize(entry.getValue().geteName()));
										String joinColumnName  = joinCol.name();
										if(joinColumnName.isEmpty()) {
											joinColumnName = fieldname;
										}
										String annoJoinCol = joinColumnName;
										if(!annoJoinCol.isEmpty())
										{
											if(annoJoinCol.contains("\""))
											{
												annoJoinCol = annoJoinCol.replace("\"", "\\\"");
											}
										}
										joinDetails.setAnnoJoinColumn(annoJoinCol);
										if (fieldname.equalsIgnoreCase(entry.getValue().getcName())) {
											joinDetails.setJoinColumn(joinColumnName.replace("\"", ""));
											if(joinDetails.getJoinColumn().contains("_")) {
												String camelcaseCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, joinDetails.getJoinColumn());
												joinDetails.setJoinColumn(camelcaseCol);
											}
											//										joinDetails.setJoinColumn(CaseFormat.LOWER_UNDERSCORE 
											//												.to(CaseFormat.LOWER_CAMEL, joinCol.name())); 
										}

										joinDetails.setIsJoinColumnOptional(joinCol.nullable()); 

										String columnType = joinCol.columnDefinition(); 
										String refrenceCol = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL,joinCol.referencedColumnName().replace("\"", ""));

										joinDetails.setJoinColumnType(mapDatabaseTypeToJavaClass(database, columnType));

										if (joinDetails.getJoinColumn() != null) {
											if(mappedBy!=null)
												joinDetails.setMappedBy(mappedBy);

											if(refrenceCol == null || refrenceCol.isEmpty()) {
												Map<String, String> pKeyMap = findPrimaryKey(entry.getValue().geteName(), classList);

												for(Map.Entry<String, String> pk : pKeyMap.entrySet())
												{
													String referenceColumn = pk.getKey();
													if(columnType.isEmpty())
														joinDetails.setJoinColumnType(pk.getValue());
													if (!referenceColumn.isEmpty())
														joinDetails.setReferenceColumn(referenceColumn);
												}

											} else  {
												if(columnType.isEmpty() || joinDetails.getJoinColumnType().equals("") )
													joinDetails.setJoinColumnType(findColumnType(joinDetails.getJoinColumn(), entry.getValue().getcName(), classList));
												joinDetails.setReferenceColumn(refrenceCol);
												joinDetails.setReferenceColumnType(findColumnType(refrenceCol, entry.getValue().getcName(), classList));
												if(joinDetails.getJoinColumnType() == null) {
													joinDetails.setJoinColumnType(joinDetails.getReferenceColumnType());
													joinDetails.setMethodName(entry.getValue().geteName() + "UniqueKey");
													joinDetails.setIsUniqueFk(true);
												}
											}
											joinDetailsList.add(joinDetails);

											entry.getValue().setJoinDetails(joinDetailsList);
										}
									} 
								} 
							} 
						}
					} 
				} 

			} 
		} 
		return relationMap; 
	} 

	protected void finalize(Connection conn) throws Throwable 
	{  
		try { 
			if(conn !=null) {
				conn.close(); } 
		}
		catch (SQLException e) { 
			e.printStackTrace();
		}
		super.finalize();  
	}
}
