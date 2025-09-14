package com.fastcode.entitycodegen;

import org.springframework.stereotype.Service;

import java.sql.*;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
public class UniqueIndexes {

	public HashMap<String, String> getUniqueIndexesWithNotNullColumns(String dbType, String urlWithDB, String user, String pwd, String tableName) {

		String sql1 = null;
		String sql2 = null;

		if (dbType.equalsIgnoreCase("postgresql")) {

			sql1 = "SELECT myresults.index_name, string_agg(myresults.column_name, ',') \n" +
					"FROM \n" +
					"( \n" +
					"SELECT \n" +
					"\t\ti.relname as index_name, \n" +
					"\t\ta.attname as column_name \n" +
					"\tfrom \n" +
					"\t\tpg_class t, \n" +
					"\t\tpg_class i, \n" +
					"\t\tpg_index ix, \n" +
					"\t\tpg_attribute a \n" +
					"\twhere \n" +
					"\t\tt.oid = ix.indrelid \n" +
					"\t\tand i.oid = ix.indexrelid \n" +
					"\t\tand a.attrelid = t.oid \n" +
					"\t\tand a.attnum = ANY(ix.indkey) \n" +
					"\t\tand t.relkind = 'r' \n" +
					"\t\tand ix.indisunique \n" +
					"\t\tand ix.indisprimary = 'false'\n" +
					"\t\tand t.relname = " + "'" + tableName + "'" + "\n" +
					"\torder by \n" +
					"\t\tt.relname, \n" +
					"\t\ti.relname\n" +
					") AS myresults \n" +
					"\n" +
					"GROUP BY index_name";

			//Get all the columns that are not null in the table

			sql2 = "SELECT column_name FROM information_schema.columns WHERE table_name =" + "'" + tableName + "'" + " AND is_nullable = 'NO'";

			return getDesiredIndexes(dbType, urlWithDB, user, pwd, tableName, sql1, sql2);
		}

		else if (dbType.equalsIgnoreCase("mysql")) {

			sql1 = "SELECT \n" +
					"INDEX_NAME as index_name, group_concat(column_name order by seq_in_index) as string_agg \n" +
					"FROM information_schema.statistics \n" +
					"WHERE table_schema not in ('information_schema', 'mysql', 'performance_schema', 'sys') \n" +
					"AND non_unique = 0 \n" +
					"AND TABLE_NAME = " + "'" + tableName + "'" + "\n" +
					"AND INDEX_NAME != 'PRIMARY'\n" +
					"GROUP BY index_schema, index_name, index_type, table_name \n" +
					"ORDER BY index_schema, index_name";

			//Get all the columns that are not null in the table

			sql2 = "select COLUMN_NAME as column_name\n" +
					"    from information_schema.columns\n" +
					"    where table_name =" + "'" + tableName + "'" + "\n" +
					"    and   is_nullable = 'NO';";

			return getDesiredIndexes(dbType, urlWithDB, user, pwd, tableName, sql1, sql2);

		}

		else if (dbType.equalsIgnoreCase("oracle")) {

			sql1 = "SELECT myresults.index_name, listagg(myresults.column_name, ',') WITHIN GROUP (ORDER BY myresults.column_name) as string_agg \n" +
					"FROM \n" +
					"( \n" +
					" \n" +
					"SELECT i.index_name,   \n" +
					"       c.column_name \n" +
					" FROM sys.all_indexes i, \n" +
					"       sys.all_ind_columns c\n" +
					"       \n" +
					" WHERE i.table_name  =" + "'" + tableName.toUpperCase() + "'" + "\n" +
					"   AND i.uniqueness  = 'UNIQUE' \n" +
					"   AND i.index_name  = c.index_name\n" +
					"   AND i.index_name  != (SELECT index_name FROM sys.user_constraints WHERE table_name =" + "'" + tableName.toUpperCase() + "'" + "AND constraint_type in ('P'))\n" +
					"   AND i.table_owner = c.table_owner   \n" +
					"   AND i.table_name  = c.table_name   \n" +
					"   AND i.owner       = c.index_owner \n" +
					") myresults \n" +
					"                 \n" +
					"GROUP BY myresults.index_name";

			//Get all the columns that are not null in the table

			sql2 = "select column_name\n" +
					"from all_tab_columns\n" +
					"where table_name =" + "'" + tableName.toUpperCase() + "'" + "\n" +
					"and nullable = 'N'";

			return getDesiredIndexes (dbType, urlWithDB, user, pwd, tableName, sql1, sql2);

		}

		else if (dbType.equalsIgnoreCase("sqlserver")) {

			sql1 = "CREATE TABLE #TEMPTABLE ( IndexName varchar(255), ColumnName varchar(255) ); \n" +
					"                     \n" +
					"INSERT INTO #TEMPTABLE               \n" +
					"SELECT IndexName, ColumnName \n" +
					"FROM \n" +
					"(SELECT  \n" +
					"    TableName = t.name, \n" +
					"    IndexName = ind.name, \n" +
					"    IndexId = ind.index_id, \n" +
					"    ColumnId = ic.index_column_id, \n" +
					"    ColumnName = col.name \n" +
					"FROM  \n" +
					"    sys.indexes ind  \n" +
					"INNER JOIN  \n" +
					"    sys.index_columns ic ON  ind.object_id = ic.object_id and ind.index_id = ic.index_id  \n" +
					"INNER JOIN  \n" +
					"    sys.columns col ON ic.object_id = col.object_id and ic.column_id = col.column_id  \n" +
					"INNER JOIN  \n" +
					"    sys.tables t ON ind.object_id = t.object_id  \n" +
					"WHERE  \n" +
					"    ind.is_unique = 1 \n" +
					"\tAND ind.is_primary_key = 0\n" +
					"    AND ind.is_unique_constraint = 0  \n" +
					"    AND t.is_ms_shipped = 0  \n" +
					"    AND t.name =" + "'" + tableName.toUpperCase() + "'" + "\n" +
					") T2; \n" +
					"                     \n" +
					"SELECT IndexName AS index_name, ColumnName =  \n" +
					"STUFF(\n" +
					"(SELECT ','  + ColumnName \n" +
					"\tFROM #TEMPTABLE b  \n" +
					"\tWHERE b.IndexName = a.IndexName \n" +
					"\tFOR XML PATH('')), \n" +
					"1, 1, '') \n" +
					"FROM #TEMPTABLE a \n" +
					"GROUP BY IndexName;\n";

			sql2 = "SELECT COLUMN_NAME as column_name\n" +
					"FROM INFORMATION_SCHEMA.COLUMNS\n" +
					"WHERE TABLE_NAME =" + "'" + tableName + "'" + "\n" +
					"AND IS_NULLABLE = 'NO'";

			return getDesiredIndexes (dbType, urlWithDB, user, pwd, tableName, sql1, sql2);

		}

		else {

			return null;

		}

	}

