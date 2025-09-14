package com.fastcode.domain.irepository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import com.fastcode.domain.model.AppsEntity;
import org.springframework.stereotype.Repository;

@Repository
public interface IAppsRepository extends JpaRepository<AppsEntity, Long>
		,QuerydslPredicateExecutor<AppsEntity>, IAppsRepositoryCustom {
	
	@Query("select a from AppsEntity a where a.workspace.id= ?1 and a.name=?2 and a.organization.id=?3")
	AppsEntity findAppByNameInWorkspace(Long workspaceId, String appName, Long tenantId);
	
	@Query("select a from AppsEntity a where a.id= ?1 and a.user.id=?2")
	AppsEntity findByIdAndCreatorId(Long appsId, Long creatorId);
	
	@Query("select a from AppsEntity a where a.id= ?1 and a.organization.id=?2")
	AppsEntity findByIdAndTenantId(Long appsId, Long tenantId);

}
