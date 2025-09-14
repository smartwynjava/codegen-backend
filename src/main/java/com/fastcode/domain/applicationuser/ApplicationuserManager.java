package com.fastcode.domain.applicationuser;

import java.util.List;
import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import com.fastcode.domain.model.ApplicationuserEntity;
import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.AppsEntity;

import com.fastcode.domain.irepository.IApplicationuserRepository;
import com.querydsl.core.types.Predicate;

@Component
public class ApplicationuserManager implements IApplicationuserManager {

	@Autowired
	private IApplicationuserRepository  _applicationuserRepository;

	public ApplicationuserEntity create(ApplicationuserEntity applicationuser) {

		return _applicationuserRepository.save(applicationuser);
	}

	public void delete(ApplicationuserEntity applicationuser) {

		_applicationuserRepository.delete(applicationuser);	
	}

	public ApplicationuserEntity update(ApplicationuserEntity applicationuser) {

		return _applicationuserRepository.save(applicationuser);
	}

	public ApplicationuserEntity findById(ApplicationuserId applicationuserId ) {

		Optional<ApplicationuserEntity> dbApplicationuser= _applicationuserRepository.findById(applicationuserId);
		if(dbApplicationuser.isPresent()) {
			ApplicationuserEntity existingApplicationuser = dbApplicationuser.get();
			return existingApplicationuser;
		} else {
			return null;
		}

	}

	public Page<ApplicationuserEntity> findAll(Predicate predicate, Pageable pageable) {

		return _applicationuserRepository.findAll(predicate,pageable);
	}

	//User
	public UserEntity getUser(ApplicationuserId applicationuserId) {

		Optional<ApplicationuserEntity> dbApplicationuser= _applicationuserRepository.findById(applicationuserId);
		if(dbApplicationuser.isPresent()) {
			ApplicationuserEntity existingApplicationuser = dbApplicationuser.get();
			return existingApplicationuser.getUser();
		} else {
			return null;
		}

	}

	//Application
	public AppsEntity getApplication(ApplicationuserId applicationuserId) {

		Optional<ApplicationuserEntity> dbApplicationuser= _applicationuserRepository.findById(applicationuserId);
		if(dbApplicationuser.isPresent()) {
			ApplicationuserEntity existingApplicationuser = dbApplicationuser.get();
			return existingApplicationuser.getApplication();
		} else {
			return null;
		}
	}

	@Override
	public void deleteApplicationUsers(Long applicationId, List<Long> userIdList) {

		_applicationuserRepository.deleteApplicationUsers(applicationId, userIdList);
	}
}
