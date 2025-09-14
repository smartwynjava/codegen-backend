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
public class IAppsRepositoryCustomImpl implements IAppsRepositoryCustom{

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	public Page<UserEntity> getAvailableAppuser(Long applicationId,Long workspaceId, Long tenantId, Long creatorId, String search, Pageable pageable) {
//		String qlString =	"SELECT * FROM sample.user e WHERE e.id NOT IN ( "
//				+ "SELECT applicationuser.user_id FROM sample.applicationuser "
//				+ "WHERE applicationuser.application_id = :applicationId "
//				+ "AND applicationuser.revoked IS NOT TRUE "
//				+ "UNION SELECT workspaceuser.user_id FROM sample.workspaceuser "
//				+ "WHERE workspaceuser.workspace_id = :workspaceId AND NOT EXISTS ( " 
//				+ "SELECT 1 FROM sample.applicationuser WHERE (applicationuser.application_id = :applicationId "
//				+ "AND applicationuser.revoked IS TRUE) AND (workspaceuser.user_id = applicationuser.user_id))) " 
//				+ "AND e.tenant_id = :tenantId "
//				//		UNION		"SELECT u.id FROM sample.user u WHERE EXISTS ( " + 
//				//				"SELECT 1 FROM sample.userrole WHERE(userrole.role_id = ( " + 
//				//				"SELECT role.id FROM sample.role WHERE role.name = 'ROLE_Admin')) AND (u.id = userrole.user_id)))"
//				+ "AND (:search is null OR e.user_name ilike :search)";
		String qlString =	"" +
				"SELECT * FROM sample.user u " + 
				"WHERE id not in " + 
				"(SELECT applicationuser.user_id " + 
				"FROM sample.applicationuser " + 
				"WHERE applicationuser.application_id = :applicationId " + 
				"AND applicationuser.revoked IS false " + 
				"UNION SELECT a.creator_id " +
				"FROM sample.apps a " +
				"WHERE a.creator_id = :creatorId " +
				"UNION SELECT u2.id " + 
				"FROM sample.user u2, " + 
				"sample.userrole ur2, " + 
				"sample.role r2, " + 
				"sample.rolepermission rp2, " +  
				"sample.permission p2 " + 
				"WHERE u2.id = ur2.user_id " + 
				"AND r2.id = ur2.role_id " + 
				"AND r2.id = rp2.role_id " + 
				"AND p2.id = rp2.permission_id " + 
				"AND p2.name = 'VIEW_NON_CREATED_NON_ASSIGNED_APP' " + 
				") "+
				"AND u.tenant_id = :tenantId "+
				"AND (:search is null OR u.user_name ilike :search)";

		Query query = entityManager.createNativeQuery(qlString, UserEntity.class)
				.setParameter("applicationId", applicationId)
				.setParameter("tenantId", tenantId)
				.setParameter("creatorId", creatorId)
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());
		List results = query.getResultList();
		int totalRows = results.size();

		Page<UserEntity> result = new PageImpl<UserEntity>(results, pageable, totalRows);

		return result;
	}

	@Override
	public Page<UserEntity> getAppusers(Long applicationId,Long workspaceId,Long tenantId, String search, Pageable pageable) {


//		String qlString =	"SELECT * FROM sample.user e WHERE"
//				//				+ " e.id NOT IN ( SELECT u.id FROM sample.user u WHERE EXISTS ( " + 
//				//				"SELECT 1 FROM sample.userrole WHERE(userrole.role_id = ( " + 
//				//				"SELECT role.id FROM sample.role WHERE role.name = 'ROLE_Admin')) AND (u.id = userrole.user_id))) "
//				//				+ "AND"
//				+ " e.id IN ( " + 
//				"SELECT applicationuser.user_id FROM sample.applicationuser WHERE applicationuser.application_id = :applicationId AND applicationuser.revoked IS NOT TRUE " + 
//				"UNION SELECT workspaceuser.user_id FROM sample.workspaceuser WHERE workspaceuser.workspace_id = :workspaceId AND NOT EXISTS ( " + 
//				"SELECT 1 FROM sample.applicationuser WHERE( applicationuser.application_id = :applicationId AND applicationuser.revoked IS TRUE ) " + 
//				"AND (workspaceuser.user_id = applicationuser.user_id))) " +
//				"AND e.tenant_id = :tenantId " +
//				"AND (:search is null OR e.user_name ilike :search)";
//		String qlString =	""
//				+ "SELECT * "
//				+ "FROM sample.user u "
//				+ "WHERE id not in "
//				+ "    (SELECT applicationuser.user_id "
//				+ "     FROM sample.applicationuser "
//				+ "     WHERE applicationuser.application_id = :applicationId "
//				+ "       AND applicationuser.revoked IS TRUE "
//				+ "     UNION SELECT u2.id "
//				+ "     FROM sample.user u2, "
//				+ "          sample.userrole ur2, "
//				+ "          sample.role r2, "
//				+ "          sample.rolepermission rp2, "
//				+ "          sample.permission p2 "
//				+ "     WHERE u2.id = ur2.user_id "
//				+ "       AND r2.id = ur2.role_id "
//				+ "       AND r2.id = rp2.role_id "
//				+ "       AND p2.id = rp2.permission_id "
//				+ "       AND p2.name = 'VIEW_NON_CREATED_NON_ASSIGNED_APP') "
//				+ "  AND u.tenant_id = :tenantId "
//				+ "  AND (:search is null OR u.user_name ilike :search)";
		String qlString = ""
				+ "SELECT * "
				+ "FROM sample.user u "
				+ "WHERE id in "
				+ " (SELECT applicationuser.user_id "
				+ " FROM sample.applicationuser "
				+ " WHERE applicationuser.application_id = :applicationId "
				+ " AND applicationuser.revoked IS FALSE ) "
				+ " AND u.tenant_id = :tenantId "
				+ " AND (:search is null OR u.user_name ilike :search)";

		Query query = entityManager.createNativeQuery(qlString, UserEntity.class)
				.setParameter("applicationId",applicationId)
				.setParameter("tenantId", tenantId)
//				.setParameter("workspaceId",workspaceId)
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());
		List results = query.getResultList();
		int totalRows = results.size();

		Page<UserEntity> result = new PageImpl<UserEntity>(results, pageable, totalRows);

		return result;
	}

}

