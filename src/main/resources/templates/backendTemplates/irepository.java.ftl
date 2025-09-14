package [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role" || ClassName == AuthenticationTable+"preference" || ClassName == "Tokenverification" || ClassName == "Jwtentity")>.authorization</#if>.[=ClassName?lower_case];

<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
<#list Relationship as relationKey, relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName == "Dashboard" || relationValue.eName == "Dashboardversion" || relationValue.eName == "Report" || relationValue.eName == "Reportversion" || relationValue.eName == "Tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
<#if relationValue.relation == "OneToMany">
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]; 
</#if>
</#if>
</#list>
import java.util.*;
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=EntityClassName];
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;

<#if History>
<#if ExcludeEntitiesAudit?? && !ExcludeEntitiesAudit?seq_contains(ClassName)>
import org.javers.spring.annotation.JaversSpringDataAuditable;

@JaversSpringDataAuditable
</#if>
</#if>
@Repository("[=ClassName?uncap_first]Repository")
public interface I[=ClassName]Repository extends JpaRepository<[=EntityClassName], <#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list></#if>>,QuerydslPredicateExecutor<[=EntityClassName]> {

<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>
<#if AuthenticationFields??>
	<#list AuthenticationFields as authKey,authValue>
	<#if authKey== "UserName">
    @Query("select u from [=EntityClassName] u where u.[=authValue.fieldName?uncap_first] = ?1")
    [=EntityClassName] findBy[=authValue.fieldName?cap_first]IgnoreCase(String value);  

    <#elseif authKey== "EmailAddress">
    [=EntityClassName] findBy[=authValue.fieldName?cap_first]IgnoreCase(String emailAddress);
    
  </#if>
    </#list> 
<#else>    
 	@Query("select u from [=EntityClassName] u where u.userName = ?1")
    [=EntityClassName] findByUserNameIgnoreCase(String value);  
    
	<#if AuthenticationType == "database">
    [=EntityClassName] findByEmailAddressIgnoreCase(String emailAddress);
    
    </#if>
</#if>
</#if>
<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && (ClassName == "Role" || ClassName == "Permission")>
	@Query("select u from [=EntityClassName] u where u.name = ?1")
    [=EntityClassName] findBy[=ClassName]Name(String value);
    
    <#if ClassName == "Role" && AuthenticationType == "ldap">
	@Query("select u from [=EntityClassName] u where upper(u.name) = ?1")
    [=EntityClassName] findBy[=EntityClassName]NameIgnoreCase(String value);
    </#if>
    
 </#if>
    <#if ClassName == "Rolepermission">
    List<Rolepermission> findByRoleId(Long value);

    <#elseif ClassName == AuthenticationTable + "permission">
    List<[=AuthenticationTable]permission> findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=value] [=AuthenticationTable?uncap_first][=key?cap_first],<#else>[=value] [=AuthenticationTable?uncap_first][=key?cap_first]</#if></#list></#if>);

    <#elseif ClassName == AuthenticationTable + "role">
    List<[=AuthenticationTable]role> findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=value] [=AuthenticationTable?uncap_first][=key?cap_first],<#else>[=value] [=AuthenticationTable?uncap_first][=key?cap_first]</#if></#list></#if>);

    List<[=AuthenticationTable]role> findByRoleId(Long roleId);
    </#if>
    
	<#list Relationship as relationKey,relationValue>
	<#if relationValue.relation == "OneToMany" || (relationValue.relation == "OneToOne" && relationValue.isParent)>
	<#assign i=relationValue.joinDetails?size> 
    <#if !CompositeKeyClasses?seq_contains(relationValue.cName)>
  	<#list relationValue.joinDetails as joinDetails>
  	<#if joinDetails.joinEntityName == relationValue.eName>
    <#if joinDetails.isUniqueFk && joinDetails.joinColumn??>
    <#if joinDetails.referenceColumnType??>
  	@Query("select a from [=relationValue.cName] a where a.[=joinDetails.referenceColumn]=?1")
  	Optional<[=relationValue.cName]> findBy[=joinDetails.methodName?cap_first]([=joinDetails.referenceColumnType] s);
  	
  	</#if>
    </#if>
    </#if>
    </#list>
    <#else>
    <#--
    <#if relationValue.relation == "OneToMany" || relationValue.relation == "OneToOne">
    <#if relationValue.isParent>
    <#list relationValue.joinDetails as joinDetails>
  	//[=relationValue.cName] -- [=relationValue.relation] -- [=relationValue.eName]
  	 @Query("select a from [=relationValue.cName] a where a.[=joinDetails.joinColumn]=?1")
     Optional<[=relationValue.cName]> findBy[=joinDetails.methodName?cap_first]([=relationValue.cName]Id s); 
    </#list>
  	</#if>
	</#if>
	  -->
 	</#if>
	</#if>
	</#list>
}
