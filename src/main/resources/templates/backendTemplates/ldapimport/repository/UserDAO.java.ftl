package [=PackageName].repository;

import java.sql.*;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.dao.EmptyResultDataAccessException;
import org.springframework.jdbc.core.BatchPreparedStatementSetter;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;
import [=BasePackageName].commons.search.SearchUtils;

<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=BasePackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable)>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>


@Repository
public class UserDAO {

	@Autowired
    private JdbcTemplate jdbcTemplate;

	@Autowired
	private Environment env;

    public int[] addUsers(List<String[]> usersList, String INSERT_SQL) {

		System.out.println(usersList);

		return this.jdbcTemplate.batchUpdate(INSERT_SQL,
			new BatchPreparedStatementSetter() {
				
				@Override
				public void setValues(PreparedStatement ps, int i) throws SQLException {
					ps.setString(1, usersList.get(i)[1]);
				}
				
				@Override
				public int getBatchSize() {
					return usersList.size();
				}
		});
    }

	//userList String[] array
	//{ldapId, firstName, lastName, email, userName, createDate, lastUpdated}

	public int[] addUserHistory(List<String[]> usersList, String INSERT_SQL_HISTORY) {

    	System.out.println(usersList);
		return this.jdbcTemplate.batchUpdate(INSERT_SQL_HISTORY,
				new BatchPreparedStatementSetter() {

					@Override
					public void setValues(PreparedStatement ps, int i) throws SQLException {
						ps.setString(1, usersList.get(i)[0]); // ldap_id
						ps.setString(2, usersList.get(i)[1]); // user name
						if(usersList.get(i)[3] !=null)
						ps.setTimestamp(3, Timestamp.valueOf(usersList.get(i)[3])); // Update time stamp
						else
							ps.setNull(3, java.sql.Types.TIMESTAMP);
					}

					@Override
					public int getBatchSize() {
						return usersList.size();
					}
				});
	}

	//userList String[] array
	//{ldapId, firstName, lastName, email, userName, createDate, lastUpdated}; Added the userName value from history table at the end of array

    public int[] updateUsers(List<String[]> updateUsersList, String UPDATE_SQL) {
		System.out.println(updateUsersList);

		return this.jdbcTemplate.batchUpdate(UPDATE_SQL,
			new BatchPreparedStatementSetter() {
				
				@Override
				public void setValues(PreparedStatement ps, int i) throws SQLException {
					ps.setString(1, updateUsersList.get(i)[1]);
				}
				
				@Override
				public int getBatchSize() {
					return updateUsersList.size();
				}
		});
    }

	//userList String[] array
	//{ldapId, firstName, lastName, email, userName, createDate, lastUpdated}

	public int[] updateUserHistory(List<String[]> updateUsersList, String UPDATE_SQL_HISTORY) {

		System.out.println(updateUsersList);

		return this.jdbcTemplate.batchUpdate(UPDATE_SQL_HISTORY,
				new BatchPreparedStatementSetter() {

					@Override
					public void setValues(PreparedStatement ps, int i) throws SQLException {
						ps.setString(1, updateUsersList.get(i)[1]);
						if(updateUsersList.get(i)[3] !=null)
							ps.setTimestamp(2, Timestamp.valueOf(updateUsersList.get(i)[3])); // Update time stamp
						else
							ps.setNull(2, java.sql.Types.TIMESTAMP);						ps.setString(3, updateUsersList.get(i)[0]);
					}

					@Override
					public int getBatchSize() {
						return updateUsersList.size();
					}
				});
	}

	// Map Object has the following information from ldap_user_history table
	// id, ldap_id, user_name, creation_time_stamp, modification_time_stamp

	public int[] deleteUsers(List<Map<String, Object>> deleteUsersList, String DELETE_SQL) {

		System.out.println(deleteUsersList);

		return this.jdbcTemplate.batchUpdate(DELETE_SQL,
				new BatchPreparedStatementSetter() {

					@Override
					public void setValues(PreparedStatement ps, int i) throws SQLException {

						final String[] userName = {null};

						deleteUsersList.get(i).forEach((key, value) -> {
							if(key.equals("user_name")) {
								userName[0] = (String) value;
							}
						});

						ps.setString(1, userName[0]);
					}

					@Override
					public int getBatchSize() {
						return deleteUsersList.size();
					}
				});
	}


