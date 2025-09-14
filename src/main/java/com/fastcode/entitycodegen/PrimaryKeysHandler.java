package com.fastcode.entitycodegen;

import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.google.common.base.CaseFormat;

@Component
public class PrimaryKeysHandler {

	@Autowired
	private UniqueIndexes uIndexes;
	
	@Autowired 
	private EntityDetails entityDetails;

	public List<String> getTablesWithNoPrimaryKey(String url, String userName, String password, String dbName, String schemaName, String dbType) throws InvalidInputException {

		String sql ="";
		if(dbType.equalsIgnoreCase("postgresql")) {

			sql = "select tab.table_schema,\r\n"
					+ "       tab.table_name\r\n"
					+ "from information_schema.tables tab\r\n"
					+ "left join information_schema.table_constraints tco \r\n"
					+ "          on tab.table_schema = tco.table_schema\r\n"
					+ "          and tab.table_name = tco.table_name \r\n"
					+ "          and tco.constraint_type = 'PRIMARY KEY'\r\n"
					+ "where tab.table_type = 'BASE TABLE'\r\n"
					+ "      and tab.table_schema not in ('pg_catalog', 'information_schema')\r\n"
					+ "      and tco.constraint_name is null\r\n"
					+ "      and tab.table_schema = '"+schemaName+"'\r\n"
					+ "order by table_schema,\r\n"
					+ "         table_name";
		}
		else if(dbType.equalsIgnoreCase("mysql")) {

			sql = "select tab.table_schema as database_name,\r\n"
					+ "       tab.table_name\r\n"
					+ "from information_schema.tables tab\r\n"
					+ "left join information_schema.table_constraints tco\r\n"
					+ "          on tab.table_schema = tco.table_schema\r\n"
					+ "          and tab.table_name = tco.table_name\r\n"
					+ "          and tco.constraint_type = 'PRIMARY KEY'\r\n"
					+ "where tco.constraint_type is null\r\n"
					+ "      and tab.table_schema not in('mysql', 'information_schema', \r\n"
					+ "                                  'performance_schema', 'sys')\r\n"
					+ "      and tab.table_type = 'BASE TABLE'\r\n"
					+ "     and tab.table_schema = '"+ dbName +"' -- put schema name here\r\n"
					+ "order by tab.table_schema,\r\n"
					+ "         tab.table_name;";	
		}
		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		String newUrl = url;
		List<String> tablesWithNoPrimaryKeys = new ArrayList<String>();

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {
				tablesWithNoPrimaryKeys.add(rs1.getString("table_name"));
			}
		}
		catch (SQLException e) {
			e.printStackTrace();
			throw new InvalidInputException("Unable to connect to database");
		}

		finally {
			try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
			try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
			try { if (conn != null) conn.close(); } catch (Exception e) {};
		}

		return tablesWithNoPrimaryKeys;
	}

	public List<FieldDetails> getColumnsList(String url, String userName, String password, String tableName, String dbName, String schemaName, String dbType) throws InvalidInputException {

		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		String newUrl = url;
		List<FieldDetails> fieldDetailsList = new ArrayList<>();

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			DatabaseMetaData _meta = conn.getMetaData();

			ResultSet rs ;

			if(dbType.equals("postgresql") )
			{
				rs = _meta.getColumns(null, schemaName,tableName,null);
			}
			else if(dbType.equals("mysql")) {
				rs = _meta.getColumns(null, null,tableName,null);
			}
			else
				throw new SQLException("Unable to connect to database");

			ResultSetMetaData metaData = rs.getMetaData();
			String[] columnLabels = {"TABLE_NAME","COLUMN_NAME","IS_AUTOINCREMENT","NULLABLE", "TYPE_NAME", "COLUMN_SIZE", "DECIMAL_DIGITS"};
			int columnCount = metaData.getColumnCount();

			while (rs.next()) {
				FieldDetails fieldDetails = new FieldDetails();

				Map<String, String> columns = new LinkedHashMap<String, String>();

				for (int i = 1; i <= columnCount; i++) {
					if(Arrays.stream(columnLabels).anyMatch(metaData.getColumnLabel(i)::equalsIgnoreCase)) {

						if(rs.getObject(i) !=null) {
							columns.put(metaData.getColumnLabel(i), rs.getObject(i).toString());
						}
					}
				}

				String colName = columns.get("COLUMN_NAME");
				fieldDetails.setAnnoColName(colName);
				
				colName = CaseFormat.LOWER_UNDERSCORE.to(CaseFormat.LOWER_CAMEL, colName);
				fieldDetails.setFieldName(colName);
				if(columns.get("IS_AUTOINCREMENT").equals("YES"))
				{
					fieldDetails.setIsAutogenerated(true);
				}

				if(columns.get("NULLABLE").equals("0"))
				{
					fieldDetails.setIsNullable(false);
				}

				if(columns.get("TYPE_NAME") != null)
				{
					fieldDetails.setColDefinition(columns.get("TYPE_NAME"));
					String javaType = entityDetails.mapDatabaseTypeToJavaClass(dbType, columns.get("TYPE_NAME"));
					if(!javaType.isEmpty()) {
					fieldDetails.setFieldType(javaType);
					}
					else {
						fieldDetails.setFieldType(fieldDetails.getColDefinition());
					}
				}

				if(columns.get("COLUMN_SIZE") != null)
				{
					fieldDetails.setLength(Integer.parseInt(columns.get("COLUMN_SIZE")));
				}

				fieldDetailsList.add(fieldDetails);
			}

		}
		catch (SQLException e) {
			e.printStackTrace();
			throw new InvalidInputException("Unable to connect to database");
		}

		finally {
			try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
			try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
			try { if (conn != null) conn.close(); } catch (Exception e) {};
		}

		return fieldDetailsList;
	}

	public Map<String, List<FieldDetails>> getFieldDetailsOfSchemaList(List<String> tableList,String url, String userName, String password, String dbName, String schemaName, String dbType) {

		Map<String, List<FieldDetails>> fieldDetailsMap = new HashMap<>();
		for(String table : tableList) {
			try {
				List<FieldDetails> fieldsList = getColumnsList(url, userName, password, table, dbName, schemaName, dbType);
				fieldDetailsMap.put(table, setUniqueConstraintInFieldDetails(fieldsList, table, url, userName, password, dbType));
			} catch (InvalidInputException e) {
				e.printStackTrace();
				return null;
			}
		}

		return fieldDetailsMap;
	}

	public List<FieldDetails> setUniqueConstraintInFieldDetails(List<FieldDetails> fieldDetailsList,String tableName, String url, String username, String password, String dbType) {
		HashMap<String, String> uc = null;

		if(!tableName.isEmpty()) {
			uc = uIndexes.getUniqueIndexesWithNotNullColumns(dbType,url,username, password, tableName);
		}

		for (FieldDetails field : fieldDetailsList) {
			if(uc !=null && !uc.isEmpty()) {
				uc.entrySet().forEach(entry-> {

					if((field.getAnnoColName() != null && field.getAnnoColName().equalsIgnoreCase(entry.getValue())) || field.getFieldName().equalsIgnoreCase(entry.getValue()))  {
						field.setIsUnique(true);
					}

				});
			}
		}
		
		return fieldDetailsList;
	}
}
