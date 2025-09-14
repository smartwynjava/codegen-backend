package com.fastcode.entitycodegen;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import org.apache.openjpa.jdbc.conf.JDBCConfiguration;
import org.apache.openjpa.jdbc.conf.JDBCConfigurationImpl;
import org.apache.openjpa.jdbc.meta.ReverseMappingTool;
import org.apache.openjpa.jdbc.schema.SchemaTool;
import org.apache.openjpa.jdbc.sql.DBDictionary;
import org.apache.openjpa.lib.util.Options;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.codegen.SchemaFileModifier;
import com.fastcode.commons.logging.LoggingHelper;

@Component
public class ReverseMapping {

	@Autowired
	LoggingHelper logHelper;
	
	@Autowired
	SchemaFileModifier schemaFileModifier;

	public void run(String packageName, String directory, String schemaName, Map<String,String> connectionProps, Map<String,List<FieldDetails>> pkDetailsList) throws IOException, SQLException 
	{

		Options opts = new Options(); 

		try {
			if(connectionProps.get("database").equalsIgnoreCase("h2")) {
				schemaName="timesheet";
			}

			System.out.println("directory " + directory);
			JDBCConfiguration  conn = configureJdbc(connectionProps);
			
			String[] optionsArray = {"-a", "reflect", "-f", "schema.xml", };
			final String[] arguments = opts.setFromCmdLine(optionsArray);
			SchemaTool.run(conn, arguments, opts);
			
			if(connectionProps.get("database").equalsIgnoreCase("postgresql")) {
			schemaFileModifier.removeInvalidSchemaTags("schema.xml", schemaName);
			
			}
			
			schemaFileModifier.updateInvalidColumnType("schema.xml", connectionProps.get("database"));
			
			if(pkDetailsList != null && !pkDetailsList.isEmpty()) {
			schemaFileModifier.addPrimaryKeyTag("schema.xml", pkDetailsList, connectionProps.get("database"));
			}
			
			ReverseMappingTool.run(conn, configureCommandLineArguments(packageName,directory,schemaName,opts, connectionProps.get("database")), opts);
			conn.close();

			logHelper.getLogger().info(" Generating resources ... ");

		} catch (RuntimeException e) {
			e.printStackTrace();
			logHelper.getLogger().info("Unable to run reverse mapping tool. Provided schema is not valid.");
			//	e.printStackTrace();
			throw new SQLException(e.getMessage());
		} catch (SQLException e) {
			e.printStackTrace();
			logHelper.getLogger().info("Unable to run reverse mapping tool.");
			throw new SQLException(e.getMessage());
		} catch (IOException e) {
			e.printStackTrace();
			logHelper.getLogger().info("Unable to run reverse mapping tool.");
			throw new IOException(e.getMessage());
		}

	}

