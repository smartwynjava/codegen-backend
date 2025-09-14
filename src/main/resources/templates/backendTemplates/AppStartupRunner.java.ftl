                                                                                              package [=PackageName];

import [=PackageName].domain.core.authorization.role.RoleEntity;
import [=PackageName].domain.core.authorization.role.IRoleRepository;
import [=PackageName].domain.core.authorization.permission.PermissionEntity;
import [=PackageName].domain.core.authorization.permission.IPermissionRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]roleEntity;
import [=PackageName].domain.core.authorization.rolepermission.IRolepermissionRepository;
import [=PackageName].domain.core.authorization.rolepermission.RolepermissionEntity;
<#if ProcessManagement>
import [=PackageName].application.processmanagement.ActIdUserMapper;
import [=PackageName].application.processmanagement.FlowableIdentityService;
import [=PackageName].domain.processmanagement.users.ActIdUserEntity;
</#if>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Repository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Entity;
<#if (AuthenticationType == "database" || UserOnly)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference.[=AuthenticationTable]preferenceEntity;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference.I[=AuthenticationTable]preferenceRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepository;
</#if>
import [=PackageName].commons.logging.LoggingHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
<#if AuthenticationType == "database">
import org.springframework.security.crypto.password.PasswordEncoder;
</#if>
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
@Profile("bootstrap")
public class AppStartupRunner implements ApplicationRunner {

 	<#if ProcessManagement>
 	@Autowired
    private FlowableIdentityService idmIdentityService;
 
    @Autowired
    private ActIdUserMapper actIdUserMapper;
 	</#if>
	
	@Autowired
	private Environment environment;
	 
    @Autowired
    @Qualifier("permissionRepository")
    private IPermissionRepository permissionRepository;
    
    @Autowired
    @Qualifier("roleRepository")
    private IRoleRepository roleRepository;

<#if (AuthenticationType == "database" || UserOnly)> 
    @Autowired
	private I[=AuthenticationTable]preferenceRepository _[=AuthenticationTable?uncap_first]preferenceRepository;
	
    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]Repository")
    private I[=AuthenticationTable]Repository userRepository;
    
    @Autowired
     @Qualifier("[=AuthenticationTable?uncap_first]roleRepository")
    private I[=AuthenticationTable]roleRepository userroleRepository;
    
</#if>    
	@Autowired
	 @Qualifier("rolepermissionRepository")
    private IRolepermissionRepository rolepermissionRepository;
    
    @Autowired
    private LoggingHelper loggingHelper;
 <#if AuthenticationType == "database">
 
    @Autowired
    private PasswordEncoder pEncoder;
