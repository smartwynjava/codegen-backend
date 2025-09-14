package com.fastcode.application.coderorganizationconfiguration;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.fastcode.application.coderorganizationconfiguration.dto.CreateCoderOrganizationConfigurationInput;
import com.fastcode.application.coderorganizationconfiguration.dto.CreateCoderOrganizationConfigurationOutput;
import com.fastcode.application.coderorganizationconfiguration.dto.FindCoderOrganizationConfigurationByIdOutput;
import com.fastcode.application.coderorganizationconfiguration.dto.UpdateCoderOrganizationConfigurationInput;
import com.fastcode.application.coderorganizationconfiguration.dto.UpdateCoderOrganizationConfigurationOutput;
import com.fastcode.domain.irepository.ICoderOrganizationConfigurationRepository;
import com.fastcode.domain.model.CoderOrganizationConfigurationEntity;
import com.fastcode.domain.organization.IOrganizationManager;

@Service
public class CoderOrganizationConfigurationAppService implements ICoderOrganizationConfigurationAppService{
	
	@Autowired
	private ICoderOrganizationConfigurationMapper mapper;

	@Autowired
	private IOrganizationManager organizationManager;

	@Autowired
	private ICoderOrganizationConfigurationRepository coderOrganizationConfigurationRepository;
	
	@Transactional(propagation = Propagation.REQUIRED)
	public CreateCoderOrganizationConfigurationOutput create(CreateCoderOrganizationConfigurationInput input) {

		CoderOrganizationConfigurationEntity coderOrganizationConfiguration = mapper.createCoderOrganizationConfigurationInputToCoderOrganizationConfigurationEntity(input);
		coderOrganizationConfiguration.setOrganization(organizationManager.findById(input.getTenantId()));
		CoderOrganizationConfigurationEntity createdOrganization = coderOrganizationConfigurationRepository.save(coderOrganizationConfiguration);
        
		return mapper.coderOrganizationConfigurationEntityToCreateCoderOrganizationConfigurationOutput(createdOrganization);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateCoderOrganizationConfigurationOutput update(Long tenantId, UpdateCoderOrganizationConfigurationInput input) {

		CoderOrganizationConfigurationEntity organization = mapper.updateCoderOrganizationConfigurationInputToCoderOrganizationConfigurationEntity(input);
		CoderOrganizationConfigurationEntity updatedOrganization = coderOrganizationConfigurationRepository.save(organization);

		return mapper.coderOrganizationConfigurationEntityToUpdateCoderOrganizationConfigurationOutput(updatedOrganization);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long tenantId) {

		CoderOrganizationConfigurationEntity existing = coderOrganizationConfigurationRepository.findById(tenantId).orElse(null); 
		coderOrganizationConfigurationRepository.delete(existing);

	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindCoderOrganizationConfigurationByIdOutput findById(Long organizationId) {

		CoderOrganizationConfigurationEntity foundOrganization = coderOrganizationConfigurationRepository.findById(organizationId).orElse(null);
		if (foundOrganization == null)  
			return null ; 

		FindCoderOrganizationConfigurationByIdOutput output= mapper.coderOrganizationConfigurationEntityToFindCoderOrganizationConfigurationByIdOutput(foundOrganization); 
		return output;
	}

}
