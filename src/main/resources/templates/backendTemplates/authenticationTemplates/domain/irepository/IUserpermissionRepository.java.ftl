package [=PackageName].domain.irepository;

import [=PackageName].domain.model.[=AuthenticationTable]permissionId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
import [=PackageName].domain.model.[=AuthenticationTable]permissionEntity;
<#if History>
import org.javers.spring.annotation.JaversSpringDataAuditable;

@JaversSpringDataAuditable
</#if>
@Repository("[=AuthenticationTable?uncap_first]permissionRepository")
public interface I[=AuthenticationTable]permissionRepository extends JpaRepository<[=AuthenticationTable]permissionEntity, [=AuthenticationTable]permissionId>,QuerydslPredicateExecutor<[=AuthenticationTable]permissionEntity> {
   
}
