package com.fastcode.entitycodegen;

import static java.util.Map.Entry.comparingByKey;
import static java.util.stream.Collectors.toMap;

import java.io.File;
import java.lang.annotation.Annotation;
import java.sql.*;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.apache.commons.collections.map.HashedMap;
import org.apache.commons.lang.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.apps.dto.CreateAppsInput;
import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.codegen.CodegenDependenciesIdentifier;
import com.fastcode.commons.logging.LoggingHelper;
import com.google.common.base.CaseFormat;
import com.zaxxer.hikari.HikariDataSource;

@Component
public class EntityGeneratorUtils {

	@Autowired
	private UserInput input;

	@Autowired
	private CGenClassLoader loader;

	@Autowired
	private EntityDetails entityDetails;

	@Autowired
	LoggingHelper logHelper;

	@Autowired
	private UniqueIndexes uIndexes;

	@Autowired
	private CodegenDependenciesIdentifier dependenciesIdentifier;


	public Map<String, String> parseConnectionString(CreateAppsInput apps) {
		String connectionUrl = getConnectionString(apps.getDatasourceType(), apps.getHostName(), apps.getPort(), apps.getDatabaseName(), apps.getServiceType(), apps.getServiceValue());
		return parseConnectionString(apps.getSchema(), connectionUrl, apps.getDatasourceType(), apps.getJdbcUsername(), apps.getJdbcPassword(), apps.getDatabaseName());
	}

	public Map<String, String> parseConnectionString(GenerationInfo info) {
		String connectionUrl = getConnectionString(info.getDatasourceType(), info.getHostName(), info.getPort(), info.getDatabaseName(), info.getServiceType(), info.getServiceValue());
		return parseConnectionString(info.getSchema(), connectionUrl, info.getDatasourceType(), info.getJdbcUsername(), info.getJdbcPassword(), info.getDatabaseName());
	}

	public Map<String, String> parseConnectionString(String schema, String connectionUrl, String datasourceType, String jdbcUsername, String jdbcPassword, String databaseName) {
		//		public Map<String, String> parseConnectionString(String connectionUrl, String userName, String password, String schema) {
		//		String connectionUrl = getConnectionString(apps);
		//		String datasourceType = apps.getDatasourceType().toLowerCase();
		Map<String, String> connectionStringMap = new HashMap<String, String>();
		//		String[] databaseArray = {"postgresql","mysql","oracle","h2","sqlserver"};

		connectionStringMap.put("database", datasourceType);
		if(datasourceType.equalsIgnoreCase("postgresql")){
			if(schema.matches(".*[A-Z].*")) {
				schema = "\""+schema+"\"";
			}
			connectionStringMap.put("url", connectionUrl.concat("?stringtype=unspecified&currentSchema=" + schema));
		}
		else if(datasourceType.equalsIgnoreCase("mysql")){	
			connectionStringMap.put("url", connectionUrl+"?useSSL=false");	
		}
		else {
			connectionStringMap.put("url", connectionUrl);	
		}

		connectionStringMap.put("databaseName", databaseName);	
		connectionStringMap.put("driverName", getDriverName(datasourceType));
		connectionStringMap.put("dialect", getHibernateDialect(datasourceType));
		connectionStringMap.put("username", jdbcUsername);
		if(jdbcPassword !=null ) {
			connectionStringMap.put("password", jdbcPassword);
		}
		else {
			connectionStringMap.put("password", "");
		}

		//			}
		//			else 
		//               throw new ParseException("Connection String is not valid");
		//		}
		//		else throw new ParseException("Connection String is not valid");

		return connectionStringMap;
	}

	public String getConnectionString(String datasourceType, String hostName, String port, String databaseName, String serviceType, String serviceValue) {
		String jdbcUrl = "";
		datasourceType = datasourceType.toLowerCase();
		if (datasourceType.equals("mysql")) {
			jdbcUrl += String.format("jdbc:mysql://%s:%s/%s", hostName, port, databaseName);
		}
		else if (datasourceType.equals("postgresql")) {
			jdbcUrl = String.format("jdbc:postgresql://%s:%s/%s", hostName, port, databaseName);
		}
		else if (datasourceType.equals("oracle")) {
			jdbcUrl = String.format("jdbc:oracle:thin:@%s:%s", hostName, port);
			jdbcUrl += serviceType.equalsIgnoreCase("sid") ? ":" : "/";
			jdbcUrl += serviceValue;
		} 
		else if (datasourceType.equals("sqlserver")) {
			jdbcUrl = String.format("jdbc:sqlserver://%s:%s;databaseName=%s", hostName, port, databaseName);
		}
		else if (datasourceType.equals("h2")) {
			jdbcUrl = "jdbc:h2:~/timesheet;mode=mysql;database_to_upper=false;";
		}

		return jdbcUrl;
	}

