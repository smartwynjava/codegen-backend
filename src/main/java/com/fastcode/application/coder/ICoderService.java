package com.fastcode.application.coder;

import com.fastcode.application.authorization.user.dto.CreateUserInput;
import com.fastcode.application.coder.dto.CoderOrganizationCreateOutput;
import com.fastcode.application.coder.dto.CoderUserOutput;
import com.fastcode.application.coder.dto.CoderWorkspaceCreateInput;
import com.fastcode.application.coder.dto.CoderWorkspaceOutput;
import com.fastcode.domain.model.UserEntity;

public interface ICoderService {
    // CRUD Operations

    public CoderOrganizationCreateOutput createOrganization(String orgName);
    
    public CoderUserOutput createUser(CreateUserInput user);
    
    public String generateUserToken(String userId);
    
    public CoderWorkspaceOutput createWorkspace(CoderWorkspaceCreateInput workspace, String userToken);
    
    public String getResourcePoolId(String userId);
	
    public String createImage(String coderOrgId);
    
    public String getWorkspaceId(UserEntity user);
    
    public CoderWorkspaceOutput getWorkspace(String workspaceId);

	public void updateWorkspace(CoderWorkspaceCreateInput workspace, String coderUserToken, String workspaceId);
    
}
