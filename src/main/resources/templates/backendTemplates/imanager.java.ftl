package [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import javax.validation.constraints.Positive;
import java.math.BigDecimal;
import java.math.BigInteger;
<#--import [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=EntityClassName];-->
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
<#assign aList = []/>
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && relationValue.eName == AuthenticationTable+ "preference")>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
<#if !aList?seq_contains(relationValue.eName)>
<#if ClassName != relationValue.eName>
import [=PackageName].domain.core<#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]Entity;
<#assign aList = aList + [relationValue.eName]/>
</#if>
</#if>
</#if>
</#if>
</#list>
<#assign acList = []/>
<#list Fields as key,value>
<#if value.isPrimaryKey && value.fieldType?lower_case == "date">
<#if !acList?seq_contains(value.fieldType)>
import java.util.Date;
<#assign acList = acList + [value.fieldType]/>
</#if>
</#if>
</#list>
<#if ClassName == "Rolepermission" || ClassName == AuthenticationTable + "permission" || ClassName == AuthenticationTable + "role">
import java.util.List;
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
</#if>
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;

public interface I[=ClassName]Manager {
   
    [=EntityClassName] create([=EntityClassName] [=InstanceName]);

    void delete([=EntityClassName] [=InstanceName]);

    [=EntityClassName] update([=EntityClassName] [=InstanceName]);

    [=EntityClassName] findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> id</#if>);
    <#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
    <#if AuthenticationFields??>
    <#list AuthenticationFields as authKey,authValue>
	<#if authKey== "UserName">
	
	[=EntityClassName] findBy[=authValue.fieldName?cap_first](String [=authValue.fieldName?uncap_first]);
	<#elseif authKey== "EmailAddress">

	[=EntityClassName] findBy[=authValue.fieldName?cap_first](String emailAddress);
	</#if>
    </#list>
    <#else>
    [=EntityClassName] findByUserName(String userName);
    
	<#if AuthenticationType == "database">
	[=EntityClassName] findByEmailAddress(String emailAddress);
	</#if>
    </#if>
	</#if>
	
    Page<[=EntityClassName]> findAll(Predicate predicate, Pageable pageable);
 
   <#assign bList = []/>
   <#list Relationship as relationKey,relationValue>
   <#if !(ClassName == AuthenticationTable && relationValue.eName == AuthenticationTable+ "preference")>
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
	<#if !bList?seq_contains(relationValue.fName)>
    [=relationValue.eName]Entity get[=relationValue.fName?cap_first](<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=InstanceName]Id</#if>);
   
   <#assign bList = bList + [relationValue.fName]/>
   </#if>
   </#if>
   </#if>
   </#list>
    <#if ClassName == "Rolepermission">
    List<RolepermissionEntity> getRolepermissionsByRoleId(Long roleId);

    <#elseif ClassName == AuthenticationTable + "permission">
    List<[=AuthenticationTable]permissionEntity> get[=AuthenticationTable]permissionsByUserId(<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=AuthenticationTable]Id [=AuthenticationTable?uncap_first]Id<#else><#list AuthPrimaryKeys as key,value>[=value]</#list> id</#if>);

    <#elseif ClassName == AuthenticationTable + "role">
    List<[=AuthenticationTable]roleEntity> get[=AuthenticationTable]rolesByUserId(<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=AuthenticationTable]Id [=AuthenticationTable?uncap_first]Id<#else><#list AuthPrimaryKeys as key,value>[=value]</#list> id</#if>);

    List<[=AuthenticationTable]roleEntity> get[=AuthenticationTable]rolesByRoleId(Long roleId);

    </#if>
    <#if AuthenticationType != "none" && (ClassName == "Role" || ClassName == "Permission")>
 	[=EntityClassName] findBy[=ClassName]Name(String [=ClassName?uncap_first]Name);
 	</#if>
}
