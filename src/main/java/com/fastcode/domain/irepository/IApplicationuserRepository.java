package com.fastcode.domain.irepository;

import com.fastcode.domain.model.ApplicationuserId;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import com.fastcode.domain.model.ApplicationuserEntity;
import org.springframework.stereotype.Repository;

@Repository
public interface IApplicationuserRepository extends JpaRepository<ApplicationuserEntity, ApplicationuserId>,QuerydslPredicateExecutor<ApplicationuserEntity> {
   
	@Modifying
	@Query("delete from ApplicationuserEntity u where u.applicationId =?1 and u.userId in ?2")
	void deleteApplicationUsers(Long applicationId, List<Long> userId);
	
}
