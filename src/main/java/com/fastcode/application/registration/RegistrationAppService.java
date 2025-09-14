package com.fastcode.application.registration;

import com.fastcode.application.authorization.permission.IPermissionAppService;
import com.fastcode.application.authorization.permission.dto.CreatePermissionInput;
import com.fastcode.application.authorization.permission.dto.CreatePermissionOutput;
import com.fastcode.application.authorization.role.IRoleAppService;
import com.fastcode.application.authorization.role.dto.CreateRoleInput;
import com.fastcode.application.authorization.role.dto.CreateRoleOutput;
import com.fastcode.application.authorization.rolepermission.IRolepermissionAppService;
import com.fastcode.application.authorization.rolepermission.dto.CreateRolepermissionInput;
import com.fastcode.application.authorization.tokenverification.ITokenVerificationAppService;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.CreateUserInput;
import com.fastcode.application.authorization.user.dto.CreateUserOutput;
import com.fastcode.application.authorization.userrole.IUserroleAppService;
import com.fastcode.application.authorization.userrole.dto.CreateUserroleInput;
import com.fastcode.application.coderworkspaceconfiguration.ICoderWorkspaceConfigurationAppService;
import com.fastcode.application.coderworkspaceconfiguration.dto.CreateCoderWorkspaceConfigurationInput;
import com.fastcode.application.workspace.IWorkspaceAppService;
import com.fastcode.application.workspace.dto.CreateWorkspaceInput;
import com.fastcode.domain.model.OrganizationEntity;
import com.fastcode.domain.model.TokenverificationEntity;
import com.fastcode.domain.organization.IOrganizationManager;
import com.fastcode.email.application.mail.IEmailService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.sql.Date;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class RegistrationAppService implements IRegistrationAppService {
	
    
    @Autowired
    private IPermissionAppService _permissionAppService;
    
    @Autowired
    private IRoleAppService _roleAppService;
    
    @Autowired
    private IRolepermissionAppService _rolePermissionAppService;
    
    @Autowired
    private IUserroleAppService _userRoleAppService;

	@Autowired
	private IUserAppService _userAppService;

    @Autowired
    private IWorkspaceAppService _workspaceAppService;
    
    @Autowired
    private ICoderWorkspaceConfigurationAppService coderWorkspaceConfigurationAppService;
    
    @Autowired
    private IOrganizationManager _organizationManager;
    
    @Autowired
    private IEmailService _emailService;
    
    @Autowired
    private ITokenVerificationAppService _tokenAppService;
	
	public void createAndAssignRolesAndPermissions(CreateUserOutput userDto, Long tenantId) {
		try {
			
			CreateRoleOutput adminRole = new CreateRoleOutput();
			CreateRoleOutput devRole = new CreateRoleOutput();
			String[] roleData = getResourceFileAsString("/db/data/role.csv");
			boolean isFirstEntry = true;
			for(String entryStr:roleData) {
				String[] entry = entryStr.split(",");
				CreateRoleInput role = new CreateRoleInput();
				role.setDisplayName(entry[1]);
				role.setName(entry[2]);
				role.setTenantId(tenantId);
				if(isFirstEntry) {
					adminRole = _roleAppService.create(role);
					isFirstEntry = false;
				} else {
					devRole = _roleAppService.create(role);
				}
			}
			
			String[] permissionData = getResourceFileAsString("/db/data/permission.csv");
			List<String> devPermissions = getDeveloperPermissions();
			for(String entryStr:permissionData) {
				String[] entry = entryStr.split(",");
				CreatePermissionInput permission = new CreatePermissionInput();
				permission.setDisplayName(entry[1]);
				permission.setName(entry[2]);
				permission.setTenantId(tenantId);
				CreatePermissionOutput createdPermission = _permissionAppService.create(permission);

				CreateRolepermissionInput rolePermission = new CreateRolepermissionInput();
				rolePermission.setPermissionId(createdPermission.getId());
				rolePermission.setRoleId(adminRole.getId());
				rolePermission.setTenantId(tenantId);
				_rolePermissionAppService.create(rolePermission);
				if(devPermissions.contains(createdPermission.getName())) {
					rolePermission.setRoleId(devRole.getId());
					_rolePermissionAppService.create(rolePermission);	
				}
				
			}
			
			CreateUserroleInput userRole = new CreateUserroleInput();
			userRole.setUserId(userDto.getId());
			userRole.setRoleId(adminRole.getId());
			userRole.setTenantId(tenantId);
			_userRoleAppService.create(userRole);
			
		} catch ( IOException e) {
			e.printStackTrace();
		}
	}
	
	private List<String> getDeveloperPermissions() {
		List<String> permissions = new ArrayList<String>();
		permissions.add("CREATE_APP_IN_ASSIGNED_WORKSPACE");
		permissions.add("DELETE_APP_BY_NONCREATOR");
		permissions.add("UPDATE_APP_BY_NONCREATOR");
		return permissions;
	}
	
	public void createDefaultWorkspace(Long tenantId) {
		CreateWorkspaceInput workspace = new CreateWorkspaceInput();
		workspace.setDescription("");
		workspace.setName("Default Workspace");
//		workspace.setCreatorId(userId);
		workspace.setTenantId(tenantId);
		workspace.setCreatedDate(new Date(System.currentTimeMillis()));
		_workspaceAppService.create(workspace);
	}
	
	public void createDefaultCoderWorkspaceConfig(Long tenantId) {
		CreateCoderWorkspaceConfigurationInput workspace = new CreateCoderWorkspaceConfigurationInput();
		workspace.setAutostartEnabled(true);
		workspace.setCpuCores(4);
		workspace.setDiskGb(10);
		workspace.setGpus(0);
		workspace.setMemoryGb(8);
		workspace.setUseContainerVm(false);
		workspace.setTenantId(tenantId);
		coderWorkspaceConfigurationAppService.create(workspace);
	}
	
	public OrganizationEntity createOrganizationEntity(String name) {
		OrganizationEntity organization = new OrganizationEntity();
		organization.setName(name);
//		organization.setCoderOrganizationId(coderOrgId);

		return _organizationManager.create(organization);
	}
	
	private String[] getResourceFileAsString(String fileName) throws IOException {
	    try (InputStream is = getClass().getResourceAsStream(fileName)) {
	        if (is == null) return null;
	        try (InputStreamReader isr = new InputStreamReader(is);
	        	BufferedReader reader = new BufferedReader(isr)) {
	        	String[] data = reader
	        			.lines()
	        			.collect(
	        					Collectors.joining(System.lineSeparator())
	        			)
	        			.split(System.lineSeparator());
	        	return Arrays.copyOfRange(data, 1, data.length);
	        }
	    }
	}
	
	public void sendVerificationEmail(String clientUrl, String emailAddress, Long userId) {
        TokenverificationEntity tokenEntity = _tokenAppService.generateToken("registration", userId);

        String subject = "fastCode Registration";
        String emailText =
            "Thank you for registering with fastCode. Please verify your email account by clicking this " +
            "<a href=\"" + clientUrl + "/verify-email?token=" + tokenEntity.getToken() + "\">link</a>." +
            "<br><br>" +
            "fastCode Team";

        String from = "fastCode";
        _emailService.sendEmail(_emailService.buildMimeEmail(emailAddress, subject, emailText, from ));
    }

//	public CreateUserOutput createDefaultConfiguration() {
//		CreateUserInput user = new CreateUserInput();
//		OrganizationEntity org = createOrganizationEntity(user.getUserName());
//		user.setIsActive(true);
//		user.setIsEmailConfirmed(false);
//		user.setPassword(pEncoder.encode(user.getPassword()));
//		user.setTenant(org.getName());
//		createDefaultWorkspace(org.getId());
//		CreateUserOutput output = _userAppService.create(user, null);
//		createAndAssignRolesAndPermissions(output, org.getId());
//		output.setIsEmailConfirmed(true);
//		return output;
//	}
}
