package com.fastcode.domain.apps;

import com.querydsl.core.types.Predicate;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;

public interface IAppsManager {
	
	public AppsEntity create(AppsEntity apps);

	public void delete(AppsEntity apps);

	public AppsEntity update(AppsEntity apps);

	public AppsEntity findById(Long id);
	
	public AppsEntity findByIdAndTenantId(Long appsId, Long tenantId);
	
	public AppsEntity findByIdAndCreatorId(Long appsId, Long creatorId);

	public Page<AppsEntity> findAll(Predicate predicate, Pageable pageable);

	public WorkspaceEntity getWorkspace(Long appsId, Long tenantId);

	public Page<UserEntity> getAvailableUsersList(Long appsId, Long tenantId, Long creatorId, String search, Pageable pageable);
	
	public Page<UserEntity> getUsersList(Long appId, Long tenantId, String search, Pageable pageable);
	
	public AppsEntity findAppByNameInWorkspace(Long workspaceId, String appName, Long tenantId);
	
}
