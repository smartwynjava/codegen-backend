package com.fastcode.domain.irepository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;

import com.fastcode.domain.model.TaskEntity;
import org.springframework.stereotype.Repository;

@Repository
public interface ITaskRepository extends JpaRepository<TaskEntity, Long>,QuerydslPredicateExecutor<TaskEntity> {

    @Query("select t from TaskEntity t where t.id = ?1 and t.organization.id = ?2")
    TaskEntity findByIdAndTenantId(Long id, Long tenantId);
}
