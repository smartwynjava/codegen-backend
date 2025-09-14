//package com.fastcode;
//
//import com.fastcode.domain.model.*;
//import com.fastcode.domain.workspace.IWorkspaceManager;
//import com.fastcode.domain.authorization.permission.IPermissionManager;
//import com.fastcode.domain.authorization.rolepermission.IRolepermissionManager;
//import com.fastcode.domain.authorization.userrole.IUserroleManager;
//import com.fastcode.domain.authorization.user.IUserManager;
//import com.fastcode.domain.authorization.role.IRoleManager;
//import com.fastcode.commons.logging.LoggingHelper;
//
//import org.springframework.beans.factory.annotation.Autowired;
//import org.springframework.boot.ApplicationArguments;
//import org.springframework.boot.ApplicationRunner;
//import org.springframework.context.annotation.Profile;
//import org.springframework.core.env.Environment;
//import org.springframework.security.crypto.password.PasswordEncoder;
//import org.springframework.stereotype.Component;
//
//import java.util.ArrayList;
//import java.util.Date;
//import java.util.HashMap;
//import java.util.List;
//import java.util.Map;
//
//@Component
//@Profile("bootstrap")
//public class AppStartupRunner implements ApplicationRunner {
//
//	@Autowired
//	private Environment environment;
//
//	@Autowired
//	private IPermissionManager permissionManager;
//
//	@Autowired
//	private IRoleManager roleManager;
//
//	@Autowired
//	private IUserManager userManager;
//
//	@Autowired
//	private IUserroleManager userroleManager;
//
//	@Autowired
//	private IRolepermissionManager rolepermissionManager;
//
//	@Autowired
//	private LoggingHelper loggingHelper;
//	
//	@Autowired
//	private IWorkspaceManager workspaceManager;
//
//	@Autowired
//	private PasswordEncoder pEncoder;
//
//	@Override
//	public void run(ApplicationArguments args) {
//        
//		Map<String, String> permissions=  new HashMap<>();
//		permissions.put("CONFIGURE_GIT","Configure Git accounts");
//		permissions.put("LIST_ALL_WORKSPACES", "List all workspaces");
//		permissions.put("WORKSPACE_CREATE", "Create Workspace");
//		permissions.put("WORKSPACE_DELETE" , "Delete Workspace");
//		permissions.put("WORKSPACE_UPDATE" , "UPDATE Workspace");
//		permissions.put("ASSIGN_WORKSPACEUSER", "Assign workspace to user");
//		permissions.put("REMOVE_WORKSPACEUSER", "Remove workspace from user");
//		permissions.put("LIST_ALL_APPS", "List all apps");
//		permissions.put("CREATE_APP_IN_ANY_WORKSPACE", "Create app in any workspace");
//		permissions.put("CREATE_APP_IN_ASSIGNED_WORKSPACE", "Create app in assigned workspace");
//		permissions.put("DELETE_APP_BY_NONCREATOR", "Delete app by non-creator");
//		permissions.put("UPDATE_APP_BY_NONCREATOR", "Update app by non-creator");
//		permissions.put("GRANT_APPLICATIONUSER_ACCESS", "Grant application to user");
//		permissions.put("REVOKE_APPLICATIONUSER_ACCESS", "Revoke application from user");
//				 
//		System.out.println("*****************Creating Default Users/Roles/Permissions *************************");
//
//		// Create permissions for default entities
//
//		loggingHelper.getLogger().info("Creating the data in the database");
//
//		// Create roles
//
//		RoleEntity adminRole = new RoleEntity();
//		if(environment.getProperty("fastCode.auth.method").equals("database")) {
//		adminRole.setName("ROLE_Admin");
//		adminRole.setDisplayName("AdminRole");
//		adminRole = roleManager.create(adminRole);
//		UserEntity user = addDefaultUser(adminRole);
//		createDefaultWorkspace(user);
//		}
//		else {
//			adminRole = roleManager.findByRoleName("ROLE_Admin");
//			getUserAndAssignRole(adminRole);
//			
//		}
//
//		List<String> entityList = new ArrayList<String>();
//		entityList.add("role");
//		entityList.add("permission");
//		entityList.add("rolepermission");
//
//		entityList.add("user");
//		entityList.add("userpermission");
//		entityList.add("userrole");
//
//		for(String entity: entityList) {
//
//			addEntityPermissions(entity, adminRole.getId(), false);
//		}
//		
//		createDeveloperRole();
//		for(Map.Entry<String, String> permission : permissions.entrySet())
//		{
//			createAndAssignPermission(permission.getKey(), permission.getValue(), adminRole.getId());
//		}
//		
//		loggingHelper.getLogger().info("Completed creating the data in the database");
//	}
//	
//	private void createDefaultWorkspace(UserEntity user) {
//		
//		WorkspaceEntity workspace = new WorkspaceEntity();
//		workspace.setId(1L);
//		workspace.setName("default workspace");
//		workspace.setCreatedDate(new Date());
//		workspace.setUser(user);
//		workspace.setDescription("Default workspace");
//		workspace = workspaceManager.create(workspace);
//		
//		WorkspaceuserEntity wpuser = new WorkspaceuserEntity();
//		wpuser.setWorkspace(workspace);
//		wpuser.setUser(user);
//		wpuser.setWorkspaceId(workspace.getId());
//		wpuser.setUserId(user.getId());
//		workspace.addWorkspaceuser(wpuser);
//	}
//
//	private void addEntityPermissions(String entity, long roleId,boolean readOnly) {
//		if(readOnly)
//		{
//			PermissionEntity pe2 = new PermissionEntity(entity.toUpperCase() + "ENTITY_READ", "read " + entity);
//			pe2 = permissionManager.create(pe2);
//			RolepermissionEntity pe2RP = new RolepermissionEntity(pe2.getId(), roleId);
//			rolepermissionManager.create(pe2RP);
//		}
//		else
//		{
//			PermissionEntity pe1 = new PermissionEntity(entity.toUpperCase() + "ENTITY_CREATE", "create " + entity);
//			PermissionEntity pe2 = new PermissionEntity(entity.toUpperCase() + "ENTITY_READ", "read " + entity);
//			PermissionEntity pe3 = new PermissionEntity(entity.toUpperCase() + "ENTITY_DELETE", "delete " + entity);
//			PermissionEntity pe4 = new PermissionEntity(entity.toUpperCase() + "ENTITY_UPDATE", "update " + entity);
//
//
//			pe1 = permissionManager.create(pe1);
//			pe2 = permissionManager.create(pe2);
//			pe3 = permissionManager.create(pe3);
//			pe4 = permissionManager.create(pe4);
//
//			RolepermissionEntity pe1RP = new RolepermissionEntity(pe1.getId(), roleId);
//			RolepermissionEntity pe2RP = new RolepermissionEntity(pe2.getId(), roleId);
//			RolepermissionEntity pe3RP = new RolepermissionEntity(pe3.getId(), roleId);
//			RolepermissionEntity pe4RP = new RolepermissionEntity(pe4.getId(), roleId);
//
//			rolepermissionManager.create(pe1RP);
//			rolepermissionManager.create(pe2RP);
//			rolepermissionManager.create(pe3RP);
//			rolepermissionManager.create(pe4RP);
//		}
//	}
//	
//	private void createDeveloperRole() {
//		RoleEntity developerRole = new RoleEntity();
//		developerRole.setName("ROLE_Developer");
//		developerRole.setDisplayName("DeveloperRole");
//		developerRole = roleManager.create(developerRole);
//
//	}
//	
//	private void createAndAssignPermission(String permissionName, String permissionDisplayName, long roleId) {
//		PermissionEntity pe1 = new PermissionEntity(permissionName, permissionDisplayName);
//		pe1 = permissionManager.create(pe1);
//		RolepermissionEntity pe1RP = new RolepermissionEntity(pe1.getId(), roleId);
//		rolepermissionManager.create(pe1RP);
//	}
//
//	private UserEntity addDefaultUser(RoleEntity role) {
//		UserEntity admin = new UserEntity();
//		admin.setFirstName("test");
//		admin.setLastName("admin");
//		admin.setTenant("tenant1");
//		admin.setUserName("admin");
//		admin.setEmailAddress("admin@demo.com");
//		admin.setPassword(pEncoder.encode("secret12"));
//		admin.setIsActive(true);
//		admin = userManager.create(admin);
//		UserroleEntity urole = new UserroleEntity();
//		urole.setRoleId(role.getId());
//		urole.setUserId(admin.getId());
//		urole=userroleManager.create(urole);
//		
//		return admin;
//	}
//	
//	private void getUserAndAssignRole(RoleEntity role) {
//		UserEntity admin = userManager.findByUserName("admin");
//		UserroleEntity urole = new UserroleEntity();
//		urole.setRoleId(role.getId());
//		urole.setUserId(admin.getId());
//		urole=userroleManager.create(urole);
//		
//	}
//}
