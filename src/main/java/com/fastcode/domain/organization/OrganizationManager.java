package com.fastcode.domain.organization;

import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import com.fastcode.domain.model.OrganizationEntity;
import com.fastcode.domain.irepository.IOrganizationRepository;
import com.querydsl.core.types.Predicate;

@Component
public class OrganizationManager implements IOrganizationManager {

	@Autowired
	private IOrganizationRepository  _organizationRepository;

	public OrganizationEntity create(OrganizationEntity organization) {

		return _organizationRepository.save(organization);
	}

	public void delete(OrganizationEntity organization) {

		_organizationRepository.delete(organization);	
	}

	public OrganizationEntity update(OrganizationEntity organization) {

		return _organizationRepository.save(organization);
	}

	public OrganizationEntity findById(Long organizationId) {
		
		Optional<OrganizationEntity> dbOrganization= _organizationRepository.findById(organizationId);
		if(dbOrganization.isPresent()) {
			OrganizationEntity existingOrganization = dbOrganization.get();
			return existingOrganization;
		} else {
			return null;
		}

	}
	
	public OrganizationEntity findByName(String name) {
		return _organizationRepository.findByName(name);
	}

	public Page<OrganizationEntity> findAll(Predicate predicate, Pageable pageable) {

		return _organizationRepository.findAll(predicate,pageable);
	}

}