</#if>    

    @Override
    public void run(ApplicationArguments args) {
    
    <#if ProcessManagement>
    	idmIdentityService.deleteAllUsersGroupsPrivileges();
 	</#if>
    
     System.out.println("*****************Creating Default Users/Roles/Permissions *************************");

        // Create permissions for default entities

        loggingHelper.getLogger().info("Creating the data in the database");

        // Create roles

        RoleEntity role = new RoleEntity();
        role.setName("ROLE_Admin");
        role.setDisplayName("Admin");
        role = roleRepository.save(role);
        <#if AuthenticationType == "database" || UserOnly>
        addDefaultUser(role);
        <#if ProcessManagement>
        idmIdentityService.createGroup("ROLE_Admin");
	    </#if>
        </#if>
        
       
        
		List<String> entityList = new ArrayList<String>();
       <#if AuthenticationType != "none" && ReportingModule>
        entityList.add("reportdashboard");
         entityList.add("report");
          entityList.add("dashboard");
          </#if>
     
        <#if Email>
        entityList.add("email");
        entityList.add("emailVariable");
        </#if>
         <#if Scheduler>
        entityList.add("jobDetails");
        entityList.add("triggerDetails");
        </#if>

        <#list EntitiesList as entityKey>
		entityList.add("[=entityKey?lower_case]");
		</#list>
		
		for(String entity: entityList) {
			<#if (AuthenticationType == "database" || UserOnly) && !UserInput??>
			if(!environment.getProperty("fastCode.auth.method").equals("database") && entity.equals("user"))
        	<#elseif (AuthenticationType == "database" || UserOnly) && UserInput??>
        	if(!environment.getProperty("fastCode.auth.method").equals("database") && entity.equals("[=AuthenticationTable?lower_case]"))
        	<#elseif (AuthenticationType != "database" && !UserOnly) && UserInput??>
        	if(!environment.getProperty("fastCode.auth.method").equals("database") && (entity.equals("role") || entity.equals("[=AuthenticationTable?lower_case]")))
        	<#else>
        	if(!environment.getProperty("fastCode.auth.method").equals("database") && entity.equals("role"))
        	</#if>
        		addEntityPermissions(entity, role.getId(), true);
			else
				addEntityPermissions(entity, role.getId(), false);
        }
        
        <#if History>
      	addEntityHistoryPermissions("entityHistory", role.getId());
        </#if>
        <#if AuditTrail>
      	addAuditTrailPermission("auditTrail", role.getId());
        </#if>
        <#if ProcessManagement>
        addFlowablePrivileges(role.getId());
	    </#if>
        loggingHelper.getLogger().info("Completed creating the data in the database");

    }
    <#if History>
    
    private void addEntityHistoryPermissions(String entity, long roleId) {
    	PermissionEntity pe = new PermissionEntity(entity.toUpperCase() , entity);
		pe = permissionRepository.save(pe);
		RolepermissionEntity pe2RP = new RolepermissionEntity(pe.getId(), roleId);
		rolepermissionRepository.save(pe2RP);
    }
    </#if>
    <#if AuditTrail>
    
    private void addAuditTrailPermission(String entity, long roleId) {
    	PermissionEntity pe = new PermissionEntity(entity.toUpperCase() , entity);
		pe = permissionRepository.save(pe);
		RolepermissionEntity pe2RP = new RolepermissionEntity(pe.getId(), roleId);
		rolepermissionRepository.save(pe2RP);
    }
    </#if>
    
    <#if ProcessManagement>
    private void addFlowablePrivileges(long roleId) {
		PermissionEntity pe5 = new PermissionEntity("access-idm","");
        PermissionEntity pe6 = new PermissionEntity("access-admin","");
        PermissionEntity pe7 = new PermissionEntity("access-modeler","");
        PermissionEntity pe8 = new PermissionEntity("access-task","");
        PermissionEntity pe9 = new PermissionEntity("access-rest-api","");
         
        pe5 = permissionRepository.save(pe5);
        pe6 = permissionRepository.save(pe6);
        pe7 = permissionRepository.save(pe7);
        pe8 = permissionRepository.save(pe8);
        pe9 = permissionRepository.save(pe9);
         
        RolepermissionEntity pe5RP = new RolepermissionEntity(pe5.getId(), roleId);
        RolepermissionEntity pe6RP = new RolepermissionEntity(pe6.getId(), roleId);
        RolepermissionEntity pe7RP = new RolepermissionEntity(pe7.getId(), roleId);
        RolepermissionEntity pe8RP = new RolepermissionEntity(pe8.getId(), roleId);
        RolepermissionEntity pe9RP = new RolepermissionEntity(pe9.getId(), roleId);
         
        rolepermissionRepository.save(pe5RP);
        rolepermissionRepository.save(pe6RP);
        rolepermissionRepository.save(pe7RP);
        rolepermissionRepository.save(pe8RP);
        rolepermissionRepository.save(pe9RP);
 
        idmIdentityService.createPrivilege("access-idm");
        idmIdentityService.createPrivilege("access-admin");
        idmIdentityService.createPrivilege("access-modeler");
        idmIdentityService.createPrivilege("access-task");
        idmIdentityService.createPrivilege("access-rest-api");
 
        idmIdentityService.addGroupPrivilegeMapping("ROLE_Admin", pe5.getName());
        idmIdentityService.addGroupPrivilegeMapping("ROLE_Admin", pe6.getName());
        idmIdentityService.addGroupPrivilegeMapping("ROLE_Admin", pe7.getName());
        idmIdentityService.addGroupPrivilegeMapping("ROLE_Admin", pe8.getName());
        idmIdentityService.addGroupPrivilegeMapping("ROLE_Admin", pe9.getName());
         
	}
	</#if>
    
    private void addEntityPermissions(String entity, long roleId,boolean readOnly) {
    	if(readOnly)
    	{
    		PermissionEntity pe2 = new PermissionEntity(entity.toUpperCase() + "ENTITY_READ", "read " + entity);
    		pe2 = permissionRepository.save(pe2);
    		RolepermissionEntity pe2RP = new RolepermissionEntity(pe2.getId(), roleId);
    		rolepermissionRepository.save(pe2RP);
    	}
    	else
    	{
		PermissionEntity pe1 = new PermissionEntity(entity.toUpperCase() + "ENTITY_CREATE", "create " + entity);
    	PermissionEntity pe2 = new PermissionEntity(entity.toUpperCase() + "ENTITY_READ", "read " + entity);
        PermissionEntity pe3 = new PermissionEntity(entity.toUpperCase() + "ENTITY_DELETE", "delete " + entity);
        PermissionEntity pe4 = new PermissionEntity(entity.toUpperCase() + "ENTITY_UPDATE", "update " + entity);
    	

        pe1 = permissionRepository.save(pe1);
        pe2 = permissionRepository.save(pe2);
        pe3 = permissionRepository.save(pe3);
        pe4 = permissionRepository.save(pe4);
        
        RolepermissionEntity pe1RP = new RolepermissionEntity(pe1.getId(), roleId);
        RolepermissionEntity pe2RP = new RolepermissionEntity(pe2.getId(), roleId);
        RolepermissionEntity pe3RP = new RolepermissionEntity(pe3.getId(), roleId);
        RolepermissionEntity pe4RP = new RolepermissionEntity(pe4.getId(), roleId);
        
        rolepermissionRepository.save(pe1RP);
        rolepermissionRepository.save(pe2RP);
        rolepermissionRepository.save(pe3RP);
        rolepermissionRepository.save(pe4RP);
    	}
    }
    
    <#if (AuthenticationType == "database" || UserOnly)>
    private void addDefaultUser(RoleEntity role) {
    	[=AuthenticationTable]Entity admin = new [=AuthenticationTable]Entity();
        <#if (AuthenticationType == "database" || UserOnly) && ClassName?? && ClassName == AuthenticationTable>  
        <#list Fields as key,value>
		<#if value.isAutogenerated== false && value.isPrimaryKey == true>
		<#if value.fieldType?lower_case == "long">
		admin.set[=value.fieldName?cap_first](1L);
		<#elseif value.fieldType?lower_case == "integer">
		admin.set[=value.fieldName?cap_first](1);
		<#elseif value.fieldType?lower_case == "short">
		admin.set[=value.fieldName?cap_first]((short)1);
		<#elseif value.fieldType?lower_case == "double">
		admin.set[=value.fieldName?cap_first](1D);
		<#elseif value.fieldType?lower_case == "string">
  		admin.set[=value.fieldName?cap_first]("1");
		</#if> 
		</#if> 
		</#list>
        <#if AuthenticationFields??>
  	    <#list AuthenticationFields as authKey,authValue>
  	    <#list Fields as key,value>
        <#if value.fieldType?lower_case == "long" || value.fieldType?lower_case == "integer" || value.fieldType?lower_case == "short" || value.fieldType?lower_case == "double" || value.fieldType?lower_case == "boolean" || value.fieldType?lower_case == "date" || value.fieldType?lower_case == "string">
  	    <#if value.fieldName == authValue.fieldName>
  	    <#if authKey== "Password">
        admin.set[=value.fieldName?cap_first](pEncoder.encode("secret"));
        <#elseif authKey== "UserName">
        admin.set[=value.fieldName?cap_first]("admin");
         <#elseif authKey== "EmailAddress">
        admin.set[=value.fieldName?cap_first]("admin@demo.com");
        <#elseif authKey== "IsActive">
        admin.set[=value.fieldName?cap_first](true);
        </#if>
        </#if>
        </#if>
	    </#list>
        </#list>
        </#if>
        <#else>
    	admin.setUserName("admin");
    	<#if AuthenticationType == "oidc">
    	admin.setScimId("scimId");
    	</#if>
    	<#if AuthenticationType == "database">
    	admin.setEmailAddress("admin@demo.com");
    	admin.setFirstName("test");
    	admin.setLastName("admin");
    	admin.setPassword(pEncoder.encode("secret"));
    	admin.setIsActive(true);
    	</#if>
        </#if> 
    	admin = userRepository.save(admin);
    	
    	create[=AuthenticationTable]preference(admin);
    	
    	[=AuthenticationTable]roleEntity urole = new [=AuthenticationTable]roleEntity();
    	urole.setRoleId(role.getId());
    	<#if !UserInput??>
    	urole.set[=AuthenticationTable]Id(admin.getId());
        <#elseif UserInput??>
        <#if PrimaryKeys??>
        <#list PrimaryKeys as key,value>
        <#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
        urole.set[=AuthenticationTable][=key?cap_first](admin.get[=key?cap_first]());
        </#if> 
        </#list>
        </#if>
        </#if>
		urole=userroleRepository.save(urole);
		
		<#if ProcessManagement>
     	ActIdUserEntity actIdUser = actIdUserMapper.createUsersEntityToActIdUserEntity(admin);
 		idmIdentityService.createUser(admin, actIdUser);
 		idmIdentityService.addUserGroupMapping("admin", role.getName());
        </#if>
    }
    
    private void create[=AuthenticationTable]preference([=AuthenticationTable]Entity [=AuthenticationTable?uncap_first])
	{
		[=AuthenticationTable]preferenceEntity [=AuthenticationTable?uncap_first]preference = new [=AuthenticationTable]preferenceEntity();
    	[=AuthenticationTable?uncap_first]preference.setTheme("default-theme");
    	[=AuthenticationTable?uncap_first]preference.setLanguage("en");
    	<#if !UserInput??>
    	[=AuthenticationTable?uncap_first]preference.setId([=AuthenticationTable?uncap_first].getId());
    	<#elseif UserInput??>
    	<#list PrimaryKeys as fieldName,fieldType>
    	[=AuthenticationTable?uncap_first]preference.set[=fieldName?cap_first]([=AuthenticationTable?uncap_first].get[=fieldName?cap_first]());
    	</#list>
    	</#if>
    	[=AuthenticationTable?uncap_first]preference.set[=AuthenticationTable?cap_first]([=AuthenticationTable?uncap_first]);
   
    	_[=AuthenticationTable?uncap_first]preferenceRepository.save([=AuthenticationTable?uncap_first]preference);
	}
    </#if>
}
