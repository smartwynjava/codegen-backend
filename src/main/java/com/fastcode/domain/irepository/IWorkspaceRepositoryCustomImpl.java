package com.fastcode.domain.irepository;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import com.fastcode.domain.model.UserEntity;

@Repository
@SuppressWarnings({"unchecked", "rawtypes"})
public class IWorkspaceRepositoryCustomImpl implements IWorkspaceRepositoryCustom{

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	public Page<UserEntity> getAvailableWorkspaceusersList(Long workspaceId,Long tenantId, String search, Pageable pageable) {
		String qlString = "SELECT * FROM sample.user e WHERE" + 
//				"	e.id NOT IN (" + 
//				"		SELECT u.id FROM sample.user u WHERE EXISTS (" + 
//				"			SELECT 1 FROM sample.userrole WHERE(" + 
//				"					userrole.role_id = (" + 
//				"						SELECT role.id FROM sample.role" + 
//				"							WHERE role.name = 'ROLE_Admin')" + 
//				"						)" + 
//				"				AND (" + 
//				"					u.id = userrole.user_id" + 
//				"				)" + 
//				"			)" + 
//				"		)" + 
//				"	AND" + 
				"	e.id NOT IN (" + 
				"		SELECT user_id FROM sample.workspaceuser WHERE workspace_id = :workspaceId" + 
				"	) AND e.tenant_id = :tenantId " + 
				"	AND " + 
				"	(:search is null OR e.user_name ilike :search)";
		
		Query query = entityManager.createNativeQuery(qlString, UserEntity.class)
				.setParameter("workspaceId",workspaceId)
				.setParameter("tenantId",tenantId)
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());
		List results = query.getResultList();
		int totalRows = results.size();

		Page<UserEntity> result = new PageImpl<UserEntity>(results, pageable, totalRows);

		return result;
	}

	@Override
	public Page<UserEntity> getWorkspaceusersList(Long workspaceId, Long tenantId, String search, Pageable pageable) {
		String qlString = "SELECT * FROM sample.user e WHERE" + 
//				"	e.id NOT IN (" + 
//				"		SELECT u.id FROM sample.user u WHERE EXISTS (" + 
//				"			SELECT 1 FROM sample.userrole WHERE(" + 
//				"					userrole.role_id = (" + 
//				"						SELECT role.id FROM sample.role" + 
//				"							WHERE role.name = 'ROLE_Admin')" + 
//				"						)" + 
//				"				AND (" + 
//				"					u.id = userrole.user_id" + 
//				"				)" + 
//				"			)" + 
//				"		)" + 
//				"	AND" + 
				"	e.id IN (" + 
				"		SELECT user_id FROM sample.workspaceuser WHERE workspace_id = :workspaceId" + 
				"	) AND e.tenant_id = :tenantId " + 
				"	AND " + 
				"	(:search is null OR e.user_name ilike :search)";
		Query query = entityManager.createNativeQuery(qlString, UserEntity.class)
				.setParameter("workspaceId",workspaceId)
				.setParameter("tenantId", tenantId)
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());

		List results = query.getResultList();
		int totalRows = results.size();

		Page<UserEntity> result = new PageImpl<UserEntity>(results, pageable, totalRows);

		return result;
	}

}
