package [=PackageName];

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;

import [=PackageName].info.LDAPInput;
import [=PackageName].repository.GroupDAO;
import [=PackageName].repository.UserDAO;
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=BasePackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable)>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
import [=BasePackageName].commons.search.SearchUtils;

public class LdapAppStartupRunner {

	@Autowired
	UserDAO userDAO;

	@Autowired
	GroupDAO groupDAO;

	@Autowired
	LDAPUtilityRunner lUtility;

	@Autowired
	private Environment env;


	public void run() throws Exception {

		String userTable = env.getProperty("fastCode.usertable.name").toString();
		if(userTable == null) {
			userTable = "f_user";
		}
		
		Map<String, String> mappingResults = null;
		List<String> fcMandatoryFields = new ArrayList<String>();
		// Ask for customer's User Table Mapping to the required fields of fastCode User Table
		fcMandatoryFields.add("userName");

		LDAPInput ldapInput = new LDAPInput();
		
//		ldapInput.setUrl("ldap://localhost:10389");
		//		ldapInput.setUserId("uid=admin,ou=system");
		//		ldapInput.setPassword("secret");
		//		ldapInput.setUserSearchBase("ou=people,dc=nfinityllc,dc=com");
		//		ldapInput.setUserSearchFilter("(objectClass=*)");
		//		ldapInput.setGroupSearchBase("ou=groups,dc=nfinityllc,dc=com");
		//		ldapInput.setGroupSearchFilter("(&(objectClass=*)(cn=*))");

		ldapInput.setUrl(env.getProperty("fastCode.ldap.contextsourceurl").toString());
		ldapInput.setUserId(env.getProperty("fastCode.ldap.manager.dn").toString());
		ldapInput.setPassword(env.getProperty("fastCode.ldap.manager.password").toString());

		ldapInput.setUserSearchBase(env.getProperty("fastCode.ldap.usersearchbase").toString());
		ldapInput.setUserSearchFilter(env.getProperty("fastCode.ldap.usersearchfilter").toString());
		Boolean userOnly = Boolean.parseBoolean(env.getProperty("fastCode.ldap.useronly").toString());
		if(!userOnly) {
			ldapInput.setGroupSearchBase(env.getProperty("fastCode.ldap.groupsearchbase").toString());
			ldapInput.setGroupSearchFilter(env.getProperty("fastCode.ldap.groupsearchfilter").toString());
		}
		
		String logonName = env.getProperty("fastCode.ldap.logon.name").toString();

		
		//	ldapInput.setAuthenticationTable(env.getProperty("spring.jpa.properties.hibernate.default_schema")+ "." +userTable);
		// Key - fcMandatoryFields, Value - Customer's User table column names
		//	mappingResults = displayAuthFieldsAndGetMapping(fcMandatoryFields, userTable);


		mappingResults = new HashMap<String, String>();

		//key and value will be the same after the for statement below
		for (String mandField : fcMandatoryFields) {
		<#if AuthenticationFields??>
		<#list AuthenticationFields as authKey,authValue>
	    <#if authKey== "UserName">
	    mappingResults.put(mandField, <#if authValue.annoColName??>"[=authValue.annoColName]"<#else>"[=authValue.fieldName]"</#if>);
		</#if>
		</#list>
		<#else>
		 mappingResults.put(mandField, "user_name");
		</#if>	
		}
		// fastCode by default uses the name "user" for it's user tableou=groups,dc=nfinityllc,dc=com
		ldapInput.setAuthenticationTable(userTable);

		if(userOnly !=null) {

			// Storing only user information in LDAP (OR) user & group information in LDAP in the application database schema
			// We will need to store "user" information in the application database under these two scenarios

			// First, get all the users in the User History table in the database
			// We have history tables for User and Group that will track help us understand which
			// user and group records have changed in LDAP since the last LDAP Import run

			List<Map<String, Object>> rows = userDAO.getAllUserHitoryData();

			// One element of the list for each row of data
			// The Map (inside the list) contains key-value pairs - each key-value is the column name and column data

			// Get the list of all LDAP users
			List<String[]> userList = lUtility.loadLDAPUsersOrGroups("users", ldapInput, logonName);

			// 			Format of each user String[] array - {ldapId, userName, created, lastUpdated};

			// Get the list of users from ldap who don't exist in the user history table
			// If the user doesn't exist, we need to add the user to the User Table and User History Table

			List<String[]> exclusiveldapUsers = null;

			if(userList!=null && rows !=null) {
				exclusiveldapUsers = getExclusiveldapUsersOrGroups(userList, rows);
			}
			if((exclusiveldapUsers !=null) && (exclusiveldapUsers.size()!=0)) {

				// Insert into user table in database

				String INSERT_SQL_USER  = "INSERT INTO " + ldapInput.getAuthenticationTable() +  " (" + mappingResults.get("userName") + ",versiono) VALUES (?,0)";
				System.out.print(INSERT_SQL_USER);
				userDAO.addUsers(exclusiveldapUsers, INSERT_SQL_USER);

				String INSERT_SQL_USER_HISTORY  = "INSERT INTO ldap_user_history (ldap_id, user_name, modification_time_stamp) VALUES (?,?,?)";
				userDAO.addUserHistory(exclusiveldapUsers, INSERT_SQL_USER_HISTORY);

			}

			// If he exists, we need to check the last update timestamp.  If the timestamps are different, we need to update the
			// user in the User table and the User History table. If timestamps are the same, don't do anything

			List<String[]> updatableUsers = getUpdatableldapUsersOrGroups(userList, rows, true);

			if(updatableUsers.size()!=0) {

				String UPDATE_SQL_USER = "UPDATE " + ldapInput.getAuthenticationTable() + " set " + mappingResults.get("userName") + " where " + mappingResults.get("userName") + "= ?";
				String UPDATE_SQL_USER_HISTORY = "UPDATE ldap_user_history set " + "user_name=?" + "," + "modification_time_stamp= ? where ldap_id = ?";

				userDAO.updateUsers(updatableUsers, UPDATE_SQL_USER);
				userDAO.updateUserHistory(updatableUsers, UPDATE_SQL_USER_HISTORY);

			}

			// Once we are done with the above, we need to do it in the reverse direction to check whether every user in the User History
			// table exists in our resultset from ldap Provider. If a user in the History table does not exist in the result set, we need to delete
			// the user from the User table and the User History table

			List<Map<String, Object>> exclusiveDBUsers = getExclusiveDBUsersOrGroups(rows, userList);

			if(exclusiveDBUsers.size()!=0) {

				String DELETE_SQL_USERROLE = "DELETE from [=AuthenticationTable?lower_case]role where <#list PrimaryKeys as key, value>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if Fields[key].annoColName??>[=Fields[key].annoColName] = ?<#else>[=Fields[key].fieldName] = ?</#if><#sep> AND </#list>";
				userDAO.deleteUsersRoles(exclusiveDBUsers, DELETE_SQL_USERROLE);

				String DELETE_SQL_USER = "DELETE from " + ldapInput.getAuthenticationTable() + " where " + mappingResults.get("userName") + "= ?";
				String DELETE_SQL_USER_HISTORY = "DELETE from ldap_user_history where ldap_id = ?";

				userDAO.deleteUsers(exclusiveDBUsers, DELETE_SQL_USER);
				userDAO.deleteUserHistory(exclusiveDBUsers, DELETE_SQL_USER_HISTORY);

			}

		}

		if(userOnly !=null && !userOnly)

		{
			// Import Groups

			// First get all the users in the User History table in the database
			List<Map<String, Object>> rows = groupDAO.getAllGroupHistoryData();

			// One element of the list for each row of data
			// The Map (inside the list) contains key-value pairs - each key-value is the column name and column data

			List<String[]> groupList = lUtility.loadLDAPUsersOrGroups("groups", ldapInput, logonName);

			// Get the list of groups from ldap Provider who don't exist in the group history table
			// If the group doesn't exist, we need to add the group to the Group Table and Group History Table

			List<String[]> exclusiveldapGroups = getExclusiveldapUsersOrGroups(groupList, rows);

			if(exclusiveldapGroups.size()!=0) {

				// Insert into Role table (name) where User.user_name = exclusiveldapUsers[4]

				String INSERT_SQL_GROUP  = "INSERT INTO role (name, display_name,versiono) VALUES (?,?,0)";
				groupDAO.addGroups(exclusiveldapGroups, INSERT_SQL_GROUP);


				String INSERT_SQL_GROUP_HISTORY  = "INSERT INTO ldap_role_history (ldap_id, name, modification_time_stamp) VALUES (?,?,?)";
				groupDAO.addGroupHistory(exclusiveldapGroups, INSERT_SQL_GROUP_HISTORY);

			}

			// If he exists, we need to check the last update timestamp.  If the timestamps are different, we need to update the
			// group in the Group table and the Group History table. If timestamps are the same, don't do anything

			List<String[]> updatableGroups = getUpdatableldapUsersOrGroups(groupList, rows, false);

			if(updatableGroups.size() !=0) {

				// First check if the Group membership has changed. If so, update the userrole table.

				for (String[] group : updatableGroups) {

					<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
					List<[=IdClass]> dbUsersInRole = userDAO.getUserIds(group[0]);
					List<[=IdClass]> ldapUsersInRole = lUtility.getAllLDAPUsersInGroup(ldapInput, group[0]);

					List<[=IdClass]> remainingDBUsers = userDAO.getRemainingDBUserIds(dbUsersInRole,ldapUsersInRole );
					List<[=IdClass]> remainingLDAPUsers = userDAO.getRemainingLDAPUserIds(dbUsersInRole,ldapUsersInRole );
					
					// Delete from userrole table
					for ([=IdClass] remainingDBUser : remainingDBUsers) {
						userDAO.deleteUserRole(remainingDBUser, groupDAO.getRoleId(group[0]));

					}
					// Add to userrole table

					for ([=IdClass] remainingLDAPUser : remainingLDAPUsers) {
						userDAO.insertUserRole(remainingLDAPUser, groupDAO.getRoleId(group[0]));

					}

					<#else>
    				<#list Fields as key,value>
    				<#if value.isPrimaryKey!false>
    				<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
    				List<[=value.fieldType]> dbUsersInRole = userDAO.getUserIds(group[0]);
    				List<[=value.fieldType]> ldapUsersInRole = lUtility.getAllLDAPUsersInGroup(ldapInput, group[0]);

					List<[=value.fieldType]> remainingDBUsers = userDAO.getRemainingDBUserIds(dbUsersInRole,ldapUsersInRole );
					List<[=value.fieldType]> remainingLDAPUsers = userDAO.getRemainingLDAPUserIds(dbUsersInRole,ldapUsersInRole );
					
					// Delete from [=AuthenticationTable?lower_case]role table
					for ([=value.fieldType] remainingDBUser : remainingDBUsers) {
						userDAO.deleteUserRole(remainingDBUser, groupDAO.getRoleId(group[0]));

					}
					// Add to userrole table

					for ([=value.fieldType] remainingLDAPUser : remainingLDAPUsers) {
						userDAO.insertUserRole(remainingLDAPUser, groupDAO.getRoleId(group[0]));

					}
    				</#if>
    				</#if>  
    				</#list>
    				</#if>
				}

				String UPDATE_SQL_GROUP = "UPDATE role set name = ? where name = ?";
				String UPDATE_SQL_GROUP_HISTORY = "UPDATE ldap_role_history set name=?, modification_time_stamp= ? where ldap_id = ?";

				groupDAO.updateGroups(updatableGroups, UPDATE_SQL_GROUP);
				groupDAO.updateGroupHistory(updatableGroups, UPDATE_SQL_GROUP_HISTORY);

			}

			// Once we are done with the above, we need to do it in the reverse direction to check whether every user in the User History
			// table exists in our result set from ldap Provider. If a user in the History table does not exist in the result set, we need to delete
			// the user from the User table and the User History table

			List<Map<String, Object>> exclusiveDBGroups = getExclusiveDBUsersOrGroups(rows, groupList);

			if(exclusiveDBGroups.size()!=0) {

				String DELETE_SQL_ROLEUSER = "DELETE from [=AuthenticationTable?lower_case]role where role_id = ?";
				groupDAO.deleteRolesUsers(exclusiveDBGroups, DELETE_SQL_ROLEUSER);

				String DELETE_SQL_GROUP = "DELETE from role where name = ?";
				String DELETE_SQL_GROUP_HISTORY = "DELETE from ldap_role_history where ldap_id = ?";

				groupDAO.deleteGroups(exclusiveDBGroups, DELETE_SQL_GROUP);
				groupDAO.deleteGroupHistory(exclusiveDBGroups, DELETE_SQL_GROUP_HISTORY);

			}

		}
		
		// Now add/update/delete user-role table

		List<Map<String, Object>> users = userDAO.getAllUserData();
		List<Map<String, Object>> groups = groupDAO.getAllGroupData();

		for (Map<String, Object> user : users) {

			for (Map<String, Object> group : groups) {

				for (Map.Entry<String, Object> userEntry : user.entrySet()) {
					for (Map.Entry<String, Object> groupEntry : group.entrySet()) {
						if(userEntry.getKey().equals(mappingResults.get("userName")) && groupEntry.getKey().equals("name")) {

							if(lUtility.isUserInGroup(userEntry.getValue().toString(), groupEntry.getValue().toString(), ldapInput, logonName)) {

							// User is in the group. Now check whether the User-Role table already has this entry
                                if(!userDAO.UserRoleExists(userEntry.getValue().toString(), groupEntry.getValue().toString())) {
                                    // User-Role does not exist in the userrole Table

                                    userDAO.insertUserRole(userEntry.getValue().toString(), groupEntry.getValue().toString());
                                }
							}

						}

					}
				}

			}

		}

	}


	public List<String[]> getExclusiveldapUsersOrGroups(List<String[]> userOrGroupList, List<Map<String, Object>> rows)
	{
		List<String[]> resultList = new ArrayList<String[]>();

		Boolean exclusiveElement = true;

		for (String[] ldapUserOrGroup : userOrGroupList) {

			outer:
				for (Map<String, Object> map : rows) {

					for (Map.Entry<String, Object> entry : map.entrySet()) {
						if (entry.getKey().equals("ldap_id")) {
							if (ldapUserOrGroup[0].equals(entry.getValue())) {
								exclusiveElement = false;
								break outer;
							}
						}
					}
				}

		// The "break outer" statement gets us here

		if(exclusiveElement) {
			resultList.add(ldapUserOrGroup);
		}
		else {
			exclusiveElement = true;
		}
		}
		return resultList;
	}

	public List<String[]> getUpdatableldapUsersOrGroups(List<String[]> userOrGroupList, List<Map<String, Object>> rows, Boolean isUsers)
	{
		List<String[]> resultList = new ArrayList<String[]>();
		int userNameOrGroupNameIndex = isUsers ? 2 : 3;
		String name = isUsers ? <#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName"><#if authValue.annoColName??>"[=authValue.annoColName]"<#else>"[=authValue.fieldName]"</#if></#if></#list><#else>"user_name"</#if>	 : "name";

		for (String[] ldapUserOrGroup : userOrGroupList) {

			List<String> as = new ArrayList<String>(Arrays.asList(ldapUserOrGroup));

			System.out.println(as);

			for (Map<String, Object> row : rows) {

				//            	System.out.println(row.get("ldap_id"));
				//            	System.out.println(ldapUserOrGroup[0]);

				if ((row.get("ldap_id")).equals(ldapUserOrGroup[0])) {
					// Check the modification_time_stamp now
					Timestamp ts1 =null;
					if(ldapUserOrGroup[userNameOrGroupNameIndex] !=null) {
					ts1= Timestamp.valueOf(ldapUserOrGroup[userNameOrGroupNameIndex]);
					}
					Timestamp ts2 = (Timestamp) row.get("modification_time_stamp");
					boolean update = false;

					if(ts1 !=null && ts2 == null)
						update=true;

					if(userNameOrGroupNameIndex==3 && ldapUserOrGroup[userNameOrGroupNameIndex] !=null) {

						if (update || (ts1.after(ts2))) {
							as = new ArrayList<String>(Arrays.asList(ldapUserOrGroup));
							as.add((String) row.get(name));
							resultList.add(as.toArray(new String[as.size()]));
							break;

						}
					}
				}
			}
		}

		return resultList;
	}

	public List<Map<String, Object>> getExclusiveDBUsersOrGroups(List<Map<String, Object>> rows, List<String[]> userOrGroupList)
	{
		List<Map<String, Object>> resultList = new ArrayList<Map<String, Object>>();

		Boolean exclusiveElement = true;

		for (Map<String, Object> map : rows) {

			outer:
				for (Map.Entry<String, Object> entry : map.entrySet()) {

					if (entry.getKey().equals("ldap_id")) {
						for (String[] ldapUserOrGroup : userOrGroupList) {
							if (ldapUserOrGroup[0].equals(entry.getValue())) {
								exclusiveElement = false;
								break outer;
							}
						}
					}
				}

		// The "break outer" statement gets us here

		if(exclusiveElement) {
			resultList.add(map);
		}
		else {
			exclusiveElement = true;
		}
		}
		return resultList;
	}

}
