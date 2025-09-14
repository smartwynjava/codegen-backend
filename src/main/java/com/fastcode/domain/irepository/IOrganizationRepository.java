package com.fastcode.domain.irepository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import com.fastcode.domain.model.OrganizationEntity;

public interface IOrganizationRepository extends JpaRepository<OrganizationEntity, Long>, QuerydslPredicateExecutor<OrganizationEntity> {

	OrganizationEntity findByName(String name);
}
