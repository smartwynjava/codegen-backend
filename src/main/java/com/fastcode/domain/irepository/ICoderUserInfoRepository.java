package com.fastcode.domain.irepository;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;

import com.fastcode.domain.model.CoderUserInfoEntity;

@Repository
public interface ICoderUserInfoRepository extends JpaRepository<CoderUserInfoEntity, Long>,QuerydslPredicateExecutor<CoderUserInfoEntity> {

}
