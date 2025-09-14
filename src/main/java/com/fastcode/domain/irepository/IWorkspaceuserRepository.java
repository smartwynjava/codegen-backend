package com.fastcode.domain.irepository;

import com.fastcode.domain.model.WorkspaceuserEntity;
import com.fastcode.domain.model.WorkspaceuserId;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface IWorkspaceuserRepository extends JpaRepository<WorkspaceuserEntity, WorkspaceuserId>,QuerydslPredicateExecutor<WorkspaceuserEntity> {

	@Modifying
	@Query("delete from WorkspaceuserEntity u where u.workspaceId =?1 and u.userId in ?2")
	void deleteWorkspaceUsers(Long workspaceId, List<Long> userId);
	
}