	public String[] configureCommandLineArguments(String packageName, String directory, String schemaName, Options opts, String database)
	{ 
		String typeMap = "";
		if(database.equalsIgnoreCase("postgresql")) {
			typeMap = "int2=java.lang.Short," +
					"int4=java.lang.Integer," +
					"int8=java.lang.Long," +
					"numeric=java.math.BigDecimal," +
					"float4=java.lang.Float," +
					"float8=java.lang.Double," +
					"serial=java.lang.Integer," +
					"bigserial=java.lang.Long," +
					"timestamp=java.time.LocalDateTime," +
					"timestamptz=java.time.OffsetDateTime," +
					"date=java.time.LocalDate," +
					"time=java.time.LocalTime," +
					"timetz=java.time.OffsetTime," +
					"bool=java.lang.Boolean," +
					"inet=java.lang.String," +
					"json=java.lang.String," +
					"jsonb=java.lang.String," +
					"xml=java.lang.String," +
					"uuid=java.util.UUID" ;
			//					"cidr=java.lang.String," +
			//					"macaddr=java.lang.String," +
			//					"bit=java.lang.Boolean," +

			//					"varbit=java.lang.String";

		} else if (database.equalsIgnoreCase("sqlserver")) {
			typeMap = "" +
					"bigint=java.math.BigInteger," +
					"date=java.time.LocalDate," +
					"datetime=java.time.LocalDateTime," +
					"datetime2=java.time.LocalDateTime," +
					"datetimeoffset=java.time.OffsetDateTime," +
					"smalldatetime=java.time.LocalDateTime," +
					"time=java.time.LocalTime," +
					"timestamp=java.time.LocalDateTime," +
					"tinyint=java.lang.Short," +
					//				"xml=java.sql.SQLXML," +
					"bit=java.lang.Boolean";

		} else if (database.equalsIgnoreCase("oracle")) {
			typeMap = "NVARCHAR2=java.lang.String," +
					"BINARY_FLOAT=java.lang.Float," +
					"BINARY_DOUBLE=java.lang.Double," +
					"DATE=java.time.LocalDate," +
					"TIMESTAMP(6)=java.time.LocalDateTime," +
					"TIMESTAMP(6) WITH TIME ZONE=java.time.OffsetDateTime," +
					"TIMESTAMP(6) WITH LOCAL TIME ZONE=java.time.OffsetDateTime," +
					//					"ROWID=java.sql.ROWID," +
					//					"UROWID=java.sql.ROWID," +
					//					"CLOB=java.sql.CLOB," +
					//					"NCLOB=java.sql.NCLOB," +
					//					"BLOB=java.sql.BLOB," +
					"NUMBER=java.math.BigDecimal," +
					"FLOAT=java.lang.Double";

		}
		else if (database.equalsIgnoreCase("mysql") || database.equalsIgnoreCase("h2")) {
			typeMap = "" +
					"TINYINT=java.lang.Short," +
					"TINYINT UNSIGNED=java.lang.Short," +
					"BIT(1)=java.lang.Boolean," +
					"boolean=java.lang.Boolean," +
					"DECIMAL=java.math.BigDecimal," +
					"DOUBLE=java.math.BigDecimal," +
					"DATE=java.time.LocalDate," +
					"TIME=java.time.LocalTime," +
					"DATETIME=java.time.LocalDateTime," +
					"TIMESTAMP=java.time.LocalDateTime," +
					"YEAR=java.time.LocalDate," +
					"BIGINT UNSIGNED=java.math.BigInteger," +
					"MEDIUMINT UNSIGNED=java.lang.Integer," +
					"FLOAT=java.lang.Float";

			if(database.equalsIgnoreCase("h2")) {
				typeMap += ", byte[]=java.lang.Boolean," +
						"date=java.time.LocalDate," +
						"time=java.time.LocalTime," +
						"datetime=java.time.LocalDateTime," +
						"timestamp=java.time.LocalDateTime";
			}
		}
		if(schemaName != null) {
			String schemaKey= schemaName.contains(",")?"-s":"-schema";
			System.out.println(" schema name " + schemaName);
			String[] optionsArray = {"-pkg", packageName, "-d", directory, schemaKey, schemaName, "-ann","t", "-metadata", "none", "-no" , "t", "-gc" , "t","-typeMap", typeMap, "schema.xml"};
			String[] arguments = opts.setFromCmdLine(optionsArray);
			//return new String[] { "schema.xml" };
			return arguments;
		}
		else
		{
			String[] optionsArray = {"-pkg", packageName, "-d", directory, "-ann","t", "-metadata", "none" , "-no" , "t" , "-gc" , "t","-typeMap", typeMap, "schema.xml"};
			final String[] arguments = opts.setFromCmdLine(optionsArray);
			return arguments;
		}

	}

	public JDBCConfiguration configureJdbc(Map<String,String> connectionProps)
	{
		JDBCConfiguration conf = new JDBCConfigurationImpl();

		conf.setConnectionURL(connectionProps.get("url"));
		conf.setConnectionUserName(connectionProps.get("username"));
		conf.setConnectionPassword(connectionProps.get("password"));
		conf.setConnectionDriverName(connectionProps.get("driverName"));

		DBDictionary dc = conf.getDBDictionaryInstance();
		dc.supportsAutoAssign = true;
		dc.supportsNullTableForGetPrimaryKeys = false;
		dc.supportsNullTableForGetIndexInfo = false;

		conf.setDBDictionary(dc);

		return conf;
	}

}
