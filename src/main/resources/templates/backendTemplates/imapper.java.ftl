package [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case];

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;
<#list Relationship as relationKey, relationValue>
<#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (relationValue.eName == AuthenticationTable || relationValue.eName == "Role" || relationValue.eName == "Permission" || relationValue.eName == "Rolepermission" || relationValue.eName == AuthenticationTable+"permission" || relationValue.eName == AuthenticationTable+"role" || relationValue.eName == AuthenticationTable+"preference")>.authorization</#if>.[=relationValue.eName?lower_case].[=relationValue.eName];
</#if>
</#list>
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].dto.*;
import [=PackageName]<#if ClassName == "File">.addons.docmgmt.domain<#else>.domain.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].[=ClassName];
import java.math.BigDecimal;
import java.math.BigInteger;
import java.time.*;

@Mapper(componentModel = "spring")
public interface I[=ClassName]Mapper {
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinColumn?? >
   <#if joinDetails.joinEntityName == relationValue.eName && (joinDetails.joinColumn?lower_case == relationValue.fName?lower_case || joinDetails.joinColumn?lower_case == relationValue.fName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1))>
   @Mappings({
   <#break> 
   </#if>
   </#if>
   </#list> 
   </#if>
   </#if> 
   </#list> 
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinColumn?? >
  <#if joinDetails.joinEntityName == relationValue.eName && (joinDetails.joinColumn?lower_case == relationValue.fName?lower_case || joinDetails.joinColumn?lower_case == relationValue.fName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1))>
   @Mapping(source = "[=ClassName?uncap_first]Dto.<#if joinDetails.joinColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.joinColumn?cap_first]<#else>[=joinDetails.joinColumn?uncap_first]</#if>", target = "[=relationValue.fName].<#if joinDetails.referenceColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.referenceColumn?cap_first]<#else>[=joinDetails.referenceColumn?uncap_first]</#if>"),                   
   </#if>
   </#if>
   </#list>
   </#if> 
   </#if> 
   </#list> 
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinColumn?? >
   <#if joinDetails.joinEntityName == relationValue.eName && (joinDetails.joinColumn?lower_case == relationValue.fName?lower_case || joinDetails.joinColumn?lower_case == relationValue.fName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1))>
   })
   <#break> 
   </#if>
   </#if>
   </#list> 
   </#if>
   </#if> 
   </#list> 
   [=EntityClassName] create[=ClassName]InputTo[=ClassName](Create[=ClassName]Input [=ClassName?uncap_first]Dto);
   <#if ClassName == "Rolepermission">
   
   @Mappings({ 
   @Mapping(source = "permission.displayName", target = "permissionDescriptiveField"),                   
   @Mapping(source = "permission.id", target = "permissionId"),                   
   @Mapping(source = "role.displayName", target = "roleDescriptiveField"),                   
   @Mapping(source = "role.id", target = "roleId"),                   
   }) 
   CreateRolepermissionOutput rolepermissionToCreateRolepermissionOutput(Rolepermission entity);
   <#elseif ClassName == AuthenticationTable + "permission">
   
   @Mappings({ 
   <#if (AuthenticationType!="none" && !UserInput??)>                 
   @Mapping(source = "[=AuthenticationTable?uncap_first].id", target = "[=AuthenticationTable?uncap_first]Id"),  
   <#elseif AuthenticationType!="none" && UserInput??>
   <#if AuthPrimaryKeys??>
   <#list AuthPrimaryKeys as key,value>
   @Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "[=AuthenticationTable?uncap_first][=key?cap_first]"),  
   </#list>
   </#if>
   </#if> 
   <#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   @Mapping(source = "[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "<#if DescriptiveField[AuthenticationTable].description?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].description?cap_first]<#else>[=DescriptiveField[AuthenticationTable].description?uncap_first]</#if>"),  
   <#else>
   <#if AuthenticationFields??>
   <#list AuthenticationFields as authKey,authValue>
   <#if authKey== "UserName">
   @Mapping(source = "[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "[=AuthenticationTable?uncap_first]DescriptiveField"),
   </#if>
   </#list>
   <#else>
   @Mapping(source = "[=AuthenticationTable?uncap_first].userName", target = "[=AuthenticationTable?uncap_first]DescriptiveField"),
   </#if>
   </#if>          
   @Mapping(source = "permission.name", target = "permissionDescriptiveField"),                   
   @Mapping(source = "permission.id", target = "permissionId")                   
   }) 
   Create[=AuthenticationTable]permissionOutput [=AuthenticationTable?uncap_first]permissionToCreate[=AuthenticationTable]permissionOutput([=AuthenticationTable]permission entity);
   <#elseif ClassName == AuthenticationTable + "role">
   
