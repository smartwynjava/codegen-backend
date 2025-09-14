package [=PackageName].domain.irepository;

import [=PackageName].domain.model.[=AuthenticationTable]roleId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
import java.util.List;
import [=PackageName].domain.model.[=AuthenticationTable]roleEntity;
<#if History>
import org.javers.spring.annotation.JaversSpringDataAuditable;

@JaversSpringDataAuditable
</#if>
@Repository("[=AuthenticationTable?uncap_first]roleRepository")
public interface I[=AuthenticationTable]roleRepository extends JpaRepository<[=AuthenticationTable]roleEntity, [=AuthenticationTable]roleId>,QuerydslPredicateExecutor<[=AuthenticationTable]roleEntity> {

    <#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select e from [=AuthenticationTable]roleEntity e where e.userId = ?1")
	List<[=AuthenticationTable]roleEntity> findBy[=AuthenticationTable]Id(Long userId);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select e from [=AuthenticationTable]roleEntity e where <#list PrimaryKeys as key,value>e.[=AuthenticationTable?uncap_first][=key?cap_first]=?[=i]<#assign i = i + 1><#sep> and </#list>")
	List<[=AuthenticationTable]roleEntity> findBy[=AuthenticationTable]Id(<#list PrimaryKeys as key,value>[=value?cap_first] [=key?uncap_first]<#sep>, </#list>);
	</#if>
		
	@Query("select e from [=AuthenticationTable]roleEntity e where e.roleId = ?1")
	List<[=AuthenticationTable]roleEntity> findByRoleId(Long roleId);
	

}
