package com.fastcode.domain.apps;

import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.domain.irepository.IAppsRepository;
import com.querydsl.core.types.Predicate;

@Component
public class AppsManager implements IAppsManager {

	@Autowired
	IAppsRepository  _appsRepository;

	public AppsEntity create(AppsEntity apps) {

		return _appsRepository.save(apps);
	}

	public void delete(AppsEntity apps) {

		_appsRepository.delete(apps);	
	}

	public AppsEntity update(AppsEntity apps) {

		return _appsRepository.save(apps);
	}

	public AppsEntity findById(Long appsId) {
		Optional<AppsEntity> dbApps= _appsRepository.findById(appsId);
		if(dbApps.isPresent()) {
			AppsEntity existingApps = dbApps.get();
			return existingApps;
		} else {
			return null;
		}

	}

	public AppsEntity findByIdAndTenantId(Long appsId, Long tenantId) {
		return _appsRepository.findByIdAndTenantId(appsId, tenantId);
	}
	
	public AppsEntity findByIdAndCreatorId(Long appsId, Long creatorId) {
		return _appsRepository.findByIdAndCreatorId(appsId, creatorId);
	}
	
	public Page<AppsEntity> findAll(Predicate predicate, Pageable pageable) {

		return _appsRepository.findAll(predicate,pageable);
	}
	
	public AppsEntity findAppByNameInWorkspace(Long workspaceId, String appName, Long tenantId)
	{
		return _appsRepository.findAppByNameInWorkspace(workspaceId, appName, tenantId);
	}

	public WorkspaceEntity getWorkspace(Long appsId, Long tenantId) {

		AppsEntity dbApps= _appsRepository.findByIdAndTenantId(appsId, tenantId);
		if(dbApps !=null) {
			return dbApps.getWorkspace();
		} else {
			return null;
		}
	}
	
	public Page<UserEntity> getAvailableUsersList(Long appId, Long tenantId, Long creatorId, String search, Pageable pageable) {

	    Long workspaceId = _appsRepository.findById(appId).get().getWorkspace().getId();
        return _appsRepository.getAvailableAppuser(appId, workspaceId, tenantId,creatorId, search, pageable);
    }
	
	public Page<UserEntity> getUsersList(Long appId, Long tenantId, String search, Pageable pageable) {

	    Long workspaceId = _appsRepository.findById(appId).get().getWorkspace().getId();
        return _appsRepository.getAppusers(appId, workspaceId, tenantId, search, pageable);
    }
	
	
}
