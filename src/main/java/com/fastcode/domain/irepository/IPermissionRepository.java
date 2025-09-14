package com.fastcode.domain.irepository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import com.fastcode.domain.model.PermissionEntity;
import org.springframework.stereotype.Repository;

@Repository
public interface IPermissionRepository extends JpaRepository<PermissionEntity, Long>, QuerydslPredicateExecutor<PermissionEntity> {

    @Query("select u from PermissionEntity u where u.name = ?1 and u.organization.id = ?2")
    PermissionEntity findByPermissionNameAndTenantId(String value, Long tenantId);
    
    @Query("select u from PermissionEntity u where u.id = ?1 and u.organization.id = ?2")
    PermissionEntity findByIdAndTenantId(Long id, Long tenantId);
}
