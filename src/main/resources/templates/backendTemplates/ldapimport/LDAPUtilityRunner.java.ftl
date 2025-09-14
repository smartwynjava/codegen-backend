package [=PackageName];

import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;
import java.util.Properties;
import javax.naming.Context;
import javax.naming.NamingEnumeration;
import javax.naming.NamingException;
import javax.naming.directory.Attribute;
import javax.naming.directory.Attributes;
import javax.naming.directory.DirContext;
import javax.naming.directory.InitialDirContext;
import javax.naming.directory.SearchControls;
import javax.naming.directory.SearchResult;

import [=PackageName].repository.UserDAO;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import [=PackageName].info.LDAPInput;
import [=BasePackageName].commons.search.SearchUtils;
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=BasePackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable)>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>

@Component
public class LDAPUtilityRunner {

    @Autowired
    private UserDAO userDAO;

	private static final String LDAP_DATE_FORMAT = "yyyyMMddHHmmss";

	public List<String[]> loadLDAPUsersOrGroups(String type, LDAPInput ldapInput, String logonName) {
		String[] returnInputAttributes = new String[] {logonName, "createTimestamp", "modifyTimestamp"};

		Properties properties = new Properties();
		properties.put(Context.INITIAL_CONTEXT_FACTORY, "com.sun.jndi.ldap.LdapCtxFactory");
		properties.put(Context.PROVIDER_URL, ldapInput.getUrl());
		properties.put(Context.SECURITY_AUTHENTICATION, "simple");
		properties.put(Context.SECURITY_PRINCIPAL, ldapInput.getUserId()); 
		properties.put(Context.SECURITY_CREDENTIALS, ldapInput.getPassword());

		if ("users".equalsIgnoreCase(type)) {
			return getAllLDAPUsers(properties, ldapInput.getUserSearchBase(),  ldapInput.getUserSearchFilter(), returnInputAttributes, logonName);
		}

		else if ("groups".equalsIgnoreCase(type))
        {
            return getAllLDAPGroups(properties, ldapInput.getGroupSearchBase(), ldapInput.getGroupSearchFilter(), new String[] {"cn", "createTimestamp", "modifyTimestamp"});
		}
		return null;
	}

	private List<String[]> getAllLDAPUsers(Properties properties, String searchBase, String searchFilter, String[] returnAttributes, String logonName) {
        List<String[]> usersInfoList = new ArrayList<>();
        Timestamp creationDate = null, modificationDate = null;
        try {
            DirContext context = new InitialDirContext(properties);
            SearchControls searchCtrls = new SearchControls();
            searchCtrls.setReturningAttributes(returnAttributes);
            searchCtrls.setSearchScope(SearchControls.SUBTREE_SCOPE);

            NamingEnumeration<SearchResult> result = context.search(searchBase, searchFilter, searchCtrls);
            if (result != null) {
                while (result.hasMore()) {
                    SearchResult rslt = result.next();
                    Attributes attrs = rslt.getAttributes();
                    if (attrs != null && attrs.get(logonName) != null) {
                        // Check that all the attributes are present and that they have data
                        // Add a record to the userInfoList only if the attributes exist and are not null

                        if(((attrs.get("createTimestamp")!=null)))
                        {
                            String logonNameValue = attrs.get(logonName).toString().split(":")[1].trim();
                            creationDate = Utils.getDateFromLDAP(attrs.get("createTimestamp").toString().split(":")[1].split("\\.")[0].trim(), LDAP_DATE_FORMAT);


                            if (attrs.get("modifyTimestamp") != null) {
                                modificationDate = Utils.getDateFromLDAP(attrs.get("modifyTimestamp").toString().split(":")[1].split("\\.")[0].trim(), LDAP_DATE_FORMAT);
                                String[] values = {logonNameValue, logonNameValue, creationDate.toString(), modificationDate.toString()};
                                usersInfoList.add(values);

                            }

                            else
                            {
                                String[] values = {logonNameValue, logonNameValue, creationDate.toString(), null};
                                usersInfoList.add(values);
                            }

                        }
                    }
                } 
                context.close(); 
            }
        } catch (NamingException ne) {
            System.out.println("Problem searching directory: " + ne);
        }
        return usersInfoList;
    } 
     
    private List<String[]> getAllLDAPGroups(Properties properties, String searchBase, String searchFilter, String[] returnAttributes) {

	    List<String[]> rolesInfoList =  new ArrayList<>();
        Timestamp creationDate = null, modificationDate = null;
        try { 
            DirContext context = new InitialDirContext(properties); 
            SearchControls searchCtrls = new SearchControls(); 
            searchCtrls.setReturningAttributes(returnAttributes); 
            searchCtrls.setSearchScope(SearchControls.SUBTREE_SCOPE); 
             
            NamingEnumeration<SearchResult> result = context.search(searchBase, searchFilter, searchCtrls); 
            if (result != null) { 

                while (result.hasMore()) {
                    SearchResult rslt = (SearchResult) result.next();
                    Attributes attrs = rslt.getAttributes();

                    if (attrs != null && attrs.get("cn") != null) {
                        // Check that all the attributes are present and that they have data
                        // Add a record to the userInfoList only if the attributes exist and are not null

                        if((attrs.get("createTimestamp")!=null))
                        {
                            Attribute cnAttribute = attrs.get("cn");
                            String roleName = cnAttribute.toString().split(":")[1].trim();
                            creationDate = Utils.getDateFromLDAP(attrs.get("createTimestamp").toString().split(":")[1].split("\\.")[0], LDAP_DATE_FORMAT);
                            if (attrs.get("modifyTimestamp") != null) {
                                modificationDate = Utils.getDateFromLDAP(attrs.get("modifyTimestamp").toString().split(":")[1].split("\\.")[0], LDAP_DATE_FORMAT);
                                String[] results = {roleName, roleName, creationDate.toString(), modificationDate.toString()};
                                rolesInfoList.add(results);
                            }

                            else {

                                String[] results = {roleName, roleName, creationDate.toString(), null};
                                rolesInfoList.add(results);
                            }

                        }
                    }
                }
                context.close(); 
            }
        } catch (NamingException ne) { 
            System.out.println("Problem searching directory: " + ne);    
        }
        return rolesInfoList; 
    }


