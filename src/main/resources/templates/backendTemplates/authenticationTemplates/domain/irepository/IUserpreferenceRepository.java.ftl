package [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=IdClass];
</#if>
</#if>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference.[=AuthenticationTable]preference;


@Repository("[=AuthenticationTable?uncap_first]preferenceRepository")
public interface I[=AuthenticationTable]preferenceRepository extends JpaRepository<[=AuthenticationTable]preference, <#if (AuthenticationType!="none" && !UserInput??)>Long<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass]<#else><#list Fields as key,value><#if value.isPrimaryKey!false><#if value.fieldType?lower_case == "long">Long<#elseif value.fieldType?lower_case == "integer">Integer<#elseif value.fieldType?lower_case == "short">Short<#elseif value.fieldType?lower_case == "double">Double<#elseif value.fieldType?lower_case == "string">String</#if></#if></#list></#if></#if>>,QuerydslPredicateExecutor<[=AuthenticationTable]preference> {

}