	public String getDriverName(String name)
	{
		if(name.equals("postgresql"))
			return "org.postgresql.Driver";
		else if(name.equals("mysql")) 
			return "com.mysql.cj.jdbc.Driver";
		else if(name.equals("oracle")) 
			return "oracle.jdbc.driver.OracleDriver";
		else if(name.equals("sqlserver"))
			return "com.microsoft.sqlserver.jdbc.SQLServerDriver";
		else if(name.equals("h2")) 
			return "org.h2.Driver";
		else
			return null;
	}

	public String getHibernateDialect(String name)
	{
		if(name.equals("postgresql"))
			return "org.hibernate.dialect.PostgreSQLDialect";
		else if(name.equals("mysql")) 
			return "org.hibernate.dialect.MySQLDialect";
		else if(name.equals("oracle")) 
			return "org.hibernate.dialect.OracleDialect";
		else if(name.equals("sqlserver"))
			return "org.hibernate.dialect.SQLServerDialect";
		else if(name.equals("h2")) 
			return "org.hibernate.dialect.H2Dialect";
		else
			return null;
	}

	public List<String> getPrimaryKeysFromList(List<FieldDetails> fieldsList)
	{
		List<String> primaryKeys= new ArrayList<String>();
		for(FieldDetails f : fieldsList) {
			if(f.getIsPrimaryKey()) {
				primaryKeys.add(f.getFieldName());
			}
		}
		return primaryKeys;
	}

	public Map<String,String> getPrimaryKeysFromMap(Map<String, FieldDetails> fieldsMap)
	{
		Map<String,String> primaryKeys = new HashMap<>();
		for (Map.Entry<String, FieldDetails> entry : fieldsMap.entrySet()) {
			if(entry.getValue().getIsPrimaryKey()) {
				if(entry.getValue().getFieldType().equalsIgnoreCase("long"))
					primaryKeys.put(entry.getValue().getFieldName(),"Long");
				else
					primaryKeys.put(entry.getValue().getFieldName(), entry.getValue().getFieldType());
			}
		}

		Map<String, String> sortedKeys =primaryKeys
				.entrySet()
				.stream()
				.sorted(comparingByKey())
				.collect(
						toMap(e -> e.getKey(), e -> e.getValue(),
								(e1, e2) -> e2, LinkedHashMap::new));
		return sortedKeys;
	}

	public Map<String, Object> getEntityTemplate(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
//		if(className.equalsIgnoreCase("file")) {
//			backEndTemplate.put("entityTemplate/entity.java.ftl", className + "Entity.java");
//		}
//		else {
		if(!className.contains("Entity")) {
			backEndTemplate.put("entityTemplate/entity.java.ftl", className + ".java");
		}
		else {
			backEndTemplate.put("entityTemplate/entity.java.ftl", className + ".java");
		}
//		}
		return backEndTemplate;
	}

