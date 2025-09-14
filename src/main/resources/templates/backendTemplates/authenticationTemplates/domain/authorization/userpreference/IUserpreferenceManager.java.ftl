package [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference;

import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference.[=AuthenticationTable]preference;
<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=IdClass];
</#if>
</#if>
import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface I[=AuthenticationTable]preferenceManager {
   
    [=AuthenticationTable]preference create([=AuthenticationTable]preference [=AuthenticationTable?lower_case]preference);

    void delete([=AuthenticationTable]preference [=AuthenticationTable?lower_case]preference);

    [=AuthenticationTable]preference update([=AuthenticationTable]preference [=AuthenticationTable?lower_case]preference);
    <#if (AuthenticationType!="none" && !UserInput??)>
    
    [=AuthenticationTable]preference findById(Long id);
    <#elseif AuthenticationType!="none" && UserInput??>
    
    [=AuthenticationTable]preference findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType] </#if></#list> id</#if>);
    </#if>
    
    Page<[=AuthenticationTable]preference> findAll(Predicate predicate, Pageable pageable);
  
}


