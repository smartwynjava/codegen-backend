package [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=IdClassName?lower_case].[=IdClass];
</#if>
import org.springframework.data.domain.Pageable;
<#if AuthenticationType != "none" && (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=ClassName];
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case]preference.[=ClassName]preference;
</#if>
<#assign fList = []/>
<#list Relationship as relationKey,relationValue>
<#if !fList?seq_contains(relationValue.eName)>
<#if relationValue.relation == "ManyToOne" >
<#assign i= relationValue.joinDetails?size>
<#if i!=0 && i!=1>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName]Id;
</#if>
</#if>
<#assign fList = fList + [relationValue.eName]/>
</#if>
</#list>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none"  && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].dto.*;
import [=CommonModulePackage].search.SearchCriteria;
import java.net.MalformedURLException;
import java.util.*;
import java.math.BigDecimal;
import java.math.BigInteger;

public interface I[=ClassName]AppService {
	
	//CRUD Operations
	Create[=ClassName]Output create(Create[=ClassName]Input [=ClassName?lower_case]);

    void delete(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> id</#if>);

    Update[=ClassName]Output update(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> id</#if>, Update[=ClassName]Input input);

    Find[=ClassName]ByIdOutput findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> id</#if>);

    <#if FileFieldsMap?? && FileFieldsMap?size gt 0>
    byte[] downloadFile(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> id</#if>, String fieldName);
    </#if>

    List<Find[=ClassName]ByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;
	<#if AuthenticationType != "none" && (ClassName == "Role" || ClassName == "Permission")>
	
 	Find[=ClassName]ByNameOutput findBy[=ClassName]Name(String [=ClassName?uncap_first]Name);
	</#if>
	<#if (AuthenticationType == "database" || UserOnly) && ClassName == "Rolepermission">
	
	void deleteUserTokens(Long roleId);
	</#if>
    <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
    
   	[=ClassName]preference createDefault[=ClassName]Preference([=ClassName] [=ClassName?uncap_first]);
   	
   	void updateTheme([=ClassName] [=ClassName?uncap_first], String theme);
   	
   	void updateLanguage([=ClassName] [=ClassName?uncap_first], String language);
    <#if AuthenticationType == "database">
    
    void update[=ClassName]Data(Find[=ClassName]WithAllFieldsByIdOutput [=ClassName?uncap_first]);
	
	[=ClassName]Profile update[=ClassName]Profile(Find[=ClassName]WithAllFieldsByIdOutput [=ClassName?uncap_first], [=ClassName]Profile [=ClassName?uncap_first]Profile);
	
	Find[=ClassName]WithAllFieldsByIdOutput findWithAllFieldsById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=IdClass?uncap_first]</#if>);
	</#if>
	
	[=ClassName]Profile getProfile(Find[=ClassName]ByIdOutput user);
	 
	[=ClassName] get[=AuthenticationTable]();
	<#if AuthenticationFields??>
	<#list AuthenticationFields as authKey,authValue>
	<#if authKey== "UserName">
	
	Find[=ClassName]By[=authValue.fieldName?cap_first]Output findBy[=authValue.fieldName?cap_first](String [=authValue.fieldName?uncap_first]);
	<#elseif authKey== "EmailAddress">
	
	Find[=ClassName]By[=AuthenticationFields.UserName.fieldName?cap_first]Output findBy[=authValue.fieldName?cap_first](String emailAddress);
	</#if>
    </#list>
    <#else>
    
	Find[=ClassName]ByNameOutput findByUserName(String userName);
    <#if AuthenticationType == "database">
    
	Find[=ClassName]ByNameOutput findByEmailAddress(String emailAddress);
    </#if>
    </#if>
	</#if>
	<#list Relationship as relationKey, relationValue>
    <#if !(ClassName == AuthenticationTable && relationValue.eName == AuthenticationTable+ "preference")>
    <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
	//Relationship Operations
	</#if>
	</#if>
    </#list>
    <#list Relationship as relationKey, relationValue>
    <#if !(ClassName == AuthenticationTable && relationValue.eName == AuthenticationTable+ "preference")>
    <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
    
    Get[=relationValue.eName]Output get[=relationValue.fName?cap_first](<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=IdClass?uncap_first]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=InstanceName]id</#if>);
    </#if>
    </#if>
    </#list>
    
    //Join Column Parsers
    <#if CompositeKeyClasses?seq_contains(ClassName)>
    
	[=IdClass] parse[=ClassName]Key(String keysString);
	</#if>
    <#list Relationship as relationKey,relationValue>
    <#if !(ClassName == AuthenticationTable && relationValue.eName == "Tokenverification")>
	<#if relationValue.relation == "OneToMany">

	Map<String,String> parse[=relationValue.fName?cap_first]JoinColumn(String keysString);
	</#if>
	</#if>
	</#list>
}
