package com.fastcode.domain.workspaceuser;

import com.querydsl.core.types.Predicate;

import java.util.List;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import com.fastcode.domain.model.WorkspaceuserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;

public interface IWorkspaceuserManager {
   
    public WorkspaceuserEntity create(WorkspaceuserEntity workspaceuser);

    public void delete(WorkspaceuserEntity workspaceuser);

    public WorkspaceuserEntity update(WorkspaceuserEntity workspaceuser);

    public WorkspaceuserEntity findById(WorkspaceuserId workspaceuserId);
	
    public Page<WorkspaceuserEntity> findAll(Predicate predicate, Pageable pageable);
   
    //User
    public UserEntity getUser(WorkspaceuserId workspaceuserId);
   
    //Workspace
    public WorkspaceEntity getWorkspace(WorkspaceuserId workspaceuserId);
    
    public void deleteWorkspaceUsers(Long workspaceId, List<Long> userIdList);
}
