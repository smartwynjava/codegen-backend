package com.fastcode.domain.applicationuser;

import com.querydsl.core.types.Predicate;

import java.util.List;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import com.fastcode.domain.model.ApplicationuserEntity;
import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.UserEntity;

public interface IApplicationuserManager {
	
    public ApplicationuserEntity create(ApplicationuserEntity applicationuser);

    public void delete(ApplicationuserEntity applicationuser);

    public ApplicationuserEntity update(ApplicationuserEntity applicationuser);

    public ApplicationuserEntity findById(ApplicationuserId applicationuserId );

    public Page<ApplicationuserEntity> findAll(Predicate predicate, Pageable pageable);

    public UserEntity getUser(ApplicationuserId applicationuserId );

    public AppsEntity getApplication(ApplicationuserId applicationuserId );
    
    public void deleteApplicationUsers(Long applicationId, List<Long> userIdList);
  
}
