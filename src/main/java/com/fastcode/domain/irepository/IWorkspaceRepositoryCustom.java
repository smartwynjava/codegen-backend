package com.fastcode.domain.irepository;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import com.fastcode.domain.model.UserEntity;

public interface IWorkspaceRepositoryCustom {
	
	Page<UserEntity> getAvailableWorkspaceusersList(Long workspaceId,Long tenantId, String search, Pageable pageable);
	
	Page<UserEntity> getWorkspaceusersList(Long workspaceId,Long tenantId, String search, Pageable pageable);

}