   @Mappings({ 
   <#if (AuthenticationType!="none" && !UserInput??)>                  
   @Mapping(source = "[=AuthenticationTable?uncap_first].id", target = "[=AuthenticationTable?uncap_first]Id"),  
   <#elseif AuthenticationType!="none" && UserInput??>
   <#if AuthPrimaryKeys??>
   <#list AuthPrimaryKeys as key,value>
   @Mapping(source = "[=AuthenticationTable?uncap_first].<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "[=AuthenticationTable?uncap_first][=key?cap_first]"),  
   </#list>
   </#if>
   </#if> 
   <#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   @Mapping(source = "[=AuthenticationTable?uncap_first].<#if DescriptiveField[AuthenticationTable].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].fieldName?cap_first]<#else>[=DescriptiveField[AuthenticationTable].fieldName?uncap_first]</#if>", target = "<#if DescriptiveField[AuthenticationTable].description?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[AuthenticationTable].description?cap_first]<#else>[=DescriptiveField[AuthenticationTable].description?uncap_first]</#if>"),  
   <#else>
   <#if AuthenticationFields??>
   <#list AuthenticationFields as authKey,authValue>
   <#if authKey== "UserName">
   @Mapping(source = "[=AuthenticationTable?uncap_first].<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "[=AuthenticationTable?uncap_first]DescriptiveField"),
   </#if>
   </#list>
   <#else>
   @Mapping(source = "[=AuthenticationTable?uncap_first].userName", target = "[=AuthenticationTable?uncap_first]DescriptiveField"),
   </#if>
   </#if>          
   @Mapping(source = "role.displayName", target = "roleDescriptiveField"),                   
   @Mapping(source = "role.id", target = "roleId")                   
   }) 
   Create[=AuthenticationTable]roleOutput [=AuthenticationTable?uncap_first]roleToCreate[=AuthenticationTable]roleOutput([=AuthenticationTable]role entity);
   </#if>
   <#if !(ClassName == "Rolepermission" || ClassName == AuthenticationTable + "role" || ClassName == AuthenticationTable + "permission")>
   <#assign count=1>
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#if DescriptiveField[relationValue.fName]?? || relationValue.joinDetails?has_content> 
   
   @Mappings({ <#assign count=count+1>
   <#break> 
   </#if> 
   </#if>
   </#if> 
   </#list> 
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinEntityName == relationValue.eName>
   <#if joinDetails.joinColumn?? >
   <#if !Fields[joinDetails.joinColumn?uncap_first]??>
   @Mapping(source = "entity.[=relationValue.fName?uncap_first].<#if joinDetails.referenceColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.referenceColumn?cap_first]<#else>[=joinDetails.referenceColumn?uncap_first]</#if>", target = "<#if joinDetails.joinColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.joinColumn?cap_first]<#else>[=joinDetails.joinColumn?uncap_first]</#if>"),                   
   </#if>
   </#if>
   </#if>
   </#list>
   <#if DescriptiveField[relationValue.fName]?? && DescriptiveField[relationValue.fName].description??>
   @Mapping(source = "entity.[=relationValue.fName?uncap_first].<#if DescriptiveField[relationValue.fName].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[relationValue.fName].fieldName?cap_first]<#else>[=DescriptiveField[relationValue.fName].fieldName?uncap_first]</#if>", target = "<#if DescriptiveField[relationValue.fName].description?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[relationValue.fName].description?cap_first]<#else>[=DescriptiveField[relationValue.fName].description?uncap_first]</#if>"),                    
   </#if>
   <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
   <#list PrimaryKeys as key,value>
   @Mapping(source = "entity.<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"),
   </#list>
   </#if>
   </#if>
   </#if>
   </#list>
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#if DescriptiveField[relationValue.fName]?? || relationValue.joinDetails?has_content> 
   }) 
   <#break> 
   </#if> 
   </#if>
   </#if> 
   </#list> 
   <#if count ==1>
   <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
   
   @Mappings({
   <#list PrimaryKeys as key,value>
   @Mapping(source = "entity.<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"),
   </#list>
   })
   </#if>
   </#if>
   Create[=ClassName]Output [=ClassName?uncap_first]ToCreate[=ClassName]Output([=ClassName] entity<#if AuthenticationType != "none" && ClassName == AuthenticationTable>,[=ClassName]preference userPreference</#if>);
   </#if>
   
   <#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>
   <#if AuthenticationType == "database">
   <#if AuthenticationFields??>
    @Mappings({
    <#list Fields as key,value>
    <#if CreateUpdateFields?seq_contains(key)>
	<#if value.isPrimaryKey == false>
   <#if AuthenticationFieldsNames?? && !AuthenticationFieldsNames?seq_contains(value.fieldName)>
    @Mapping(source = "[=ClassName?uncap_first]Profile.<#if value.fieldName?matches("^[a-zA-Z][A-Z].*")>[=value.fieldName?cap_first]<#else>[=value.fieldName?uncap_first]</#if>", target = "<#if value.fieldName?matches("^[a-zA-Z][A-Z].*")>[=value.fieldName?cap_first]<#else>[=value.fieldName?uncap_first]</#if>"),
    </#if> 
    </#if>
    </#if>
	</#list>
    <#list AuthenticationFields as authKey,authValue>
    <#if authKey== "UserName"> 
    <#if Fields[authValue.fieldName]?? &&  Fields[authValue.fieldName].isPrimaryKey == false>
    @Mapping(source = "[=ClassName?uncap_first]Profile.<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>"),
    </#if>
    <#elseif authKey== "EmailAddress">
    @Mapping(source = "[=ClassName?uncap_first]Profile.<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>", target = "<#if authValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=authValue.fieldName?cap_first]<#else>[=authValue.fieldName?uncap_first]</#if>")
    </#if>
    </#list>	
    })
    <#else>
    @Mappings({
    @Mapping(source = "userProfile.userName", target = "userName"),
    @Mapping(source = "userProfile.emailAddress", target = "emailAddress"),
    @Mapping(source = "userProfile.phoneNumber", target = "phoneNumber"),
    @Mapping(source = "userProfile.lastName", target = "lastName"),
    @Mapping(source = "userProfile.firstName", target = "firstName")
    })
    </#if>
    Update[=ClassName]Input find[=ClassName]WithAllFieldsByIdOutputAnd[=ClassName]ProfileToUpdate[=ClassName]Input(Find[=ClassName]WithAllFieldsByIdOutput [=ClassName?uncap_first], [=ClassName]Profile [=ClassName?uncap_first]Profile);
    
    [=EntityClassName] find[=ClassName]WithAllFieldsByIdOutputTo[=ClassName](Find[=ClassName]WithAllFieldsByIdOutput [=ClassName?uncap_first]);
    
    [=ClassName]Profile update[=ClassName]OutputTo[=ClassName]Profile(Update[=ClassName]Output [=ClassName?uncap_first]Dto);
    
    </#if>
    [=ClassName]Profile find[=ClassName]ByIdOutputTo[=ClassName]Profile(Find[=ClassName]ByIdOutput [=ClassName?uncap_first]);
    
    </#if>
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinColumn?? >
  <#if joinDetails.joinEntityName == relationValue.eName && (joinDetails.joinColumn?lower_case == relationValue.fName?lower_case || joinDetails.joinColumn?lower_case == relationValue.fName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1))>
   @Mappings({
   <#break> 
   </#if>
   </#if>
   </#list> 
   </#if>
   </#if> 
   </#list> 
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinColumn?? >
  <#if joinDetails.joinEntityName == relationValue.eName && (joinDetails.joinColumn?lower_case == relationValue.fName?lower_case || joinDetails.joinColumn?lower_case == relationValue.fName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1))>
   @Mapping(source = "[=ClassName?uncap_first]Dto.<#if joinDetails.joinColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.joinColumn?cap_first]<#else>[=joinDetails.joinColumn?uncap_first]</#if>", target = "[=relationValue.fName].<#if joinDetails.referenceColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.referenceColumn?cap_first]<#else>[=joinDetails.referenceColumn?uncap_first]</#if>"),                   
   </#if>
   </#if>
   </#list>
   </#if> 
   </#if> 
   </#list> 
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinColumn?? >
   <#if joinDetails.joinEntityName == relationValue.eName && (joinDetails.joinColumn?lower_case == relationValue.fName?lower_case || joinDetails.joinColumn?lower_case == relationValue.fName?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1))>
   })
   <#break> 
   </#if>
   </#if>
   </#list> 
   </#if>
   </#if> 
   </#list> 
    [=EntityClassName] update[=ClassName]InputTo[=ClassName](Update[=ClassName]Input [=ClassName?uncap_first]Dto);
    
    <#list Relationship as relationKey, relationValue> 
    <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
    <#if relationValue.isParent == false>
    <#if DescriptiveField[relationValue.fName]?? || relationValue.joinDetails?has_content> 
    @Mappings({ 
    <#break> 
    </#if> 
   </#if>
   </#if> 
   </#list> 
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinEntityName == relationValue.eName>
   <#if joinDetails.joinColumn??>
   <#if !Fields[joinDetails.joinColumn?uncap_first]??>
    @Mapping(source = "entity.[=relationValue.fName?uncap_first].<#if joinDetails.referenceColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.referenceColumn?cap_first]<#else>[=joinDetails.referenceColumn?uncap_first]</#if>", target = "<#if joinDetails.joinColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.joinColumn?cap_first]<#else>[=joinDetails.joinColumn?uncap_first]</#if>"),                   
   </#if>
   </#if>
   </#if>
   </#list>
   <#if DescriptiveField[relationValue.fName]?? && DescriptiveField[relationValue.fName].description??>
    @Mapping(source = "entity.[=relationValue.fName?uncap_first].<#if DescriptiveField[relationValue.fName].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[relationValue.fName].fieldName?cap_first]<#else>[=DescriptiveField[relationValue.fName].fieldName?uncap_first]</#if>", target = "<#if DescriptiveField[relationValue.fName].description?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[relationValue.fName].description?cap_first]<#else>[=DescriptiveField[relationValue.fName].description?uncap_first]</#if>"),                    
   </#if>
   </#if>
   </#if>
   </#list>
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#if DescriptiveField[relationValue.fName]?? || relationValue.joinDetails?has_content> 
   	}) 
   <#break> 
   </#if> 
   </#if> 
   </#if>
   </#list> 
   	Update[=ClassName]Output [=ClassName?uncap_first]ToUpdate[=ClassName]Output([=ClassName] entity);
   <#assign counta=1>
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#if DescriptiveField[relationValue.fName]?? || relationValue.joinDetails?has_content> 
   	@Mappings({ <#assign counta= counta+1>
   <#break> 
   </#if> 
   </#if>
   </#if> 
   </#list> 
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#list relationValue.joinDetails as joinDetails>
   <#if joinDetails.joinEntityName == relationValue.eName>
   <#if joinDetails.joinColumn??>
   <#if !Fields[joinDetails.joinColumn?uncap_first]??>
   	@Mapping(source = "entity.[=relationValue.fName?uncap_first].<#if joinDetails.referenceColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.referenceColumn?cap_first]<#else>[=joinDetails.referenceColumn?uncap_first]</#if>", target = "<#if joinDetails.joinColumn?matches("^[a-zA-Z][A-Z].*")>[=joinDetails.joinColumn?cap_first]<#else>[=joinDetails.joinColumn?uncap_first]</#if>"),                   
   </#if>
   </#if>
   </#if>
   </#list>
   <#if DescriptiveField[relationValue.fName]?? && DescriptiveField[relationValue.fName].description??>
   	@Mapping(source = "entity.[=relationValue.fName?uncap_first].<#if DescriptiveField[relationValue.fName].fieldName?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[relationValue.fName].fieldName?cap_first]<#else>[=DescriptiveField[relationValue.fName].fieldName?uncap_first]</#if>", target = "<#if DescriptiveField[relationValue.fName].description?matches("^[a-zA-Z][A-Z].*")>[=DescriptiveField[relationValue.fName].description?cap_first]<#else>[=DescriptiveField[relationValue.fName].description?uncap_first]</#if>"),                    
   </#if>
   <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
   	@Mapping(source = "entity.versiono", target = "versiono"),
   <#list PrimaryKeys as key,value>
   	@Mapping(source = "entity.<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"),
   </#list>
   </#if>
   </#if>
   </#if>
   </#list>
   <#list Relationship as relationKey, relationValue> 
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne"> 
   <#if relationValue.isParent == false>
   <#if DescriptiveField[relationValue.fName]?? || relationValue.joinDetails?has_content>  
   	}) 
   <#break> 
   </#if> 
   </#if>
   </#if> 
   </#list> 
   <#if counta ==1>
   <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
   	@Mappings({
    @Mapping(source = "entity.versiono", target = "versiono"),
   <#list PrimaryKeys as key,value>
    @Mapping(source = "entity.<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>", target = "<#if key?matches("^[a-zA-Z][A-Z].*")>[=key?cap_first]<#else>[=key?uncap_first]</#if>"),
   </#list>
   	})
   </#if>
   </#if>
   	Find[=ClassName]ByIdOutput [=ClassName?uncap_first]ToFind[=ClassName]ByIdOutput([=ClassName] entity<#if AuthenticationType != "none" && ClassName == AuthenticationTable>,[=ClassName]preference userPreference</#if>);

	<#if (AuthenticationType == "database"  || AuthenticationType == "ldap")&& ClassName == AuthenticationTable>
   	<#if AuthenticationType == "database">
   	Find[=ClassName]WithAllFieldsByIdOutput [=ClassName?uncap_first]ToFind[=ClassName]WithAllFieldsByIdOutput([=ClassName] entity);
	</#if>
	<#if AuthenticationFields??>
	<#list AuthenticationFields as authKey,authValue>
	<#if authKey== "UserName">
    Find[=ClassName]By[=authValue.fieldName?cap_first]Output [=ClassName?uncap_first]ToFind[=ClassName]By[=authValue.fieldName?cap_first]Output([=ClassName] entity);
	</#if>
	</#list>
	<#else>
	Find[=ClassName]ByNameOutput [=ClassName?uncap_first]ToFind[=ClassName]ByNameOutput([=ClassName] entity);
	</#if>
	</#if>

   <#list AllRelationship as relationKey,relationValue>
   <#if !(ClassName == AuthenticationTable && relationValue.eName == AuthenticationTable + "preference")>
   <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
   @Mappings({
   <#list relationValue.fDetails as fValue>
   <#list AllFields as key,value> 
   <#if fValue.fieldName == value.fieldName>
   @Mapping(source = "[=relationValue.eName?uncap_first].<#if fValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=fValue.fieldName?cap_first]<#else>[=fValue.fieldName?uncap_first]</#if>", target = "<#if fValue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=fValue.fieldName?cap_first]<#else>[=fValue.fieldName?uncap_first]</#if>"),                  
   </#if>
   </#list>
   </#list> 
   <#list Fields as fkey,fvalue>
   <#if fvalue.isPrimaryKey>
   @Mapping(source = "found[=ClassName?cap_first].<#if fvalue.fieldName?matches("^[a-zA-Z][A-Z].*")>[=fvalue.fieldName?cap_first]<#else>[=fvalue.fieldName?uncap_first]</#if>", target = "[=ClassName?uncap_first][=fvalue.fieldName?cap_first]"),
   </#if>
   </#list>
   })
   Get[=relationValue.eName]Output [=relationValue.fName?uncap_first]ToGet[=relationValue.eName]Output([=relationValue.eName] [=relationValue.eName?uncap_first], [=EntityClassName] found[=ClassName?cap_first]);
   
   </#if>
   </#if>
   </#list>
   <#if AuthenticationType != "none" && (ClassName == "Role" || ClassName == "Permission")>
 	Find[=ClassName]ByNameOutput [=ClassName?uncap_first]ToFind[=ClassName]ByNameOutput([=ClassName] entity);
 	
   </#if>
}
