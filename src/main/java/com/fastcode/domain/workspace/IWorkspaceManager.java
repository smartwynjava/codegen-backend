package com.fastcode.domain.workspace;

import com.querydsl.core.types.Predicate;

import java.util.List;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;

public interface IWorkspaceManager {
   
    public WorkspaceEntity create(WorkspaceEntity workspace);

    public void delete(WorkspaceEntity workspace);

    public WorkspaceEntity update(WorkspaceEntity workspace);

    public WorkspaceEntity findById(Long id);
    
    public WorkspaceEntity findByIdAndTenantId(Long id, Long tenantId);
	
    public Page<WorkspaceEntity> findAll(Predicate predicate, Pageable pageable);
    
    public WorkspaceEntity findByWorkspaceNameAndTenantId(String workspaceName, Long tenantId);
    
    public List<WorkspaceEntity> findByTenantId(Long tenantId);
    
    public Page<UserEntity> getAvailableUsersList(Long workspaceId, Long tenantId, String search, Pageable pageable);
    
    public Page<UserEntity> getWorkspaceUsersList(Long workspaceId, Long tenantId, String search, Pageable pageable);
}
