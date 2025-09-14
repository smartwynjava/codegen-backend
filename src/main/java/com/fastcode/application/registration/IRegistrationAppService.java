package com.fastcode.application.registration;

import com.fastcode.application.authorization.user.dto.CreateUserInput;
import com.fastcode.application.authorization.user.dto.CreateUserOutput;
import com.fastcode.domain.model.OrganizationEntity;

public interface IRegistrationAppService {
	public void createAndAssignRolesAndPermissions(CreateUserOutput userDt, Long tenantId);
	public void createDefaultWorkspace(Long tenantId);
	public void createDefaultCoderWorkspaceConfig(Long tenantId);
	public OrganizationEntity createOrganizationEntity(String name);
	public void sendVerificationEmail(String clientUrl, String emailAddress, Long userId);

//	public CreateUserOutput createDefaultConfiguration();
}
