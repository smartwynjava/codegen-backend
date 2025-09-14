package [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import java.util.Optional;
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;
import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

<#--import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=EntityClassName];-->
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
<#assign aList = []/>
<#assign cList = []/>
<#list Relationship as relationKey,relationValue>
<#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName ?lower_case== "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
<#if ClassName != relationValue.eName>
<#if !aList?seq_contains(relationValue.eName)>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].I[=relationValue.eName]Repository;
<#assign aList = aList + [relationValue.eName]/>
</#if>
</#if>
</#if>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
<#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
<#if !cList?seq_contains(relationValue.eName)>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (relationValue.eName == AuthenticationTable || relationValue.eName== "Role" ||relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]Entity;
<#assign cList = cList + [relationValue.eName]/>
</#if>
</#if>
</#if>
</#list>
<#--import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].I[=ClassName]Repository;-->
import com.querydsl.core.types.Predicate;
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

@Component("[=ClassName?uncap_first]Manager")
@RequiredArgsConstructor
public class [=ClassName]Manager implements I[=ClassName]Manager {

    @Qualifier("[=ClassName?uncap_first]Repository")
	@NonNull protected final  I[=ClassName]Repository  _[=InstanceName]Repository;
	<#assign fList = []/>
    <#list Relationship as relationKey,relationValue>
    <#if !(ClassName == AuthenticationTable && (relationValue.eName?lower_case == "dashboard" || relationValue.eName?lower_case == "dashboardversion" || relationValue.eName?lower_case == "report" || relationValue.eName?lower_case == "reportversion" || relationValue.eName?lower_case == "tokenverification" || relationValue.eName == AuthenticationTable + "preference"))>
    <#if !fList?seq_contains(relationValue.eName)>
    <#if ClassName != relationValue.eName>

	 @Qualifier("[=relationValue.eName?uncap_first]Repository")
	 @NonNull protected final  I[=relationValue.eName]Repository  _[=relationValue.eName?lower_case]Repository;
	<#assign fList = fList + [relationValue.eName]/>
    </#if>
    </#if>
    </#if>
    </#list>

	public [=EntityClassName] create([=EntityClassName] [=InstanceName]) {

		return _[=InstanceName]Repository.save([=InstanceName]);
	}

	public void delete([=EntityClassName] [=InstanceName]) {

		_[=InstanceName]Repository.delete([=InstanceName]);	
	}

	public [=EntityClassName] update([=EntityClassName] [=InstanceName]) {

		return _[=InstanceName]Repository.save([=InstanceName]);
	}

	public [=EntityClassName] findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>) {
    	Optional<[=EntityClassName]> db[=ClassName]= _[=InstanceName]Repository.findById([=IdClass?uncap_first]);
		return db[=ClassName].orElse(null);

	}
	
	<#if (AuthenticationType == "database" || UserOnly) && ClassName == AuthenticationTable>
	<#if AuthenticationFields??>
	<#list AuthenticationFields as authKey,authValue>
	<#if authKey== "UserName">
	public [=EntityClassName] findBy[=authValue.fieldName?cap_first](String [=authValue.fieldName?uncap_first]) {
		return  _[=InstanceName]Repository.findBy[=authValue.fieldName?cap_first]([=authValue.fieldName?uncap_first]);
	}

	<#elseif authKey== "EmailAddress">
	public [=EntityClassName] findBy[=authValue.fieldName?cap_first](String emailAddress) {
		return  _[=InstanceName]Repository.findBy[=authValue.fieldName?cap_first](emailAddress);
	}
	
	</#if>
    </#list>
    <#else>
    public [=EntityClassName] findByUserName(String userName) {
		return  _[=InstanceName]Repository.findByUserName(userName);
	}
	
<#if AuthenticationType == "database">
	public [=EntityClassName] findByEmailAddress(String emailAddress) {
		return  _[=InstanceName]Repository.findByEmailAddress(emailAddress);
	}
	</#if>
    </#if>
    </#if>

	public Page<[=EntityClassName]> findAll(Predicate predicate, Pageable pageable) {

		return _[=InstanceName]Repository.findAll(predicate,pageable);
	}
	
   <#list Relationship as relationKey,relationValue>
   <#if !(ClassName == AuthenticationTable && relationValue.eName == AuthenticationTable+ "preference")>
  <#if relationValue.relation == "ManyToOne"|| relationValue.relation == "OneToOne">
	public [=relationValue.eName]Entity get[=relationValue.fName?cap_first](<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>) {
		
		Optional<[=EntityClassName]> db[=ClassName]= _[=InstanceName]Repository.findById([=IdClass?uncap_first]);
		if(db[=ClassName].isPresent()) {
			[=EntityClassName] existing[=ClassName] = db[=ClassName].get();
		    return existing[=ClassName].get[=relationValue.fName?cap_first]();
		} else {
		    return null;
		}
	}
	
	</#if>
    </#if>
  </#list>
	<#if ClassName == "Rolepermission">
	public List<RolepermissionEntity> getRolepermissionsByRoleId(Long roleId) {
		return _rolepermissionRepository.findByRoleId(roleId);
	}

	<#elseif ClassName == AuthenticationTable + "permission">
	public List<[=AuthenticationTable]permissionEntity> get[=AuthenticationTable]permissionsByUserId(<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=AuthenticationTable]Id [=AuthenticationTable?uncap_first]Id<#else><#list AuthPrimaryKeys as key,value>[=value]</#list> id</#if>) {
		return _[=AuthenticationTable?uncap_first]permissionRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>id<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first]Id.get[=key?cap_first](),<#else>[=AuthenticationTable?uncap_first]Id.get[=key?cap_first]()</#if></#list><#else>id</#if></#if>);
	}

	<#elseif ClassName == AuthenticationTable + "role">
	public List<[=AuthenticationTable]roleEntity> get[=AuthenticationTable]rolesByUserId(<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>[=AuthenticationTable]Id [=AuthenticationTable?uncap_first]Id<#else><#list AuthPrimaryKeys as key,value>[=value]</#list> id</#if>) {
		return _[=AuthenticationTable?uncap_first]roleRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>id<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first]Id.get[=key?cap_first](),<#else>[=AuthenticationTable?uncap_first]Id.get[=key?cap_first]()</#if></#list><#else>id</#if></#if>);
	}

	public List<[=AuthenticationTable]roleEntity> get[=AuthenticationTable]rolesByRoleId(Long roleId) {
		return _[=AuthenticationTable?uncap_first]roleRepository.findByRoleId(roleId);
	}

	</#if>
    <#if AuthenticationType != "none" && (ClassName == "Role" || ClassName == "Permission")>
 	public [=EntityClassName] findBy[=ClassName]Name(String [=ClassName?uncap_first]Name) {
        return _[=ClassName?uncap_first]Repository.findBy[=ClassName]Name([=ClassName?uncap_first]Name);
    }
    
 	</#if>
}
