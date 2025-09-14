package com.fastcode.domain.workspace;

import java.util.List;
import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.domain.irepository.IWorkspaceRepository;
import com.querydsl.core.types.Predicate;

@Component
public class WorkspaceManager implements IWorkspaceManager {

	@Autowired
	private IWorkspaceRepository  _workspaceRepository;

	public WorkspaceEntity create(WorkspaceEntity workspace) {

		return _workspaceRepository.save(workspace);
	}

	public void delete(WorkspaceEntity workspace) {

		_workspaceRepository.delete(workspace);	
	}

	public WorkspaceEntity update(WorkspaceEntity workspace) {

		return _workspaceRepository.save(workspace);
	}

	public WorkspaceEntity findById(Long workspaceId) {
		Optional<WorkspaceEntity> dbWorkspace= _workspaceRepository.findById(workspaceId);
		if(dbWorkspace.isPresent()) {
			WorkspaceEntity existingWorkspace = dbWorkspace.get();
			return existingWorkspace;
		} else {
			return null;
		}
	}

	public WorkspaceEntity findByIdAndTenantId(Long id, Long tenantId) {
		return  _workspaceRepository.findByIdAndTenantId(id, tenantId);
	}
	
	public List<WorkspaceEntity> findByTenantId(Long tenantId) {
		return  _workspaceRepository.findByTenantId(tenantId);
	}
	
	public WorkspaceEntity findByWorkspaceNameAndTenantId(String workspaceName, Long tenantId) {
		return  _workspaceRepository.findByWorkspaceNameAndTenantId(workspaceName, tenantId);
	}

	public Page<UserEntity> getAvailableUsersList(Long workspaceId, Long tenantId, String search, Pageable pageable) {

		return _workspaceRepository.getAvailableWorkspaceusersList(workspaceId, tenantId, search, pageable);
	}
	
	public Page<UserEntity> getWorkspaceUsersList(Long workspaceId, Long tenantId, String search, Pageable pageable) {

		return _workspaceRepository.getWorkspaceusersList(workspaceId, tenantId, search, pageable);
	}

	public Page<WorkspaceEntity> findAll(Predicate predicate, Pageable pageable) {

		return _workspaceRepository.findAll(predicate,pageable);
	}
}