	public Map<String, Object> getEnumTemplate(String enumName) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("entityTemplate/enum.java.ftl", StringUtils.capitalize(enumName) + ".java");
		return backEndTemplate;
	}
	
	public Map<String, Object> getAbstractEnumTemplate() {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("entityTemplate/PersistableEnum.java.ftl",  "PersistableEnum.java");
		backEndTemplate.put("entityTemplate/AbstractEnumConverter.java.ftl",  "AbstractEnumConverter.java");
		
		return backEndTemplate;
	}

	public Map<String, Object> getIdClassTemplate(String className) {

		Map<String, Object> backEndTemplate = new HashMap<>();
		backEndTemplate.put("entityTemplate/idClass.java.ftl", className + "Id.java");
		return backEndTemplate;
	}

	public List<Class<?>> filterAuthenticationClasses(List<Class<?>> entityClasses, String authTable) {

		Boolean userInput = true;
		if(authTable == null) {
			authTable = "User";
			userInput = false;
		}

		final String authSchema = authTable;
		List<Class<?>> relevantEntities = entityClasses.stream() 
				.filter((e) -> !(e.getName().endsWith("Apihistory") || e.getName().equalsIgnoreCase("Role") || e.getName().equalsIgnoreCase("Rolepermission") || e.getName().equalsIgnoreCase("Permission") || e.getName().equalsIgnoreCase("JwtEntity") 
						|| e.getName().equalsIgnoreCase("Tokenverification") || e.getName().endsWith(authSchema+"permission") || e.getName().endsWith(authSchema+"role") || e.getName().endsWith(authSchema +"preference")))
				.collect(Collectors.toList());
		if(!userInput) {
			relevantEntities = relevantEntities.stream() 
					.filter((e) -> !(e.getName().endsWith("F" + authSchema)))
					.collect(Collectors.toList());
		}

		return relevantEntities;
	}

	public List<Class<?>> filterOnlyRelevantClasses(ArrayList<Class<?>> entityClasses) {

		List<Class<?>> relevantEntities = entityClasses.stream() 
				.filter((e) -> !(e.getName().endsWith("Id$Tokenizer") || e.getName().endsWith("Id") || e.getName().endsWith("JvCommit") || 
						e.getName().endsWith("JvCommitProperty") || e.getName().endsWith("JvCommitPropertyId") || e.getName().endsWith("JvSnapshot") || 
						e.getName().endsWith("JvGlobalIdent") || e.getName().equals("LdapRoleHistory") || e.getName().equals("LdapUserHistory") ||
						e.getName().endsWith("Databasechangelog") || e.getName().endsWith("Databasechangeloglock") ||
						e.getName().equals("File") || e.getName().equals("Locks") || e.getName().equals("EmailHistory") || e.getName().equals("EmailAttachments") ||
						e.getName().endsWith("QrtzTriggers") || e.getName().endsWith("QrtzLocks") || e.getName().endsWith("QrtzJobDetails") || e.getName().endsWith("QrtzSchedulerState") || e.getName().endsWith("QrtzPausedTriggerGrps") || e.getName().endsWith("QrtzFiredTriggers") || e.getName().endsWith("QrtzCronTriggers") ||
						e.getName().endsWith("QrtzSimpropTriggers") || e.getName().endsWith("QrtzBlobTriggers") || e.getName().endsWith("QrtzSimpleTriggers") || e.getName().endsWith("QrtzCalendars") || e.getName().equals("JobHistory") || e.getName().equals("Report") || e.getName().equals("Reportversion") || e.getName().equals("Dashboard") || e.getName().equals("Dashboardversion") || e.getName().equals("Dashboardversionreport")))
				.collect(Collectors.toList());

		return relevantEntities;
	}

	public List<String> getEntitiesList(String targetPath, String packageName)
	{
		loader.setPath(targetPath);
		try {
			ArrayList<Class<?>> entityClasses = loader.findClasses(packageName);
			List<Class<?>> relevantEntities = filterOnlyRelevantClasses(entityClasses);
			//	relevantEntities = filterAuthenticationClasses(entityClasses, authTable);
			List<String> list = relevantEntities.stream().map((i) -> i.getName().substring(i.getName().lastIndexOf('.') + 1))
					.filter((e) -> !(e.endsWith("Id"))).collect(Collectors.toList());

			return list;
		} catch (ClassNotFoundException e1) {
			logHelper.getLogger().error("Class not found. ", e1.getMessage());
		}

		return null;
	}

	public Map<String,List<FieldDetails>> getEntitiesAndFieldsMap(GenerationInfo info) throws InstantiationException, IllegalAccessException
	{
		Map<String, Boolean> autoIncrementFieldsMap = new HashMap<String, Boolean>();
		Map<String, Boolean> nullableFieldsMap  = new HashMap<String, Boolean>();
		final String packageName = info.getGroupId() + "." + info.getArtifactId().toLowerCase() + ".domain.Temp";
		final String targetPath = info.getDestinationPath() + "/" + info.getName() + "/" + info.getArtifactId().toLowerCase() + "/target/classes";
		Map<String, String> connectionProps = parseConnectionString(info);

		System.out.println("*****************************");

		System.out.println(info.getDestinationPath());
		System.out.println(targetPath);

		System.out.println("*****************************");


		loader.setPath(targetPath);
		Map<String,List<FieldDetails>> map = new HashMap<String, List<FieldDetails>>();

		try {
			Connection conn = getDbConnection(connectionProps);
			ArrayList<Class<?>> entityClasses = loader.findClasses(packageName);
			List<Class<?>> relevantEntities = filterOnlyRelevantClasses(entityClasses);

			if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
				if(info.getUpgrade()) {	
					relevantEntities = filterAuthenticationClasses(relevantEntities, info.getAuthenticationInfo().getAuthenticationTable());
				} else {
					relevantEntities = filterAuthenticationClasses(relevantEntities, null);
				}	

			}
			
			List<String> list = relevantEntities.stream().map((i) -> i.getName().substring(i.getName().lastIndexOf('.') + 1))
					.filter((e) -> !(e.endsWith("Id"))).collect(Collectors.toList());

			while (list.remove(null));
			for(String item: list) {

				String tableName = "";
				String className = "";
				for (Class<?> currentClass : relevantEntities) {
					String entityName = currentClass.getName().substring(currentClass.getName().lastIndexOf('.') + 1);
					if (entityName.equals(item)) {
						try {
							Class<?> myClass = currentClass;
							Object classObj = (Object) myClass.newInstance();
							Annotation[] classAnnotations = classObj.getClass().getAnnotations();

							tableName = entityDetails.getTableName(classAnnotations);
							className = entityName;
							//							if (tableName.contains("\"")) {
							//								tableName = tableName.replace("\"", "\\\"");
							//							}
							break;

						} catch (InstantiationException e) {
							logHelper.getLogger().error("InstantiationException : ", e.getMessage());
						} catch (IllegalAccessException e) {
							e.printStackTrace();
						}
					}
				}

				HashMap<String, String> uc = null;
				if(!tableName.isEmpty()) {
					uc = uIndexes.getUniqueIndexesWithNotNullColumns(info.getDatasourceType(),
							connectionProps.get("url"), connectionProps.get("username"), connectionProps.get("password"), tableName);
				}
				MetaDataDetails  metaDetails = getSchema(conn, connectionProps, info.getSchema(),info.getDatabaseName(), tableName, info.getAuthenticationInfo().getAuthenticationTable(), className);
				if(metaDetails!=null) {
					//metaDetails.setEnumDetailsMap(getEnumDetails(connectionProps.get("database"), conn,info.getSchema(), info.getDatabaseName()));
					autoIncrementFieldsMap = metaDetails.getAutoIncrementFieldsMap();
					nullableFieldsMap  = metaDetails.getNullableFieldsMap();
				}

				List<FieldDetails> fields = getFieldsListOfTable(item, info, relevantEntities, conn, tableName);

				for (FieldDetails field : fields) {
					if(autoIncrementFieldsMap != null && autoIncrementFieldsMap.containsKey(field.getFieldName())){
						field.setIsAutogenerated(true);
					}
					if(nullableFieldsMap != null && nullableFieldsMap.containsKey(field.getFieldName())){
						field.setIsNullable(false);
					}
					if(info.getDatasourceType().equalsIgnoreCase("h2") && field.getFieldType().toLowerCase().equalsIgnoreCase("Class [B") && field.getLength() == 1) {
						field.setFieldType("Boolean");
					}
					if(uc !=null && !uc.isEmpty()) {
						uc.entrySet().forEach(entry-> {

							if((field.getAnnoColName() != null && field.getAnnoColName().equalsIgnoreCase(entry.getValue())) || field.getFieldName().equalsIgnoreCase(entry.getValue()))  {
								field.setIsUnique(true);
							}

						});
					}
				}
				map.put(item, fields);
			}

			return map;

		} catch (ClassNotFoundException e1) {
			logHelper.getLogger().error("Class not found. ", e1.getMessage());
			return null;
		} catch (SQLException e1) {
			e1.printStackTrace();
			return null;
		}

	}

	private void closeDbConnection(Connection conn) {
		try {
			conn.close();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}

	public Connection getDbConnection(Map<String, String> connectionProps) throws SQLException
	{
		HikariDataSource ods = dependenciesIdentifier.myDataSource(connectionProps);
		try {
			return ods.getConnection();
		} catch (SQLException e) {
			logHelper.getLogger().error("\\nInvalid Credentials. Unable to connect to database");
			throw new SQLException("\n Invalid Credentials. Unable to connect to database" + e.getMessage());
		}

	}

	public MetaDataDetails getSchema(Connection connection, Map<String,String> connectionProps,String schemaName, String dbName,
			String tableName, String authTable, String className) throws SQLException {

		// With AutoCloseable, the connection is closed automatically.
		if(connection == null || connection.isClosed()) {
			connection = getDbConnection(connectionProps);
		}

		DatabaseMetaData _meta = connection.getMetaData();
		
		ResultSet rs ;

		if(connectionProps.get("database").equals("postgresql") || connectionProps.get("database").equals("sqlserver"))
		{
			rs = _meta.getColumns(null, schemaName,tableName,null);
		}
		else if(connectionProps.get("database").equals("oracle") )
		{
			rs = _meta.getColumns(connectionProps.get("username"), connectionProps.get("username"),tableName,null);
		}
		else if(connectionProps.get("database").equals("mysql")) {
			rs = _meta.getColumns(null, null,tableName,null);
		}
		else if(connectionProps.get("database").equals("h2")) {
			rs = _meta.getColumns(null, null,tableName,null);
		}
		else
			throw new SQLException("Unable to connect to database");

		ResultSetMetaData metaData = rs.getMetaData();
		String[] columnLabels = {"TABLE_NAME","COLUMN_NAME","IS_AUTOINCREMENT","NULLABLE", "TYPE_NAME", "COLUMN_SIZE", "DECIMAL_DIGITS"};
		int columnCount = metaData.getColumnCount();
		//List<Map<String, Object>> columnsList =new ArrayList<Map<String,Object>>();
		Map<String, Boolean> autoIncrementFieldsMap = new HashMap<String, Boolean>();
		Map<String, Boolean> nullableFieldsMap = new HashMap<String, Boolean>();
		Map<String, String> colDefMap = new HashMap<String, String>();
		Map<String, String> colSizeMap = new HashMap<String, String>();
		Map<String, String> decimalDigitMap = new HashMap<String, String>();

		while (rs.next()) {
			Map<String, String> columns = new LinkedHashMap<String, String>();

			for (int i = 1; i <= columnCount; i++) {
				if(Arrays.stream(columnLabels).anyMatch(metaData.getColumnLabel(i)::equalsIgnoreCase)) {

					if(rs.getObject(i) !=null) {
						columns.put(metaData.getColumnLabel(i), rs.getObject(i).toString());
					}
				}
			}

			String colName = columns.get("COLUMN_NAME");
			colName = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, colName);

			if(columns.get("IS_AUTOINCREMENT").equals("YES"))
			{
				autoIncrementFieldsMap.put(colName, true);
			}

			if(columns.get("NULLABLE").equals("0"))
			{
				nullableFieldsMap.put(colName, false);
			}

			if(columns.get("TYPE_NAME") != null)
			{

				if(authTable ==null || authTable.isEmpty()) {

					authTable = "User";
				}

				if((tableName.toLowerCase().equals(authTable.toLowerCase() + "role")
						|| tableName.toLowerCase().equals(authTable.toLowerCase() + "permission")
						|| tableName.toLowerCase().equals(authTable.toLowerCase() + "preference"))
						&& columns.get("TYPE_NAME").equalsIgnoreCase("bigserial")) {
					colDefMap.put(colName.toLowerCase(), "int8");

				}
				else {
					colDefMap.put(colName.toLowerCase(), columns.get("TYPE_NAME"));
				}
			}

			if(columns.get("COLUMN_SIZE") != null)
			{
				colSizeMap.put(colName.toLowerCase(), columns.get("COLUMN_SIZE"));
			}

			if(columns.get("DECIMAL_DIGITS") != null)
			{
				decimalDigitMap.put(colName.toLowerCase(), columns.get("DECIMAL_DIGITS"));
			}

		}

		MetaDataDetails metaDetails = new MetaDataDetails();
		metaDetails.setAutoIncrementFieldsMap(autoIncrementFieldsMap);
		metaDetails.setNullableFieldsMap(nullableFieldsMap);
		metaDetails.setColDefinitionMap(colDefMap);
		metaDetails.setColSizeMap(colSizeMap);
		metaDetails.setDecimalDigitMap(decimalDigitMap);
		if(connectionProps.get("database").equalsIgnoreCase("postgresql") || connectionProps.get("database").equalsIgnoreCase("mysql")) {
			metaDetails.setEnumDetailsMap(getEnumDetails(connectionProps.get("database"), connection,schemaName, dbName, connectionProps, tableName, className));	
		}
		
		return metaDetails;
	}

	public Map<String, EnumDetails> getEnumDetails(String dbType, Connection conn, String schemaName, String dbName, Map<String,String> connectionProps, 
			String tableName, String className) throws SQLException {
		String sql = null;
		
		if(dbType.equalsIgnoreCase("postgresql")) {
			sql = "select col.table_schema,\r\n"
					+ "       col.table_name,\r\n"
					+ "       col.ordinal_position as column_id,\r\n"
					+ "       col.column_name,\r\n"
					+ "       col.udt_name as enum_name,\r\n"
					+ "       string_agg(enu.enumlabel, ', ' \r\n"
					+ "                  order by enu.enumsortorder) as enum_values \r\n"
					+ "from information_schema.columns col\r\n"
					+ "join information_schema.tables tab on tab.table_schema = col.table_schema \r\n"
					+ "                                   and tab.table_name = col.table_name\r\n"
					+ "                                   and tab.table_type = 'BASE TABLE'\r\n"
					+ "join pg_type typ on col.udt_name = typ.typname \r\n"
					+ "join pg_enum enu on typ.oid = enu.enumtypid \r\n"
					+ "where col.table_schema not in ('information_schema', 'pg_catalog')\r\n"
					+ "      and typ.typtype = 'e' and col.table_schema = '"+schemaName+"'\r\n"
					+ "group by col.table_schema,\r\n"
					+ "         col.table_name,\r\n"
					+ "         col.ordinal_position,\r\n"
					+ "         col.column_name,\r\n"
					+ "         col.udt_name\r\n"
					+ "order by col.table_schema,\r\n"
					+ "         col.table_name,\r\n"
					+ "         col.ordinal_position; \r\n";
		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			sql = "select col.table_schema,\r\n"
					+ "       col.table_name,\r\n"
					+ "       col.ordinal_position as column_id,\r\n"
					+ "       col.column_name,\r\n"
					+ "       col.data_type,\r\n"
					+ "       trim(leading 'enum' from col.column_type) as enum_values\r\n"
					+ "from information_schema.columns col\r\n"
					+ "join information_schema.tables tab on tab.table_schema = col.table_schema\r\n"
					+ "                                   and tab.table_name = col.table_name\r\n"
					+ "                                   and tab.table_type = 'BASE TABLE'\r\n"
					+ "where col.data_type in ('enum')\r\n"
					+ "      and col.table_schema not in ('information_schema', 'sys',\r\n"
					+ "                                   'performance_schema', 'mysql')\r\n"
					+ "     and col.table_schema = '"+ dbName +"' -- put your database name here\r\n"
					+ "order by col.table_schema,\r\n"
					+ "         col.table_name,\r\n"
					+ "         col.ordinal_position";

		}

		Statement stmt1 = null;
		ResultSet rs1 = null;
		Map<String, EnumDetails> enumDetailsMap = new HashMap<String, EnumDetails>();

		try {
			if(conn == null || conn.isClosed()) {
				conn = getDbConnection(connectionProps);
			}
			stmt1 = conn.createStatement();
			rs1 = stmt1.executeQuery(sql);
			int i = 1;
			while (rs1.next()) {

				EnumDetails enumDetails = new EnumDetails();
				enumDetails.setEnumType("String");
				enumDetails.setEnumTable(rs1.getString("table_name"));
				enumDetails.setEnumColumn(rs1.getString("column_name"));
				if(dbType.equalsIgnoreCase("MySQL")) {
					enumDetails.setEnumName(StringUtils.capitalize(enumDetails.getEnumTable()) + 
							StringUtils.capitalize(enumDetails.getEnumColumn()));
				}
				else if (dbType.equalsIgnoreCase("Postgresql")) {
				enumDetails.setEnumName(rs1.getString("enum_name"));
				}
				
				enumDetails.setEnumSchema(rs1.getString("table_schema"));
				
				String str = rs1.getString("enum_values");
				str  = str.replace("\'", "");
				str  = str.replace("(", "");
				str = str.replace(")", "");
				
				List<String> enumValues = new ArrayList<String>(Arrays.asList(str.split(", ")));
				Map<String, String> enumMap = new HashedMap();
				for(String enumV : enumValues) {
					String key = enumV.replace(" ", "_").replace("-", "_");
					char ch = key.charAt(0);
		            
		            if(Character.isDigit(ch)) {
		            	key = "e_" + key;
		            }
		            
		            if(!key.matches("[a-zA-Z][a-zA-Z0-9_]*")) {
		            	key = "val" + i++;
		            }
		               
//		            if(!key.matches("[a-zA-Z][a-zA-Z0-9_]*")) {
//		            	key = "val" + i++;
//		            }
					enumMap.put(key, enumV);
				}
				
				enumDetails.setEnumValues(enumMap);
				if(enumDetails.getEnumTable().equalsIgnoreCase(tableName)) {
				String enumKey = className + "-" +  StringUtils.capitalize(enumDetails.getEnumName());
				enumDetailsMap.put( enumKey, enumDetails);
				}
			}

		}
		catch (SQLException e) {
			e.printStackTrace();
			throw new SQLException("Unable to connect to database");
		}

		finally {
			try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
			try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
		}

		return enumDetailsMap;

	}

	public List<RelationInfo> getRelationInfoForEntities(GenerationInfo info) throws Throwable
	{
		
		final String packageName = info.getGroupId() + "." + info.getArtifactId().toLowerCase() + ".domain.Temp";
		final String targetPath = info.getDestinationPath() + "/" + info.getName() + "/" + info.getArtifactId().toLowerCase() + "/target/classes";

		List<RelationInfo> relationInfoList = new ArrayList<RelationInfo>();
		loader.setPath(targetPath);
		List<Class<?>> classesList;
		
		Map<String, String> connectionProps = parseConnectionString(info);
		Connection conn = getDbConnection(connectionProps);

		try {
			classesList =  filterOnlyRelevantClasses(loader.findClasses(packageName));
			classesList = filterAuthenticationClasses(classesList, info.getAuthenticationInfo().getAuthenticationTable());

			while(classesList.remove(null));
			for (Class<?> currentClass : classesList) {
				String entityName = currentClass.getName(); 
				String className = entityName.substring(entityName.lastIndexOf('.') + 1);

				EntityDetails details = entityDetails.retreiveEntityFieldsAndRships(className, classesList, null, info, conn);

				Map<String, RelationDetails> relationMap = details.getRelationsMap();
				//get descriptive fields
				for (Map.Entry<String, RelationDetails> entry : relationMap.entrySet()) {
					
					RelationInfo relationInfo = new RelationInfo();
					relationInfo.setRelationType(entry.getValue().getRelation());
					relationInfo.setIsParent(entry.getValue().getIsParent());
					relationInfo.setParentEntity(entry.getValue().getcName());
					relationInfo.setRelationEntity(entry.getValue().geteName());

					relationInfoList.add(relationInfo);
//					if((entry.getValue().getRelation().equals("OneToOne") && !entry.getValue().getIsParent()) || entry.getValue().getRelation().equals("ManyToOne"))
//					{   						
//						if(!(descriptiveFieldsList.contains(entry.getValue().geteName()))) {
//							descriptiveFieldsList.add(entry.getValue().geteName());
//						}
//
//					}
				}
			}
		} catch (ClassNotFoundException e) {
			conn.close();
			logHelper.getLogger().error("Class not found. ", e.getMessage());
			throw new Exception("Class not found " + e.getMessage());
			
		}
		 conn.close();
		return relationInfoList;
	}

	public List<FieldDetails> getFieldsListOfTable(String entityName, GenerationInfo info, List<Class<?>> classesList, Connection conn, String tableName) throws InstantiationException, IllegalAccessException, SQLException
	{
		//final String packageName = info.getGroupId() + "." + info.getArtifactId().toLowerCase() + ".domain.Temp";
		final String targetPath = info.getDestinationPath() + "/" + info.getName() + "/" + info.getArtifactId().toLowerCase() + "/target/classes";

		List<FieldDetails> fieldDetailsList = new ArrayList<FieldDetails>();

		loader.setPath(targetPath);

		//	classesList =  filterOnlyRelevantClasses(loader.findClasses(packageName));
		//	if(!info.getUpgrade()) {
		//	classesList = filterAuthenticationClasses(classesList, info.getAuthenticationInfo().getAuthenticationTable());
		//	}
		//	while(classesList.remove(null));

		
		Map<String, String> connectionProps = parseConnectionString(info);
//		Connection conn = getDbConnection(connectionProps);
		Map<String, EnumDetails> enumDetailsMap =new HashMap<>();
		MetaDataDetails  metaDetails;
		if(connectionProps != null) {
			metaDetails = getSchema(conn, connectionProps,info.getSchema(),info.getDatabaseName(), tableName, info.getAuthenticationInfo().getAuthenticationTable(), entityName);
		    enumDetailsMap = metaDetails.getEnumDetailsMap();
		}
		else
		{
			metaDetails = null;
		}
		fieldDetailsList = entityDetails.getFields(entityName, classesList, info, metaDetails);

	//	Map<String, EnumDetails> enumDetailsMap = getEnumDetails(connectionProps.get("database"), conn, info.getSchema(),info.getDatabaseName());
		//		if(info.getDatasourceType().equalsIgnoreCase("h2")) {
		//			return fieldDetailsList;
		//		}
    //    closeDbConnection(conn);
		return input.getFilteredFieldsList(fieldDetailsList, false, enumDetailsMap);
	}

	public List<String> findCompositePrimaryKeyClasses(ArrayList<Class<?>> entityClasses, String authTable, Boolean upgrade) {
		List<String> compositeKeyEntities = new ArrayList<>();  
		List<Class<?>> otherEntities = entityClasses.stream().filter((e) -> e.getName().endsWith("Id")) 
				.collect(Collectors.toList()); 
		List<Class<?>> relevantEntities = filterOnlyRelevantClasses(entityClasses);
		if(!upgrade) {
			relevantEntities = filterAuthenticationClasses(relevantEntities, authTable);
		}
		//		List<Class<?>> relevantEntities = entityClasses.stream() 
		//				.filter((e) -> !(e.getName().endsWith("Id") || e.getName().endsWith("Id$Tokenizer") || e.getName().endsWith("JvCommit") || e.getName().endsWith("JvCommitProperty") || e.getName().endsWith("JvCommitPropertyId") || e.getName().endsWith("JvSnapshot") || e.getName().endsWith("JvGlobalIdent"))) 
		//				.collect(Collectors.toList()); 
		for (Class<?> currentClass : otherEntities) { 
			String className = currentClass.getName().substring(0, currentClass.getName().lastIndexOf("Id")); 
			Class<?> entity = relevantEntities.stream().filter((r) -> r.getName().endsWith(className)).findAny().orElse(null); 
			if (entity != null) 
			{

				compositeKeyEntities.add(className.substring(className.lastIndexOf('.')+1));
			}
		} 
		while(compositeKeyEntities.remove(null));
		return compositeKeyEntities; 
	}

	public Boolean deleteFile(String directory) {
		File file = new File(directory);
		if (file.exists()) {
			return file.delete();
		}
		return false;
	}

	public Boolean deleteDirectory(String directory) {
		File file = new File(directory);
		File[] contents = file.listFiles();
		if (contents != null) {
			for (File f : contents) {
				if (f.isDirectory())
					deleteDirectory(f.getAbsolutePath());
				else
					f.delete();
			}
		}
		return file.delete();
	}

	public List<String> getSupportedByteArrayTypes(String databaseType) {
		if(databaseType.equalsIgnoreCase("postgresql")) {
			return new ArrayList<String>(Arrays.asList(new String[]{ "bytea","_bytea"}));
		} else if(databaseType.equalsIgnoreCase("mysql")) {
			return new ArrayList<String>(Arrays.asList(new String[]{ "binary", "varbinary", "blob", "longblob", "mediumblob" , "tinyblob"}));
		}
		return new ArrayList<String>();
	}
}
