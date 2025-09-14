package com.fastcode.entitycodegen;

import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.stereotype.Service;

import java.sql.*;
import java.util.*;

@Service
public class Validator {

	String excludeTables = "'databasechangeloglock', 'databasechangelog', 'jv_commit_property', 'jv_snapshot', 'jv_global_id', 'jv_commit', 'ldap_role_history', 'ldap_user_history', 'qrtz_triggers','qrtz_locks','qrtz_job_details','qrtz_scheduler_state','qrtz_paused_trigger_grps','qrtz_fired_triggers','qrtz_cron_triggers','qrtz_simprop_triggers','qrtz_blob_triggers','qrtz_simple_triggers','qrtz_calendars','job_history','report','reportversion','dashboard','dashboardversion','dashboardversionreport', 'locks', 'email_attachments', 'email_history'";

	
	public List<String> excludeTablesList (String authTable, AuthenticationType authType) {
		List<String> tables = new ArrayList<String>();
		
		if(!authType.equals(AuthenticationType.NONE)) {
		if(authTable == null) {
			tables.add("f_user");
			tables.add("userpermission");
			tables.add("userrole");
			tables.add("userpreference");
			
		}
		else {
			tables.add(authTable);
			tables.add(authTable + "permission");
			tables.add(authTable + "role");
			tables.add(authTable + "preference");
		}
		
		tables.add("role");
		tables.add("permission");
		tables.add("rolepermission");
		tables.add("tokenverification");
		tables.add("jwt_entity");
		}
		
		List<String> otherTables = new ArrayList<String>(Arrays.asList(excludeTables.split(",")));
		tables.addAll(otherTables);
		return tables;
				
	}
	public List<String> doAllTablesHavePrimaryKeys(String url, String userName, String password, String dbName, String schemaName, String dbType) throws InvalidInputException {

		String sql = null;

		if(dbType.equalsIgnoreCase("postgresql")) {
			sql = "select tbl.table_schema, tbl.table_name \n" +
					"from information_schema.tables tbl \n" +
					"where table_type = 'BASE TABLE' \n" +
					"and table_schema = '"+ schemaName +"' \n" +
					"and table_schema not in ('pg_catalog', 'information_schema') \n" +
					"and table_name not in ("+excludeTables+") \n" +
					"and not exists (select 1 \n" +
					"from information_schema.key_column_usage kcu \n" +
					"where kcu.table_name = tbl.table_name \n" +
					"and kcu.table_schema = tbl.table_schema)";
		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			sql = "select tab.table_schema as database_name, \n" +
					"       tab.table_name as table_name \n" +
					"from information_schema.tables tab \n" +
					"left join information_schema.table_constraints tco \n" +
					"          on tab.table_schema = tco.table_schema \n" +
					"          and tab.table_name = tco.table_name \n" +
					"          and tco.constraint_type = 'PRIMARY KEY' \n" +
					"where tco.constraint_type is null \n" +
					"      and tab.table_schema not in('mysql', 'information_schema', \n" +
					"                                  'performance_schema', 'sys') \n" +
					"and tab.table_name not in ("+ excludeTables +") \n" +
					"      and tab.table_type = 'BASE TABLE' \n" +
					"      and tab.table_schema = " + "'" + dbName + "'" + "\n" +
					"order by tab.table_schema, \n" +
					"         tab.table_name";
		}
		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		ArrayList<String> tablesWithoutPrimaryKeys = new ArrayList<>();
		String newUrl = url;

		//        if(dbType.equalsIgnoreCase("postgres")) {
		//            newUrl = url + "?currentSchema=" + schemaName;
		//        }
		//
		//        else if (dbType.equalsIgnoreCase("MySQL")) {
		//            newUrl = url;
		//        }

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {
				tablesWithoutPrimaryKeys.add(rs1.getString("table_name"));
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

		return tablesWithoutPrimaryKeys;
	}

	public Boolean areDateTimeTypesAPartOfPrimaryKey(String url, String userName, String password, String tableName, String dbName, String schemaName, String dbType) throws InvalidInputException {

		String sql = null;

		if(dbType.equalsIgnoreCase("postgresql")) {
			sql = "SELECT a.attname, format_type(a.atttypid, a.atttypmod) AS data_type \n" +
					"FROM   pg_index i \n" +
					"JOIN   pg_attribute a ON a.attrelid = i.indrelid \n" +
					"                     AND a.attnum = ANY(i.indkey) \n" +
					"WHERE  i.indrelid = " + "'\"" + tableName + "\"'" + "::regclass \n" +
					"AND    i.indisprimary";
		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			sql = "SELECT COLUMN_NAME AS column_name, DATA_TYPE AS data_type from INFORMATION_SCHEMA.COLUMNS \n" +
					"WHERE TABLE_SCHEMA=" + "'" + dbName + "'" + "AND TABLE_NAME="+ "'" + tableName + "'" + "\n" +
					"AND COLUMN_KEY='PRI'";
		}
		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		ArrayList<String> columnTypes = new ArrayList<>();

		String newUrl = url;

		//        if(dbType.equalsIgnoreCase("postgres")) {
		//            newUrl = url + "?currentSchema=" + schemaName;
		//        }
		//
		//        else if (dbType.equalsIgnoreCase("MySQL")) {
		//            newUrl = url;
		//        }

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();
			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {
				columnTypes.add(rs1.getString("data_type"));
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

		if(dbType.equalsIgnoreCase("postgresql")) {
			for (int i = 0; i < columnTypes.size(); i++) {
				//System.out.println(columnTypes.get(i));
				if (columnTypes.get(i) != null &&
						columnTypes.get(i).toLowerCase().contains("date") ||
						columnTypes.get(i).toLowerCase().contains("time")) {
					return true;
				}
			}
		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			for (int i = 0; i < columnTypes.size(); i++) {
				//System.out.println(columnTypes.get(i));
				if (columnTypes.get(i).equalsIgnoreCase("date") ||
						columnTypes.get(i).equalsIgnoreCase("time") ||
						columnTypes.get(i).equalsIgnoreCase("datetime") ||
						columnTypes.get(i).equalsIgnoreCase("timestamp") ||
						columnTypes.get(i).equalsIgnoreCase("year")) {

					return true;
				}
			}
		}

		return false;
	}

	public String areAllForeignKeysPrimaryKeys(String url, String userName, String password, String tableName, String dbName, String schemaName, String dbType) throws InvalidInputException {

		/*
        For each FK constraint,
        1. Identify parent table name
        2. Get the parent table primary key column(s)
        3. Compare columns of FK with the columns of the primary key of the parent table
        4. If they don't match, we have a schema violation for the table
		 */

		// Get all the FK constraints

		String sql = null;

		if(dbType.equalsIgnoreCase("postgresql")) {
			sql =

					"select \n" +
							"    string_agg(att2.attname,',') as child_columns, \n" +
							"    cl.relname as parent_table, \n" +
							"    string_agg(att.attname, ',') as parent_columns, \n" +
							"    conname \n" +
							"from \n" +
							"   (select \n" +
							"       unnest(con1.conkey) as parent, \n" +
							"       unnest(con1.confkey) as child, \n" +
							"       con1.confrelid, \n" +
							"       con1.conrelid, \n" +
							"       con1.conname \n" +
							"    from \n" +
							"        pg_class cl \n" +
							"        join pg_namespace ns on cl.relnamespace = ns.oid \n" +
							"        join pg_constraint con1 on con1.conrelid = cl.oid \n" +
							"    where \n" +
							"        cl.relname = " + "'" + tableName + "'" + " \n" +
							"        and ns.nspname = " + "'" + schemaName + "'" + " \n" +
							"        and con1.contype = 'f' \n" +
							"   ) con \n" +
							"   join pg_attribute att on \n" +
							"       att.attrelid = con.confrelid and att.attnum = con.child \n" +
							"   join pg_class cl on \n" +
							"       cl.oid = con.confrelid \n" +
							"   join pg_attribute att2 on \n" +
							"       att2.attrelid = con.conrelid and att2.attnum = con.parent \n" +
							"   GROUP BY \n" +
							"   cl.relname, \n" +
							"   con.conname";
		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			sql = "select concat(fks.constraint_schema, '.', fks.table_name) as child_table, \n" +
					"       '->' as rel, \n" +
					"       concat(fks.referenced_table_name) \n" +
					"              as parent_table, \n" +
					"       fks.constraint_name as conname, \n" +
					"       group_concat(kcu.referenced_column_name \n" +
					"            order by position_in_unique_constraint separator ', ') \n" +
					"             as parent_columns \n" +
					"from information_schema.referential_constraints fks \n" +
					"join information_schema.key_column_usage kcu \n" +
					"     on fks.constraint_schema = kcu.table_schema \n" +
					"     and fks.table_name = kcu.table_name \n" +
					"     and fks.constraint_name = kcu.constraint_name \n" +
					"where fks.constraint_schema = " + "'" + dbName + "'" + "AND fks.table_name = " + "'" + tableName + "'" + "\n" +
					"group by fks.constraint_schema, \n" +
					"         fks.table_name, \n" +
					"         fks.unique_constraint_schema, \n" +
					"         fks.referenced_table_name, \n" +
					"         fks.constraint_name \n" +
					"order by fks.constraint_schema, \n" +
					"         fks.table_name";

		}

		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		ArrayList<List<String>> fks = new ArrayList<>();

		String newUrl = url;

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {

				String constraint_name = rs1.getString("conname");
				String parent_columns = rs1.getString("parent_columns");
				String parent_table = rs1.getString("parent_table");

				List<String> lstr = new ArrayList<>();
				lstr.add(constraint_name);
				lstr.add(parent_columns);
				lstr.add(parent_table);

				fks.add(lstr);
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

		for (int i = 0; i < fks.size(); i++) {

			String parent_columns = fks.get(i).get(1);
			String primary_table = fks.get(i).get(2);

			String[] elements = parent_columns.split(",");
			List<String> fixedLenghtList = Arrays.asList(elements);

			ArrayList<String> fkColumnsList = new ArrayList<String>(fixedLenghtList);

			List<String> primaryKeyColumnsList = getPrimaryKeyColumns(url, userName, password, primary_table, dbName, schemaName, dbType);


			Collections.sort(fkColumnsList);
			Collections.sort(primaryKeyColumnsList);

			if(!fkColumnsList.toString().contentEquals(primaryKeyColumnsList.toString())) {
				return primary_table;
			}

		}

		return null;
	}


	//        else if (dbType.equalsIgnoreCase("MySQL")) {
	//
	//            sql = "select concat(fks.constraint_schema, '.', fks.table_name) as child_table, \n" +
	//                    "       '->' as rel, \n" +
	//                    "       concat(fks.unique_constraint_schema, '.', fks.referenced_table_name) \n" +
	//                    "              as parent_table, \n" +
	//                    "       fks.constraint_name as conname, \n" +
	//                    "       group_concat(kcu.referenced_column_name \n" +
	//                    "            order by position_in_unique_constraint separator ', ') \n" +
	//                    "             as parent_columns \n" +
	//                    "from information_schema.referential_constraints fks \n" +
	//                    "join information_schema.key_column_usage kcu \n" +
	//                    "     on fks.constraint_schema = kcu.table_schema \n" +
	//                    "     and fks.table_name = kcu.table_name \n" +
	//                    "     and fks.constraint_name = kcu.constraint_name \n" +
	//                    "where fks.constraint_schema = " + "'" + dbName + "'" + "AND fks.table_name = " + "'" + tableName + "'" + "\n" +
	//                    "group by fks.constraint_schema, \n" +
	//                    "         fks.table_name, \n" +
	//                    "         fks.unique_constraint_schema, \n" +
	//                    "         fks.referenced_table_name, \n" +
	//                    "         fks.constraint_name \n" +
	//                    "order by fks.constraint_schema, \n" +
	//                    "         fks.table_name";
	//
	//
	//
	//        }
	//
	//        Connection conn = null;
	//        Statement stmt1 = null;
	//        ResultSet rs1 = null;
	//
	//        ArrayList<List<String>> fks = new ArrayList<>();
	//
	//        String newUrl = url;
	//
	////        if(dbType.equalsIgnoreCase("postgres")) {
	////            newUrl = url + "?currentSchema=" + schemaName;
	////        }
	////
	////        else if (dbType.equalsIgnoreCase("MySQL")) {
	////            newUrl = url;
	////        }
	//
	//        try {
	//            conn = DriverManager.getConnection(newUrl, userName, password);
	//            stmt1 = conn.createStatement();
	//
	//            rs1 = stmt1.executeQuery(sql);
	//
	//            while (rs1.next()) {
	//
	//                String constraint_name = rs1.getString("conname");
	//                String parent_columns = rs1.getString("parent_columns");
	//                String parent_table = rs1.getString("parent_table");
	//
	//                List<String> lstr = new ArrayList<>();
	//                lstr.add(constraint_name);
	//                lstr.add(parent_columns);
	//                lstr.add(parent_table);
	//
	//                fks.add(lstr);
	//            }
	//
	//        }
	//
	//        catch (SQLException e) {
	//            e.printStackTrace();
	//        }
	//
	//        finally {
	//            try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
	//            try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
	//            try { if (conn != null) conn.close(); } catch (Exception e) {};
	//        }
	//
	//        int matched = 0;
	//
	//        for (int i = 0; i < fks.size(); i++) {
	//
	//            String parent_columns = fks.get(i).get(1);
	//            String primary_table = fks.get(i).get(2);
	//
	//            String[] elements = parent_columns.split(",");
	//            List<String> fixedLenghtList = Arrays.asList(elements);
	//
	//            ArrayList<String> fkColumnsList = new ArrayList<String>(fixedLenghtList);
	//
	//            List<String> primaryKeyColumnsList = getPrimaryKeyColumns(url, userName, password, primary_table, schemaName, dbType);
	//
	//            Collections.sort(fkColumnsList);
	//            Collections.sort(primaryKeyColumnsList);
	//
	//            if(!fkColumnsList.toString().contentEquals(primaryKeyColumnsList.toString())) {
	//            	return primary_table;
	//            }
	//
	//        }
	//
	//        return null;
	//    }


	//    private List<String> getPrimaryKeyColumns(String url, String userName, String password, String primary_table, String schemaName, String dbType) {
	//
	//        String sql = null;
	//
	//        if(dbType.equalsIgnoreCase("postgresql")) {
	//
	//            sql = "SELECT a.attname, format_type(a.atttypid, a.atttypmod) AS data_type \n" +
	//                    "FROM   pg_index i \n" +
	//                    "JOIN   pg_attribute a ON a.attrelid = i.indrelid \n" +
	//                    "                     AND a.attnum = ANY(i.indkey) \n" +
	//                    "WHERE  i.indrelid = " + "'" + primary_table + "'" + "::regclass \n" +
	//                    "AND    i.indisprimary \n";
	//        }
	//
	//        else if (dbType.equalsIgnoreCase("MySQL")) {
	//
	//            sql = "SELECT COLUMN_NAME AS attname, DATA_TYPE AS data_type from INFORMATION_SCHEMA.COLUMNS \n" +
	//                    "WHERE TABLE_SCHEMA='sakila' AND TABLE_NAME='test4' \n" +
	//                    "AND COLUMN_KEY='PRI' \n";
	//        }
	//
	//        Connection conn = null;
	//        Statement stmt1 = null;
	//        ResultSet rs1 = null;
	//
	//        String newUrl = url;
	//
	////        if(dbType.equalsIgnoreCase("postgres")) {
	////            newUrl = url + "?currentSchema=" + schemaName;
	////        }
	////
	////        else if (dbType.equalsIgnoreCase("MySQL")) {
	////            newUrl = url;
	////        }
	//        ArrayList<String> pks = new ArrayList<>();
	//
	//        try {
	//            conn = DriverManager.getConnection(newUrl, userName, password);
	//            stmt1 = conn.createStatement();
	//            System.out.println(sql);
	//            rs1 = stmt1.executeQuery(sql);
	//
	//            while (rs1.next()) {
	//
	//                pks.add(rs1.getString("attname"));
	//
	//            }
	//
	//        }
	//
	//        catch (SQLException e) {
	//            e.printStackTrace();
	//        }
	//
	//        finally {
	//            try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
	//            try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
	//            try { if (conn != null) conn.close(); } catch (Exception e) {};
	//        }
	//
	//        return pks;
	//    }

	private List<String> getPrimaryKeyColumns(String url, String userName, String password, String primary_table, String dbName, String schemaName, String dbType) throws InvalidInputException {

		String sql = null;

		if(dbType.equalsIgnoreCase("postgresql")) {

			sql = "SELECT a.attname, format_type(a.atttypid, a.atttypmod) AS data_type \n" +
					"FROM   pg_index i \n" +
					"JOIN   pg_attribute a ON a.attrelid = i.indrelid \n" +
					"                     AND a.attnum = ANY(i.indkey) \n" +
					"WHERE  i.indrelid = " + "'\"" + primary_table + "\"'" + "::regclass \n" +
					"AND    i.indisprimary \n";
		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			sql = "SELECT COLUMN_NAME AS attname, DATA_TYPE AS data_type from INFORMATION_SCHEMA.COLUMNS \n" +
					"WHERE TABLE_SCHEMA="+ "'" + dbName + "'" + " AND TABLE_NAME=" + "'" + primary_table + "'" + "\n" +
					"AND COLUMN_KEY='PRI' \n";
		}

		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		String newUrl = url;

//		if(dbType.equalsIgnoreCase("postgres")) {
//			newUrl = url + "?currentSchema=" + schemaName;
//		}
//
//		else if (dbType.equalsIgnoreCase("MySQL")) {
//			newUrl = url;
//		}
		ArrayList<String> pks = new ArrayList<>();

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();
			System.out.println(sql);
			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {

				pks.add(rs1.getString("attname"));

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

		return pks;
	}


	public List<String> areAllColumnsOfSupportedTypes(String url, String userName, String password, String tableName, String dbName, String schemaName, String dbType) {

		ArrayList<String> supportedDataTypes = new ArrayList<>();
		String sql = "";

		if(dbType.equalsIgnoreCase("postgresql")) {
			supportedDataTypes.add("integer");
			supportedDataTypes.add("bigint");
			supportedDataTypes.add("numeric");
			supportedDataTypes.add("real");
			supportedDataTypes.add("double precision");
			supportedDataTypes.add("smallint");
			supportedDataTypes.add("character varying");
			supportedDataTypes.add("char");
			supportedDataTypes.add("\"char\"");
			supportedDataTypes.add("character");
			supportedDataTypes.add("text");
			supportedDataTypes.add("timestamp without time zone");
			supportedDataTypes.add("timestamp with time zone");
			supportedDataTypes.add("date");
			supportedDataTypes.add("time without time zone");
			supportedDataTypes.add("time with time zone");
			supportedDataTypes.add("boolean");
			supportedDataTypes.add("bit");
			supportedDataTypes.add("ARRAY");
			supportedDataTypes.add("xml");
			supportedDataTypes.add("inet");
			supportedDataTypes.add("json");
			supportedDataTypes.add("jsonb");
			supportedDataTypes.add("uuid");
			supportedDataTypes.add("bytea");
			supportedDataTypes.add("USER-DEFINED");

			// What will be the column data types for the following?
			/*
            Composite Types
            Domains
            Enums
            Object Identifiers
            pg_Isn
            Psuedo Types
            Text search Types
			 */
			sql = "select column_name AS column_name,data_type AS data_type \n" +
					"from information_schema.columns \n" +
					"WHERE TABLE_SCHEMA="+ "'" + schemaName + "'" + " AND table_name = " + "'" + tableName + "'";

		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			supportedDataTypes.add("int");
			supportedDataTypes.add("tinyint");
			supportedDataTypes.add("smallint");
			supportedDataTypes.add("mediumint");
			supportedDataTypes.add("bigint");
			supportedDataTypes.add("decimal");
			supportedDataTypes.add("float");
			supportedDataTypes.add("double");
			supportedDataTypes.add("bit");
			supportedDataTypes.add("char");
			supportedDataTypes.add("varchar");
			supportedDataTypes.add("text");
			supportedDataTypes.add("tinytext");
			supportedDataTypes.add("mediumtext");
			supportedDataTypes.add("longtext");
			supportedDataTypes.add("enum");
			supportedDataTypes.add("set");
			supportedDataTypes.add("date");
			supportedDataTypes.add("time");
			supportedDataTypes.add("datetime");
			supportedDataTypes.add("timestamp");
			supportedDataTypes.add("year");
			supportedDataTypes.add("json");
			supportedDataTypes.add("binary");
			supportedDataTypes.add("varbinary");
			supportedDataTypes.add("blob");
			supportedDataTypes.add("longblob");
			supportedDataTypes.add("mediumblob");
			supportedDataTypes.add("tinyblob");

			sql = "select column_name AS column_name,data_type AS data_type \n" +
					"from information_schema.columns \n" +
					"WHERE TABLE_SCHEMA="+ "'" + dbName + "'" + " AND table_name = " + "'" + tableName + "'";

		}
		
		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		String newUrl = url;

		//        if(dbType.equalsIgnoreCase("postgres")) {
		//            newUrl =  url + "?currentSchema=" + schemaName;
		//        }
		//
		//        else if (dbType.equalsIgnoreCase("MySQL")) {
		//
		//            newUrl = url;
		//        }
		ArrayList<String> dataTypes = new ArrayList<>();

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {

				dataTypes.add(rs1.getString("data_type"));

			}

		}
		catch (SQLException e) {
			e.printStackTrace();
			return null;
		}

		finally {
			try { if (rs1 != null) rs1.close(); } catch (Exception e) {};
			try { if (stmt1 != null) stmt1.close(); } catch (Exception e) {};
			try { if (conn != null) conn.close(); } catch (Exception e) {};
		}

		List<String> unSupportedDataTypes = new ArrayList<>();

		for(int i=0; i< dataTypes.size(); i++) {

			String dataType = dataTypes.get(i);

			if (!supportedDataTypes.contains(dataType)) {
				unSupportedDataTypes.add(dataType);
			}
		}
		return unSupportedDataTypes;
	}

	public Boolean isVersionColumnExists(String url, String userName, String password, String tableName, String dbName, String schemaName, String dbType) throws InvalidInputException {

		String sql ="";
		if(dbType.equalsIgnoreCase("postgresql")) {
		sql = "select column_name AS column_name \n" +
				"from information_schema.columns \n" +
				"WHERE TABLE_SCHEMA="+ "'" + schemaName + "'" + " AND table_name = " + "'" + tableName + "'";
		}
		else if(dbType.equalsIgnoreCase("mysql")) {
		sql = "select column_name AS column_name \n" +
					"from information_schema.columns \n" +
					"WHERE TABLE_SCHEMA="+ "'" + dbName + "'" + " AND table_name = " + "'" + tableName + "'";
		}
		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		String newUrl = url;

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {

				if(rs1.getString("column_name").toString().equalsIgnoreCase("versiono")) {
					return true;
				}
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

		return false;
	}

	public List<String> getAllTablesFromSchema(String url, String userName, String password, String dbName, String schemaName, String dbType) throws InvalidInputException {

		String sql = null;

		if(dbType.equalsIgnoreCase("postgresql")) {
			sql = "SELECT * FROM information_schema.tables \n" +
					"WHERE table_schema = " + "'" + schemaName + "' \n"+
					"AND table_name not in ("+ excludeTables +") ";

		}

		else if (dbType.equalsIgnoreCase("MySQL")) {

			sql = "select table_name AS table_name \n" +
					"from information_schema.tables \n" +
					"where table_type = 'BASE TABLE' \n" +
					"        AND table_schema = " + "'" + dbName + "'" + "\n" +
					"AND table_name not in ("+ excludeTables +") \n"+
					"order by table_name";
		}

		Connection conn = null;
		Statement stmt1 = null;
		ResultSet rs1 = null;

		ArrayList<String> tableNames = new ArrayList<>();
		String newUrl = url;

		//        if(dbType.equalsIgnoreCase("postgres")) {
		//            newUrl = url + "?currentSchema=" + schemaName;
		//        }
		//
		//        else if (dbType.equalsIgnoreCase("MySQL")) {
		//            newUrl = url;
		//        }

		try {
			conn = DriverManager.getConnection(newUrl, userName, password);
			stmt1 = conn.createStatement();

			rs1 = stmt1.executeQuery(sql);

			while (rs1.next()) {
				tableNames.add(rs1.getString("table_name"));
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

		return tableNames;
	}
	
	public Map<String, List<String>> isInvalidEnum(String url, String userName, String password, String schemaName) throws SQLException {
		
			String sql = "select col.table_schema,\r\n"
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
						+ "      and typ.typtype = 'e' \r\n"
						+ "group by col.table_schema,\r\n"
						+ "         col.table_name,\r\n"
						+ "         col.ordinal_position,\r\n"
						+ "         col.column_name,\r\n"
						+ "         col.udt_name\r\n"
						+ "order by col.table_schema,\r\n"
						+ "         col.table_name,\r\n"
						+ "         col.ordinal_position; \r\n";
			

			Connection conn=null;
			Statement stmt1 = null;
			ResultSet rs1 = null;
            Map<String, String> enumMap = new HashMap<String, String>();
            Map<String,List<String>> invalidEnumTablesMap = new HashMap<String, List<String>>();
         //   List<String> invalidEnumTablesList = new ArrayList<String>();
			try {
				conn = DriverManager.getConnection(url, userName, password);
				enumMap = getAllEnumsWithTableNames(conn);
				stmt1 = conn.createStatement();
				rs1 = stmt1.executeQuery(sql);
				while (rs1.next()) {

					if(enumMap.containsKey(rs1.getString("enum_name"))) {
						String value = enumMap.get(rs1.getString("enum_name"));
						if(!value.equalsIgnoreCase(rs1.getString("table_schema")) && rs1.getString("table_schema").equalsIgnoreCase(schemaName)) {
							String tableName = rs1.getString("table_name");
						//	invalidEnumTablesList.add(rs1.getString("table_name"));
							if(!invalidEnumTablesMap.containsKey(tableName)) {
							List<String> colList = new ArrayList<>();
							colList.add(rs1.getString("column_name"));
							invalidEnumTablesMap.put(tableName, colList);
							}
							else if(invalidEnumTablesMap.containsKey(tableName)) {
								List<String> colList = new ArrayList<>();
								colList = invalidEnumTablesMap.get(tableName);
								colList.add(rs1.getString("column_name"));
								invalidEnumTablesMap.put(tableName, colList);
							}
						}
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
			
		return invalidEnumTablesMap;	

	}
	
	public Map<String, String> getAllEnumsWithTableNames(Connection conn) throws SQLException {
		String sql = "select distinct n.nspname as enum_schema,  \r\n"
				+ "       t.typname as enum_name\r\n"
				+ "from pg_type t \r\n"
				+ "   join pg_enum e on t.oid = e.enumtypid  \r\n"
				+ "   join pg_catalog.pg_namespace n ON n.oid = t.typnamespace";
		
		Statement stmt1 = null;
		ResultSet rs1 = null;
		Map<String, String> enumWithTableMap = new HashMap<String, String>();

		try {
			stmt1 = conn.createStatement();
			rs1 = stmt1.executeQuery(sql);
			while (rs1.next()) {
               enumWithTableMap.put(rs1.getString("enum_name"), rs1.getString("enum_schema"));	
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
	
	
	return enumWithTableMap;
	}
	
}

