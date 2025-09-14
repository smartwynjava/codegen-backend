package com.fastcode.application.coderworkspaceconfiguration;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.fastcode.application.coderworkspaceconfiguration.dto.CreateCoderWorkspaceConfigurationInput;
import com.fastcode.application.coderworkspaceconfiguration.dto.CreateCoderWorkspaceConfigurationOutput;
import com.fastcode.application.coderworkspaceconfiguration.dto.FindCoderWorkspaceConfigurationByIdOutput;
import com.fastcode.application.coderworkspaceconfiguration.dto.UpdateCoderWorkspaceConfigurationInput;
import com.fastcode.application.coderworkspaceconfiguration.dto.UpdateCoderWorkspaceConfigurationOutput;
import com.fastcode.domain.irepository.ICoderWorkspaceConfigurationRepository;
import com.fastcode.domain.model.CoderWorkspaceConfigurationEntity;
import com.fastcode.domain.organization.IOrganizationManager;

@Service
public class CoderWorkspaceConfigurationAppService implements ICoderWorkspaceConfigurationAppService{
	
	@Autowired
	private ICoderWorkspaceConfigurationMapper mapper;

	@Autowired
	private IOrganizationManager organizationManager;

	@Autowired
	private ICoderWorkspaceConfigurationRepository coderWorkspaceConfigurationRepository;
	
	@Transactional(propagation = Propagation.REQUIRED)
	public CreateCoderWorkspaceConfigurationOutput create(CreateCoderWorkspaceConfigurationInput input) {

		CoderWorkspaceConfigurationEntity coderWorkspaceConfiguration = mapper.createCoderWorkspaceConfigurationInputToCoderWorkspaceConfigurationEntity(input);
		coderWorkspaceConfiguration.setOrganization(organizationManager.findById(input.getTenantId()));
		CoderWorkspaceConfigurationEntity createdWorkspace = coderWorkspaceConfigurationRepository.save(coderWorkspaceConfiguration);
        
		return mapper.coderWorkspaceConfigurationEntityToCreateCoderWorkspaceConfigurationOutput(createdWorkspace);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateCoderWorkspaceConfigurationOutput update(Long tenantId, UpdateCoderWorkspaceConfigurationInput input) {

		CoderWorkspaceConfigurationEntity workspace = mapper.updateCoderWorkspaceConfigurationInputToCoderWorkspaceConfigurationEntity(input);
		CoderWorkspaceConfigurationEntity updatedWorkspace = coderWorkspaceConfigurationRepository.save(workspace);

		return mapper.coderWorkspaceConfigurationEntityToUpdateCoderWorkspaceConfigurationOutput(updatedWorkspace);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long tenantId) {

		CoderWorkspaceConfigurationEntity existing = coderWorkspaceConfigurationRepository.findById(tenantId).orElse(null); 
		coderWorkspaceConfigurationRepository.delete(existing);

	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindCoderWorkspaceConfigurationByIdOutput findById(Long workspaceId) {

		CoderWorkspaceConfigurationEntity foundWorkspace = coderWorkspaceConfigurationRepository.findById(workspaceId).orElse(null);
		if (foundWorkspace == null)  
			return null ; 

		FindCoderWorkspaceConfigurationByIdOutput output= mapper.coderWorkspaceConfigurationEntityToFindCoderWorkspaceConfigurationByIdOutput(foundWorkspace); 
		return output;
	}

}
