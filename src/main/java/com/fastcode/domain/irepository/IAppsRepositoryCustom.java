package com.fastcode.domain.irepository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import com.fastcode.domain.model.UserEntity;

public interface IAppsRepositoryCustom {

	Page<UserEntity> getAvailableAppuser(Long appId, Long workspaceId,Long tenantId, Long creatorId, String search, Pageable pageable);
	
	Page<UserEntity> getAppusers(Long appId, Long workspaceId,Long tenantId, String search, Pageable pageable);
}
