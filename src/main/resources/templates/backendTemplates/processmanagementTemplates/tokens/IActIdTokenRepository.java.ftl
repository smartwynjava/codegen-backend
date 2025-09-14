package [=PackageName].domain.irepository;

import [=PackageName].domain.processmanagement.tokens.ActIdTokenEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.data.rest.core.annotation.RepositoryRestResource;

<#if History>
import org.javers.spring.annotation.JaversSpringDataAuditable;

@JaversSpringDataAuditable
</#if>
@RepositoryRestResource(collectionResourceRel = "tokens", path = "tokens")
public interface IActIdTokenRepository extends JpaRepository<ActIdTokenEntity, String>, QuerydslPredicateExecutor<ActIdTokenEntity> {

}
