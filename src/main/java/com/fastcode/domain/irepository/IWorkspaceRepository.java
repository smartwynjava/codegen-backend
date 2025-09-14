package com.fastcode.domain.irepository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import com.fastcode.domain.model.WorkspaceEntity;
import org.springframework.stereotype.Repository;

@Repository
public interface IWorkspaceRepository extends JpaRepository<WorkspaceEntity, Long>
    ,QuerydslPredicateExecutor<WorkspaceEntity>,IWorkspaceRepositoryCustom {

	//	@Query("select u from WorkspaceEntity u where u.user.id = ?1")
	//	List<FindWorkspaceByIdOutput> findWorkspaceByCreatorId(Long id);

	@Query("select u from WorkspaceEntity u where u.organization.id = ?1")
	List<WorkspaceEntity> findByTenantId(Long tenantId);
	
	@Query("select u from WorkspaceEntity u where u.id = ?1 and u.organization.id = ?2")
	WorkspaceEntity findByIdAndTenantId(Long id, Long tenantId);
	
	@Query("select u from WorkspaceEntity u where u.name = ?1 and u.organization.id = ?2")
	WorkspaceEntity findByWorkspaceNameAndTenantId(String value, Long tenantId);
}