	private HashMap<String, String> getDesiredIndexes(String dbType, String url, String userName, String password, String tbl, String sql1, String sql2) {

		Connection conn = null;
		Statement stmt1 = null;
		Statement stmt2 = null;
		ResultSet rs1 = null;
		ResultSet rs2 = null;

		ArrayList<String> notNullColumns = new ArrayList<String>();
		String[] indexColumns;
		HashMap<String, String> finalMap = new HashMap<String, String>();

		try {
			conn = DriverManager.getConnection(url, userName, password);
			stmt1 = conn.createStatement();
			stmt2 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql1);
			rs2 = stmt2.executeQuery(sql2);

			while(rs2.next()) {
				if (dbType.equalsIgnoreCase("oracle")) {
					notNullColumns.add(rs2.getString("COLUMN_NAME"));
				} else {
					notNullColumns.add(rs2.getString("column_name"));
				}
			}

			//Extract data from result set
			while(rs1.next()) {

				//Retrieve by column name

				if (dbType.equalsIgnoreCase("oracle")) {
					indexColumns = getArrayFromCSV(rs1.getString("STRING_AGG"));
				} else if (dbType.equalsIgnoreCase("sqlserver")) {
					indexColumns = getArrayFromCSV(rs1.getString("ColumnName"));
				}

				else {
					indexColumns = getArrayFromCSV(rs1.getString("string_agg"));
				}

				if(arrayContainsArray(notNullColumns.toArray(new String[notNullColumns.size()]), indexColumns)) {
					// The index column names are all NOT NULL. Add the index and column names to dictionary


					if (dbType.equalsIgnoreCase("oracle")) {
						finalMap.put(rs1.getString("INDEX_NAME"), rs1.getString("STRING_AGG"));
					}

					else if (dbType.equalsIgnoreCase("sqlserver")) {
						finalMap.put(rs1.getString("index_name"), rs1.getString("ColumnName"));
					}
					else {
						finalMap.put(rs1.getString("index_name"), rs1.getString("string_agg"));
					}

				}
			}

			if(dbType.equalsIgnoreCase("sqlserver"))
			{
				stmt1.executeUpdate("DROP TABLE #TEMPTABLE");
			}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		finally {
			try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
			try { if (rs2 != null) rs2.close(); } catch (Exception e) {};
			try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
			try { if (stmt2 != null) stmt2.close(); } catch (Exception e) {};
			try { if (conn != null) conn.close(); } catch (Exception e) {};
		}

		// Get all the unique indexes, including primary key index, aling with the colomn names
		// as comma separated value that comprise the unique index

		return finalMap;
	}

	private String[] getArrayFromCSV (String csv) {

		return csv.split(",");
	}

	private Boolean arrayContainsArray (String [] container, String[] contained) {
		
		return Arrays.asList(container).containsAll(Arrays.asList(contained));
	}

	public List<String> getPrimryIndexesWithColumns(Map<String, String> connectionProps, String tableName) {

		String sql1 = null;
		if(connectionProps.get("database").equalsIgnoreCase("mysql")) {
			sql1 = "SELECT distinct\n" +
					"INDEX_NAME as index_name, group_concat(column_name order by seq_in_index) as string_agg \n" +
					"FROM information_schema.statistics \n" +
					"WHERE table_schema not in ('information_schema', 'mysql', 'performance_schema', 'sys') \n" +
					"AND non_unique = 0 \n" +
					"AND TABLE_NAME = " + "'" + tableName + "'" + "\n" +
					"AND INDEX_NAME = 'PRIMARY'\n" +
					"GROUP BY index_schema, index_name, index_type, table_name \n" +
					"ORDER BY index_schema, index_name";
		}

		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		String[] pkColumns = null;
		try {
			conn = DriverManager.getConnection(connectionProps.get("url"), connectionProps.get("username"), connectionProps.get("password"));
			stmt1 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql1);

			//Extract data from result set
			while(rs1.next()) {

				//Retrieve by column name
				pkColumns = getArrayFromCSV(rs1.getString("string_agg"));

			}
			
			return Arrays.asList(pkColumns);

		} catch (SQLException e) {
			e.printStackTrace();
		}

		finally {
			try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
			try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
			try { if (conn != null) conn.close(); } catch (Exception e) {};
		}
		
		return null;

	}


}