	public int[] deleteUsersRoles(List<Map<String, Object>> deleteUsersRolesList, String DELETE_SQL) {

		System.out.println(deleteUsersRolesList);

		return this.jdbcTemplate.batchUpdate(DELETE_SQL,
				new BatchPreparedStatementSetter() {

					@Override
					public void setValues(PreparedStatement ps, int i) throws SQLException {

						final String[] userName = {null};

						deleteUsersRolesList.get(i).forEach((key, value) -> {
							if(key.equals("user_name")) {
								userName[0] = (String) value;
							}
						});

						<#if CompositeKeyClasses?seq_contains(ClassName)>
						[=IdClass] userid = getUserId(userName[0]);
						<#assign count = 1/>
    					<#list PrimaryKeys as key, value>
						<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "float" || value?lower_case == "boolean" || value?lower_case == "string">
						ps.set[=value]([=count], userid.get[=key?cap_first]());
						<#elseif value?lower_case == "date">
						<#if Fields[key].temporalType?? && Fields[key].temporalType?lower_case == "date">
						ps.setDate([=count], new java.sql.Date(userid.get[=key?cap_first]().getTime()));
						<#else>
						ps.setTimestamp([=count], new java.sql.Timestamp(userid.get[=key?cap_first]().getTime()));
						</#if>
						<#elseif value?lower_case == "java.sql.time">
						ps.setTime([=count], userid.get[=key?cap_first]());
						</#if>
						<#assign count = count +1/>
						</#list>
						<#else>
						<#list PrimaryKeys as key, value>
						<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "float" || value?lower_case == "boolean" || value?lower_case == "string">
						ps.set[=value](1, getUserId(userName[0]));
						<#elseif value?lower_case == "date">
						<#if Fields[key].temporalType?? && Fields[key].temporalType?lower_case == "date">
						ps.setDate(1, new java.sql.Date(getUserId(userName[0]).getTime()));
						<#else>
						ps.setTimestamp(1, new java.sql.Timestamp(getUserId(userName[0]).getTime()));
						</#if>
						<#elseif value?lower_case == "java.sql.time">
						ps.setTime(1, getUserId(userName[0]));
						</#if>
						</#list>
						</#if>
					}

					@Override
					public int getBatchSize() {
						return deleteUsersRolesList.size();
					}
				});
	}

	// Map Object has the following information from ldap_user_history table
	// id, ldap_id, user_name, creation_time_stamp, modification_time_stamp

	public int[] deleteUserHistory(List<Map<String, Object>> deleteUsersList, String DELETE_SQL_USER_HISTORY) {

		System.out.println(deleteUsersList);

		return this.jdbcTemplate.batchUpdate(DELETE_SQL_USER_HISTORY,
				new BatchPreparedStatementSetter() {

					@Override
					public void setValues(PreparedStatement ps, int i) throws SQLException {

						final String[] ldapId = {null};

						deleteUsersList.get(i).forEach((key, value) -> {
							if(key.equals("ldap_id")) {
								ldapId[0] = (String) value;
							}
						});
						
						ps.setString(1, ldapId[0]);
					}

					@Override
					public int getBatchSize() {
						return deleteUsersList.size();
					}
				});
	}


	public Boolean doesTableExistInDb (String tableName) {

		Connection con = null;

		try {
			con = jdbcTemplate.getDataSource().getConnection();

			DatabaseMetaData md = con.getMetaData();
			ResultSet rs = md.getTables(null, null, tableName, null);
			if (rs.next()) {
				//Table exists
				return true;
			}


		} catch (SQLException e) {
			e.printStackTrace();
		}

		return false;
	}

	public List<Map<String, Object>> getAllUserHitoryData() {

		return jdbcTemplate.queryForList("select * from ldap_user_history");
	}

