package com.fastcode.domain.irepository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;

import com.fastcode.domain.model.CoderOrganizationConfigurationEntity;

@Repository
public interface ICoderOrganizationConfigurationRepository extends JpaRepository<CoderOrganizationConfigurationEntity, Long>,QuerydslPredicateExecutor<CoderOrganizationConfigurationEntity> {

}
