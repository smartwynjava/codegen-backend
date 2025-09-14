package com.fastcode.domain.authorization.userrole;

import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import com.fastcode.domain.model.UserroleEntity;
import com.fastcode.domain.model.UserroleId;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.RoleEntity;

public interface IUserroleManager {
    // CRUD Operations
    public UserroleEntity create(UserroleEntity userrole);

    void delete(UserroleEntity userrole);

    public UserroleEntity update(UserroleEntity userrole);

    public UserroleEntity findById(UserroleId userroleId);
    
    public UserroleEntity findByIdAndTenantId(UserroleId userroleId, Long tenantId);
	
    public Page<UserroleEntity> findAll(Predicate predicate, Pageable pageable);
   
    //User
    public UserEntity getUser(UserroleId userroleId, Long tenantId);
   
    //Role
    public RoleEntity getRole(UserroleId userroleId, Long tenantId);
}
