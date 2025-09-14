package com.fastcode.domain.workspaceuser;

import java.util.List;
import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import com.fastcode.domain.model.WorkspaceuserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.domain.irepository.IWorkspaceuserRepository;
import com.querydsl.core.types.Predicate;

@Component
public class WorkspaceuserManager implements IWorkspaceuserManager {

    @Autowired
    private IWorkspaceuserRepository  _workspaceuserRepository;
    
	public WorkspaceuserEntity create(WorkspaceuserEntity workspaceuser) {

		return _workspaceuserRepository.save(workspaceuser);
	}

	public void delete(WorkspaceuserEntity workspaceuser) {

		_workspaceuserRepository.delete(workspaceuser);	
	}

	public WorkspaceuserEntity update(WorkspaceuserEntity workspaceuser) {

		return _workspaceuserRepository.save(workspaceuser);
	}

	public WorkspaceuserEntity findById(WorkspaceuserId workspaceuserId) {
    	Optional<WorkspaceuserEntity> dbWorkspaceuser= _workspaceuserRepository.findById(workspaceuserId);
		if(dbWorkspaceuser.isPresent()) {
		    return dbWorkspaceuser.get();
		} else {
		    return null;
		}
	}

	public Page<WorkspaceuserEntity> findAll(Predicate predicate, Pageable pageable) {

		return _workspaceuserRepository.findAll(predicate,pageable);
	}
  
   //User
	public UserEntity getUser(WorkspaceuserId workspaceuserId) {
		
		Optional<WorkspaceuserEntity> dbWorkspaceuser= _workspaceuserRepository.findById(workspaceuserId);
		if(dbWorkspaceuser.isPresent()) {
			WorkspaceuserEntity existingWorkspaceuser = dbWorkspaceuser.get();
		    return existingWorkspaceuser.getUser();
		} else {
		    return null;
		}
	}
  
   //Workspace
	public WorkspaceEntity getWorkspace(WorkspaceuserId workspaceuserId) {
		
		Optional<WorkspaceuserEntity> dbWorkspaceuser= _workspaceuserRepository.findById(workspaceuserId);
		if(dbWorkspaceuser.isPresent()) {
			WorkspaceuserEntity existingWorkspaceuser = dbWorkspaceuser.get();
		    return existingWorkspaceuser.getWorkspace();
		} else {
		    return null;
		}
	}

	@Override
	public void deleteWorkspaceUsers(Long workspaceId, List<Long> userIdList) {
		
		_workspaceuserRepository.deleteWorkspaceUsers(workspaceId, userIdList);
	}
}