	public List<Map<String, Object>> getAllUserData() {

		return jdbcTemplate.queryForList("select <#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName"><#if authValue.annoColName??>[=authValue.annoColName]<#else>[=authValue.fieldName]</#if></#if></#list><#else>user_name</#if> from <#if UserInput??>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]<#else>f_user</#if>");
	}

	public List<Map<String, Object>> getAllUserGroupData() {

		return jdbcTemplate.queryForList("select * from [=AuthenticationTable?lower_case]role");
	}
	
	<#if CompositeKeyClasses?seq_contains(ClassName)>
	public [=IdClass] getUserId(String userName) {

		String sql = "select <#list PrimaryKeys as key, value><#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName]</#if><#sep>,</#list> from <#if UserInput??>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]<#else>f_user</#if> where <#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName"><#if authValue.annoColName??>[=authValue.annoColName]<#else>[=authValue.fieldName]</#if></#if></#list><#else>user_name</#if> = '" + userName + "'";

		[=IdClass] id = new [=IdClass]();

		try {

			List<Map<String, Object>> userId = jdbcTemplate.queryForList(sql);

			for (Map<String, Object> d : userId) {
			 <#list Fields as key,value>
    		<#if value.isPrimaryKey!false>
    		<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
				id.set[=value.fieldName?cap_first](([=value.fieldType])d.get("<#if value.annoColName??>[=value.annoColName]<#else>[=value.fieldName]</#if>"));
				</#if>
				</#if>
				</#list>
				}
		}

		catch (EmptyResultDataAccessException e) {
			return null;
		}

		return id;

	}
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
  	public [=value.fieldType] getUserId(String userName) {

		String sql = "select id from <#if UserInput??>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]<#else>f_user</#if> where <#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName"><#if authValue.annoColName??>[=authValue.annoColName]<#else>[=authValue.fieldName]</#if></#if></#list><#else>user_name</#if> = ?";

		[=value.fieldType] id;

		try {

			 id = jdbcTemplate.queryForObject(
					sql, new Object[]{userName}, [=value.fieldType].class);
		}

		catch (EmptyResultDataAccessException e) {
			return null;
		}

		return id;

	}
  	</#if>
    </#if>  
    </#list>
    </#if>		

	public Long getRoleId(String roleName) {

		String sql = "select id from role where name = ?";

		return jdbcTemplate.queryForObject(
				sql, new Object[]{roleName}, Long.class);

	}

	<#if CompositeKeyClasses?seq_contains(ClassName)>
  	public List<[=IdClass]> getUserIds(String roleName) {

		Long roleId = getRoleId(roleName);

		List<[=IdClass]> tmpList = new ArrayList<[=IdClass]>();

		String sql = "select <#list PrimaryKeys as key, value>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName]</#if><#sep>,</#list> from [=AuthenticationTable?lower_case]role where role_id = " + roleId;

		List<Map<String, Object>> userIds = jdbcTemplate.queryForList(sql);

		for (Map<String, Object> id : userIds) {
			[=IdClass] [=IdClass?lower_case] = new [=IdClass](); 
			<#list PrimaryKeys as key, value>
			[=IdClass?lower_case].set[=key?cap_first](([=value])id.get("[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName]</#if>"));
			</#list>
			tmpList.add([=IdClass?lower_case]);
		}

		return tmpList;

	}
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
  	public List<[=value.fieldType]> getUserIds(String roleName) {

		Long roleId = getRoleId(roleName);

		List<[=value.fieldType]> tmpList = new ArrayList<[=value.fieldType]>();

		String sql = "select [=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if value.annoColName??>[=value.annoColName]<#else>[=value.fieldName]</#if> from [=AuthenticationTable?lower_case]role where role_id = " + roleId;

		List<Map<String, Object>> userIds = jdbcTemplate.queryForList(sql);

		for (Map<String, Object> id : userIds) {
		
			tmpList.add(([=value.fieldType])id.get("[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if value.annoColName??>[=value.annoColName]<#else>[=value.fieldName]</#if>"));
			
		}

		return tmpList;

	}
  	</#if>
    </#if>  
    </#list>
    </#if>	

	public ArrayList<String> getColumnNames (String tableName) {

    	List<String> columnNames = new ArrayList<>();

		Connection con = null;
		try {
			con = jdbcTemplate.getDataSource().getConnection();


		Statement statement = con.createStatement();
		ResultSet rs = statement.executeQuery("SELECT * FROM " + tableName);

		ResultSetMetaData rsmd = rs.getMetaData();
		int columnCount = rsmd.getColumnCount();

		// The column count starts from 1
		for (int i = 1; i <= columnCount; i++ ) {
			String name = rsmd.getColumnName(i);
			columnNames.add(name);
		}

		} catch (SQLException e) {
			e.printStackTrace();
		}

		return (ArrayList<String>) columnNames;
	}
	
	<#if CompositeKeyClasses?seq_contains(ClassName)>
	public boolean UserRoleExists(String userName, String roleName) {

    	[=IdClass] userId = getUserId(userName);
    	Long roleId = getRoleId(roleName);

    	boolean exists = false;

		List<Map<String, Object>> userroledata = getAllUserGroupData();

		for (Map<String, Object> userrole : userroledata) {

			[=IdClass] uid = new [=IdClass]();
			Long rid = null;

			for (Map.Entry<String, Object> userroleEntry : userrole.entrySet()) {
				<#list Fields as key,value>
    			<#if value.isPrimaryKey!false>
    			<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
  		
				if(userroleEntry.getKey().equals(("[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if value.annoColName??>[=value.annoColName]<#else>[=value.fieldName?uncap_first]</#if>"))) {

					<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean">
					uid.set[=value.fieldName?cap_first]([=value.fieldType?cap_first].valueOf(userroleEntry.getValue().toString()));
					<#elseif value.fieldType?lower_case == "string">
					uid.set[=value.fieldName?cap_first](userroleEntry.getValue().toString());
  					<#elseif value.fieldType?lower_case == "date">
  					uid.set[=value.fieldName?cap_first](SearchUtils.stringToDate(userroleEntry.getValue().toString()));
  					<#elseif value.fieldType?lower_case == "java.sql.time">
  					uid.set[=value.fieldName?cap_first](SearchUtils.stringToTime(userroleEntry.getValue().toString()));
    				</#if>	
				}
				</#if>
				</#if>
				</#list>

				if (userroleEntry.getKey().equals(("role_id"))) {

					rid = Long.valueOf(userroleEntry.getValue().toString());

				}
			}
            if(<#list Fields as key,value>
    		<#if value.isPrimaryKey!false>
    		<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
  			uid.get[=key?cap_first]().equals(userId.get[=key?cap_first]()) <#sep> && </#if></#if></#list> && rid==roleId) {
				exists = true;
				break;

			}

		}

		return exists;
    }

	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
  		
  	public boolean UserRoleExists(String userName, String roleName) {

    	[=value.fieldType] userId = getUserId(userName);
    	Long roleId = getRoleId(roleName);

    	boolean exists = false;

		List<Map<String, Object>> userroledata = getAllUserGroupData();

		for (Map<String, Object> userrole : userroledata) {

			[=value.fieldType] uid = null;
			Long rid = null;

			for (Map.Entry<String, Object> userroleEntry : userrole.entrySet()) {

				if(userroleEntry.getKey().equals(("[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if value.annoColName??>[=value.annoColName]<#else>[=value.fieldName?uncap_first]</#if>"))) {

					<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean">
					uid = [=value.fieldType?cap_first].valueOf(userroleEntry.getValue().toString());
					<#elseif value.fieldType?lower_case == "string">
					uid = valueOf(userroleEntry.getValue().toString());
  					<#elseif value.fieldType?lower_case == "date">
  					uid = SearchUtils.stringToDate(userroleEntry.getValue().toString());
  					<#elseif value.fieldType?lower_case == "java.sql.time">
  					uid = SearchUtils.stringToTime(userroleEntry.getValue().toString());
    				</#if>	
				}

				else if (userroleEntry.getKey().equals(("role_id"))) {

					rid = Long.valueOf(userroleEntry.getValue().toString());

				}
			}

			if((uid==userId) && (rid==roleId)) {

				exists = true;
				break;

			}

		}

		return exists;
    }
  		</#if>
    	</#if>  
    	</#list>
    	</#if>	

	public void insertUserRole(String userName, String roleName) {

		Long roleId = getRoleId(roleName);
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] userId = getUserId(userName);
		<#else>
    	<#list Fields as key,value>
    	<#if value.isPrimaryKey!false>
    	<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
  		[=value.fieldType] userId = getUserId(userName);	
  		</#if>
    	</#if>  
    	</#list>
    	</#if>	

		jdbcTemplate.execute("insert into [=AuthenticationTable?lower_case]role (<#list PrimaryKeys as key, value>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName]</#if><#sep>,</#list>, role_id,versiono) VALUES (" + <#if CompositeKeyClasses?seq_contains(ClassName)><#list PrimaryKeys as key, value><#if value=="String" || value=="Date" || value=="java.sql.Time">"'" + userId.get[=key?cap_first]() + "'" <#else>userId.get[=key?cap_first]()</#if><#sep> + "," + </#list><#else><#list PrimaryKeys as key, value>userId</#list></#if>+ "," + roleId + ",0)");

	}

   	<#if CompositeKeyClasses?seq_contains(ClassName)>
	public List<[=IdClass]> getRemainingDBUserIds(List<[=IdClass]> dbUsersInRole, List<[=IdClass]> ldapUsersInRole) {

		boolean exists = false;
		List<[=IdClass]> remaining = new ArrayList<>();

		for ([=IdClass] db: dbUsersInRole) {
			for ([=IdClass] ldap: ldapUsersInRole) {
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
  	public List<[=value.fieldType]> getRemainingDBUserIds(List<[=value.fieldType]> dbUsersInRole, List<[=value.fieldType]> ldapUsersInRole) {

		boolean exists = false;
		List<[=value.fieldType]> remaining = new ArrayList<>();

		for ([=value.fieldType] db: dbUsersInRole) {
			for ([=value.fieldType] ldap: ldapUsersInRole) {
  	</#if>
    </#if>  
    </#list>
    </#if>			
				if(db == ldap) {
					exists=true;
				}

			}

			if(!exists) {
				remaining.add(db);
			}

			exists = false;

		}

    	return remaining;
	}

	<#if CompositeKeyClasses?seq_contains(ClassName)>
	public List<[=IdClass]> getRemainingLDAPUserIds(List<[=IdClass]> dbUsersInRole, List<[=IdClass]> ldapUsersInRole) {

		boolean exists = false;
		List<[=IdClass]> remaining = new ArrayList<>();

		for ([=IdClass] ldap: ldapUsersInRole) {
			for ([=IdClass] db: dbUsersInRole) {
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date">
  	public List<[=value.fieldType]> getRemainingLDAPUserIds(List<[=value.fieldType]> dbUsersInRole, List<[=value.fieldType]> ldapUsersInRole) {

		boolean exists = false;
		List<[=value.fieldType]> remaining = new ArrayList<>();

		for ([=value.fieldType] ldap: ldapUsersInRole) {
			for ([=value.fieldType] db: dbUsersInRole) {
  	</#if>
    </#if>  
    </#list>
    </#if>
    			if(ldap == db) {
					exists=true;
				}
			}

			if(!exists) {
				remaining.add(ldap);
			}
			exists = false;
		}

		return remaining;
	}

	<#if CompositeKeyClasses?seq_contains(ClassName)>
	public void insertUserRole([=IdClass] remainingLDAPUser, Long roleId) {

    	String query = "INSERT into [=AuthenticationTable?lower_case]role " + "(<#list PrimaryKeys as key, value>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName]</#if><#sep>,</#list>, role_id,versiono) VALUES (" + <#list PrimaryKeys as key, value><#if value=="String" || value=="Date" || value=="java.sql.Time"> "'" + remainingLDAPUser.get[=key?cap_first]() + "'" <#else>remainingLDAPUser.get[=key?cap_first]()</#if><#sep>+ "," +</#list> + "," + roleId + ",0)";
		jdbcTemplate.execute(query);
	}

	public void deleteUserRole([=IdClass] remainingDBUser, Long roleId) {

    	String query = "DELETE from [=AuthenticationTable?lower_case]role where <#list PrimaryKeys as key, value>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName]</#if><#if value=="String" || value=="Date" || value=="java.sql.Time"> = '" + remainingDBUser.get[=key?cap_first]() + "' "<#else> = " + remainingDBUser.get[=key?cap_first]()</#if> <#sep> + " and " + "</#list> + "and role_id = " + roleId;
    	jdbcTemplate.execute(query);
	}
	
	<#else>
    <#list Fields as key,value>
    <#if value.isPrimaryKey!false>
    <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "java.sql.time" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date">
  	public void insertUserRole([=value.fieldType] remainingLDAPUser, Long roleId) {

    	String query = "INSERT into [=AuthenticationTable?lower_case]role " + "(<#list PrimaryKeys as key, value>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName]</#if><#sep>,</#list>, role_id,versiono) VALUES (<#list PrimaryKeys as key, value><#if value == "String" || value=="Date" || value=="java.sql.Time">'"+ remainingLDAPUser + "'<#else> "+ remainingLDAPUser + " </#if></#list>," + roleId + ",0)";
		jdbcTemplate.execute(query);
	}

	public void deleteUserRole([=value.fieldType] remainingDBUser, Long roleId) {

    	String query = "DELETE from [=AuthenticationTable?lower_case]role" + " where <#list PrimaryKeys as key, value>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName]<#else>[=Fields[key].fieldName] </#if><#if value=="String" || value=="Date" || value=="java.sql.Time"> = '" + remainingDBUser + "'<#else> = " + remainingDBUser + "</#if></#list> and role_id = " + roleId;
    	jdbcTemplate.execute(query);
	}
	
  	</#if>
    </#if>  
    </#list>
    </#if>
}
