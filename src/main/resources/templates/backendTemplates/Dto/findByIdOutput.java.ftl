package [=PackageName]<#if ClassName == "File">.addons.docmgmt.application<#else>.application.core</#if><#if AuthenticationType != "none" && (ClassName == AuthenticationTable || ClassName == "Role" || ClassName == "Permission" || ClassName == "Rolepermission" || ClassName == AuthenticationTable+"permission" || ClassName == AuthenticationTable+"role")>.authorization</#if>.[=ClassName?lower_case].dto;

import java.time.*;
import java.util.UUID;
import java.util.Date;
import java.io.File;
import java.util.List;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;
import java.math.BigInteger;
<#list EnumDetails as key, value> 
<#if value.enumTable?lower_case == ClassName?lower_case >
import [=PackageName].domain.core.[=value.enumName?cap_first];
</#if>	
</#list> 

@Getter @Setter
public class Find[=ClassName]ByIdOutput {

<#list Fields as key,value>
    <#if value.fieldType?lower_case != "byte[]">
  	<#if AuthenticationType == "database" && ClassName == AuthenticationTable>  
    <#if AuthenticationFields??>
  	<#list AuthenticationFields as authKey,authValue>
  	<#if authKey== "Password">
  	<#if value.fieldName != authValue.fieldName>
  	private [=value.fieldType] [=value.fieldName?uncap_first];
    </#if>
    </#if>
    </#list>
    <#else>
    <#if value.fieldName != "password">
  	private [=value.fieldType] [=value.fieldName?uncap_first];
    </#if>
    </#if>
    <#else>
  	private [=value.fieldType] [=value.fieldName?uncap_first];
    </#if>
    </#if>
</#list>
<#list Relationship as relationKey,relationValue>
 <#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
 <#if CompositeKeyClasses?seq_contains(ClassName)>
 <#list relationValue.joinDetails as joinDetails>
 <#if joinDetails.joinEntityName == relationValue.eName>
 <#if joinDetails.joinColumn?? && joinDetails.joinColumnType??>
 <#if !Fields[joinDetails.joinColumn?uncap_first]?? >
  	private [=joinDetails.joinColumnType] [=joinDetails.joinColumn?uncap_first];
 </#if>
 </#if>
</#if>
</#list>
 <#else>
 <#list relationValue.joinDetails as joinDetails>
 <#if joinDetails.joinEntityName == relationValue.eName>
 <#if joinDetails.joinColumn?? && joinDetails.joinColumnType??>
 <#if !Fields[joinDetails.joinColumn?uncap_first]?? >
  	private [=joinDetails.joinColumnType] [=joinDetails.joinColumn?uncap_first];
 </#if>
 </#if>
 </#if>
</#list>
 </#if>  
 </#if>
  <#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
  <#if DescriptiveField[relationValue.fName]?? && DescriptiveField[relationValue.fName].description??>
  	private [=DescriptiveField[relationValue.fName].fieldType] [=DescriptiveField[relationValue.fName].description?uncap_first];
  </#if>
  </#if>
</#list>
	private Long versiono;
	<#if ClassName == AuthenticationTable>
	private String theme;
    private String language;
	</#if>
 
}
