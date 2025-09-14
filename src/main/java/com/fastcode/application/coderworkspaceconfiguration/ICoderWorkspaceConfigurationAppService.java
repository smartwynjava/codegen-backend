package com.fastcode.application.coderworkspaceconfiguration;

import com.fastcode.application.coderworkspaceconfiguration.dto.CreateCoderWorkspaceConfigurationInput;
import com.fastcode.application.coderworkspaceconfiguration.dto.CreateCoderWorkspaceConfigurationOutput;
import com.fastcode.application.coderworkspaceconfiguration.dto.FindCoderWorkspaceConfigurationByIdOutput;
import com.fastcode.application.coderworkspaceconfiguration.dto.UpdateCoderWorkspaceConfigurationInput;
import com.fastcode.application.coderworkspaceconfiguration.dto.UpdateCoderWorkspaceConfigurationOutput;

public interface ICoderWorkspaceConfigurationAppService {
	public CreateCoderWorkspaceConfigurationOutput create(CreateCoderWorkspaceConfigurationInput workspace);

    public void delete(Long tenantId);

    public UpdateCoderWorkspaceConfigurationOutput update(Long tenantId, UpdateCoderWorkspaceConfigurationInput input);

    public FindCoderWorkspaceConfigurationByIdOutput findById(Long tenantId);
}