    public boolean isUserInGroup(String username, String group, LDAPInput ldapInput, String logonName) {
        boolean userInGroup = false;

        Properties properties = new Properties();
        properties.put(Context.INITIAL_CONTEXT_FACTORY, "com.sun.jndi.ldap.LdapCtxFactory");
        properties.put(Context.PROVIDER_URL, ldapInput.getUrl());
        properties.put(Context.SECURITY_AUTHENTICATION, "simple");
        properties.put(Context.SECURITY_PRINCIPAL, ldapInput.getUserId());
        properties.put(Context.SECURITY_CREDENTIALS, ldapInput.getPassword());

        String searchBase = "cn=" + group + "," + "ou=groups,dc=nfinityllc,dc=com";
        String searchFilter = "(&(objectclass=groupOfNames)(member=uid=" + username + ",ou=people,dc=nfinityllc,dc=com" + "))";

        try {
            DirContext context = new InitialDirContext(properties);
            SearchControls searchCtrls = new SearchControls();
            searchCtrls.setSearchScope(SearchControls.SUBTREE_SCOPE);

            NamingEnumeration<SearchResult> result = context.search(searchBase, searchFilter, searchCtrls);
            if (result != null) {

                while (result.hasMore()) {

                    try {
                        SearchResult rslt = (SearchResult) result.next();
                    }

                    catch (NamingException e) {
                        break;
                    }

                    //A result was found, therefore the user is in the group
                    userInGroup = true;
                }
            }
        } catch (NamingException ne) {
            System.out.println("Problem searching directory: " + ne);
        }

        return userInGroup;
    }

	 <#if CompositeKeyClasses?seq_contains(ClassName)>
	 public List<[=IdClass]> getAllLDAPUsersInGroup(LDAPInput ldapInput, String roleName) {

		<#else>
    	<#list Fields as key,value>
    	<#if value.isPrimaryKey!false>
    	<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
 
    public List<Long> getAllLDAPUsersInGroup(LDAPInput ldapInput, String roleName) {
</#if>
</#if>
</#list>
</#if>
        List<String> usersInfoList =  new ArrayList<>();

        Properties properties = new Properties();
        properties.put(Context.INITIAL_CONTEXT_FACTORY, "com.sun.jndi.ldap.LdapCtxFactory");
        properties.put(Context.PROVIDER_URL, ldapInput.getUrl());
        properties.put(Context.SECURITY_AUTHENTICATION, "simple");
        properties.put(Context.SECURITY_PRINCIPAL, ldapInput.getUserId());
        properties.put(Context.SECURITY_CREDENTIALS, ldapInput.getPassword());

        String searchBase = "cn=" + roleName + ",ou=groups,dc=nfinityllc, dc=com";
        String searchFilter = "(objectClass=*)";

        String[] returnAttributes = {"member"};

        try {
            DirContext context = new InitialDirContext(properties);
            SearchControls searchCtrls = new SearchControls();
            searchCtrls.setReturningAttributes(returnAttributes);
            searchCtrls.setSearchScope(SearchControls.SUBTREE_SCOPE);

            NamingEnumeration<SearchResult> result = context.search(searchBase, searchFilter, searchCtrls);
            if (result != null) {

                while (result.hasMore()) {
                    SearchResult rslt = (SearchResult) result.next();
                    Attributes attrs = rslt.getAttributes();

                    if (attrs != null && attrs.get("member") != null) {
                        // Check that all the attributes are present and that they have data
                        // Add a record to the userInfoList only if the attributes exist and are not null

                            Attribute memberAttribute = attrs.get("member");

                        NamingEnumeration e = memberAttribute.getAll();

                        String uid;
                        String results;

                        while(e.hasMore())
                        {
                            String value = e.next().toString();
                            System.out.println("Value: " + value);
                            uid = value.split(",")[0].trim();
                            results = uid.split("=")[1].trim();
                            usersInfoList.add(results);
                        }

                    }
                }
                context.close();
            }
        } catch (NamingException ne) {
            System.out.println("Problem searching directory: " + ne);
        }

        return getUsers(usersInfoList);
    }
        
   <#if CompositeKeyClasses?seq_contains(ClassName)>
	List<[=IdClass]> getUsers(List<String> users) {

	    List<[=IdClass]> tmpList = new ArrayList<>();

        for (String user : users) {

            if(userDAO.getUserId(user) !=null)
            tmpList.add(userDAO.getUserId(user));
        }

        return tmpList;
    }	
		<#else>
    	<#list Fields as key,value>
    	<#if value.isPrimaryKey!false>
    	<#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "float" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "string" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "java.sql.time">
   	List<[=value.fieldType]> getUsers(List<String> users) {

	    List<[=value.fieldType]> tmpList = new ArrayList<>();

        for (String user : users) {
            if(userDAO.getUserId(user) !=null)
            tmpList.add(userDAO.getUserId(user));
        }

        return tmpList;
    }	
  		</#if>
    	</#if>  
    	</#list>
    	</#if>	

}
