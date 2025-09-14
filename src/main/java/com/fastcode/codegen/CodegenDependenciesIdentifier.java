package com.fastcode.codegen;

import java.sql.Connection;
import java.sql.SQLException;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.commons.logging.LoggingHelper;
import com.zaxxer.hikari.HikariDataSource;

@Component
public class CodegenDependenciesIdentifier {

	private static String SPRING_VERSION = "2.1.4";
	private static String MAVEN_VERSION = "3.5.4";
	private static String NODE_VERSION = "10.7.0";
	private static String PSQL_VERSION = "9.6"; 
	private static String ANGULAR_VERSION = "8";
	private static String JAVA_VERSION = "1.8";
	private static String destinationPath = null;
	private static String command = null;

	@Autowired
	private CommandUtils commandUtils;
	
	@Autowired
	private GitRepositoryManager gitRepositoryManager;

	@Autowired
	private LoggingHelper logHelper;

	public void setDestinationPath(String path) {
		destinationPath = path;
	}

	public boolean isSpringCliInstalled() {
		command = "spring --version";

		String result = commandUtils.runProcess(command,destinationPath);

		if(result.isEmpty()) { 
			logHelper.getLogger().error("SpringCli is not found on your computer.");
			return false;
		}

		String regex = "(?!\\.)(\\d+(\\.\\d+)+)(?:[-.][A-Z]+)?(?![\\d.])$";
		result =result.replaceAll(regex, "$1");
		result = result.replaceAll("[^\\d.]", "");

		if(commandUtils.versionCompare(result, SPRING_VERSION)== -1)
		{
			logHelper.getLogger().error("Update to the minimum required version of Spring Cli "+ SPRING_VERSION);
			return false;
		}

		return true;
	}

	public boolean isMavenInstalled() {
		command = "mvn --version";

		String result = commandUtils.runProcess(command,destinationPath);

		if(result.isEmpty()) {
			logHelper.getLogger().error("Maven is not found on your computer.");
			return false;
		}

		String arr[] = result.split("\\(");
		result = arr[0].replaceAll("[^\\d.]", "");

		if(commandUtils.versionCompare(result, MAVEN_VERSION)== -1)
		{
			logHelper.getLogger().error("Update to the minimum required version of Maven "+ MAVEN_VERSION);
			return false;
		}

		return true;
	}

	public boolean isJavaInstalled() {
		String result =System.getProperty("java.specification.version");

		if(result.isEmpty()) {
			logHelper.getLogger().error("Java is not found on your computer.");
			return false;
		}

		if(commandUtils.versionCompare(result, JAVA_VERSION)== -1)
		{
			logHelper.getLogger().error("Update to the minimum required version of JAVA "+ JAVA_VERSION);
			return false;
		}

		return true;
	}

	public boolean isNodeInstalled() {
		command = "node --version";

		String result = commandUtils.runProcess(command,destinationPath);

		if(result.isEmpty()) {
			logHelper.getLogger().error("Node is not found on your computer.");
			return false;
		}
		result = result.replaceAll("[^\\d.]", "");

		if(commandUtils.versionCompare(result, NODE_VERSION)== -1)
		{
			logHelper.getLogger().error("Update to the minimum required version of Node "+ NODE_VERSION);
			return false;
		}

		return true;
	}

	public boolean isPsqlInstalled() {
		command = "psql --version";

		String result = commandUtils.runProcess(command,destinationPath);

		if(result.isEmpty()) {
			logHelper.getLogger().error("PSQL is not found on your computer.");
			return false;
		}
		result = result.replaceAll("[^\\d.]", "");

		if(commandUtils.versionCompare(result, PSQL_VERSION)== -1)
		{
			logHelper.getLogger().error("Update to the minimum required version of PSQL "+ PSQL_VERSION);
			return false;
		}

		return true;
	}

	public boolean isAngularInstalled() {
		command = "ng --version";

		String result = commandUtils.runProcess(command,destinationPath);

		if(result.isEmpty()) {
			logHelper.getLogger().error("Angular is not found on your computer.");
			return false;
		}

		String arr[] = result.split("\\:");
		result = arr[1].replaceAll("[^\\d.]", "");
		
		String r1[] = result.split("\\.");
		if(r1[0] !=null && !r1[1].isEmpty() && r1[0].equals(ANGULAR_VERSION)) {
			return true;
		}
		else {
			logHelper.getLogger().error("Update to the minimum required version of Angular Cli "+ ANGULAR_VERSION);
			return false;
		}
 
//		if(commandUtils.versionCompare(result, ANGULAR_VERSION)== -1)
//		{
//			logHelper.getLogger().error("Update to the minimum required version of Angular Cli "+ ANGULAR_VERSION);
//			return false;
//		}
//
//		return true;
	}
	
	public boolean checkGitRequirements()
	{
		if(gitRepositoryManager.isGitInstalled()) { 
			if(!gitRepositoryManager.isGitInitialized()) {
				gitRepositoryManager.initializeGit();
				logHelper.getLogger().info("Git repository initialized.");
			}
			//Clean up old files if needed
		}
		else {
			logHelper.getLogger().error("Git repository could not be initialized, as Git is not installed on your system.");
			return false;
		}
		
		return true;
	}
	
	public boolean isPrettierInstalled() {
		command = "prettier --version";
		String result = commandUtils.runProcess(command,destinationPath);
		return !result.isEmpty();
	}

	public boolean checkDependencies()
	{
		checkGitRequirements();
//		if( !isMavenInstalled() || !isJavaInstalled() || !isNodeInstalled() || !isPsqlInstalled() || !isAngularInstalled() || !checkGitRequirements())
//		{
//			return false;
//		}

		return true;
	}

	
	public HikariDataSource myDataSource(Map<String,String> connectionProps) 
	{
		HikariDataSource datasource = new HikariDataSource();
		
		datasource.setJdbcUrl(connectionProps.get("url"));
		datasource.setUsername(connectionProps.get("username"));
		datasource.setPassword(connectionProps.get("password"));
		datasource.setDriverClassName(connectionProps.get("driverName"));
		datasource.setMaximumPoolSize(2);
		datasource.setIdleTimeout(10000);
		datasource.setMinimumIdle(1);
        datasource.setMaxLifetime(30000);
        datasource.setConnectionTimeout(20000);
        
		return datasource;
	}
	
	public Boolean testConnection(Map<String,String> connectionProps)
	{
		Connection conn = null;
		try {
			conn = myDataSource(connectionProps).getConnection();
			conn.isValid(10);
			return true;
		} catch (SQLException e) {
			logHelper.getLogger().error("\nInvalid Credentials. Unable to connect to database");
			return false;
		}
	  finally {
		 if(conn!=null)
		 {
			 try {
				conn.close();
			} catch (SQLException e) {
				logHelper.getLogger().error("\n Unable to close database connection");
				return false;
			}
		 }
	 }
	}
	

}
