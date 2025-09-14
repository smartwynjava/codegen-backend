package [=PackageName].application.core<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>.authorization</#if>.[=AuthenticationTable?lower_case].dto;

import java.time.*;
import java.util.Date;
import java.util.UUID;
import java.sql.SQLXML;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;
import java.math.BigInteger;

@Getter @Setter
public class Find[=AuthenticationTable]By<#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>Name</#if>Output {

 <#list Fields as key,value>
	<#if AuthenticationType == "database" && ClassName == AuthenticationTable>
    <#if AuthenticationFields??>
  	<#list AuthenticationFields as authKey,authValue>
  	<#if authKey== "Password">
  	<#if value.fieldName != authValue.fieldName>
  	private [=value.fieldType] [=value.fieldName?uncap_first];
    </#if>
    </#if>
    </#list>
    </#if>
    <#else>
  	private [=value.fieldType] [=value.fieldName?uncap_first];
    </#if> 
</#list>
<#list Relationship as relationKey,relationValue>
 <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
  <#if CompositeKeyClasses?seq_contains(ClassName)>
 <#list relationValue.joinDetails as joinDetails>
 <#if joinDetails.joinColumn?? && joinDetails.joinColumnType??>
 <#if !(Fields[joinDetails.joinColumn?uncap_first]??)>
  	private [=joinDetails.joinColumnType] [=joinDetails.joinColumn?uncap_first];
 </#if>
</#if>
</#list>
 <#else>
 <#list relationValue.joinDetails as joinDetails>
 <#if joinDetails.joinEntityName == relationValue.eName>
 <#if joinDetails.joinColumn?? && joinDetails.joinColumnType?? >
 <#if !(Fields[joinDetails.joinColumn?uncap_first]??)>
  	private [=joinDetails.joinColumnType] [=joinDetails.joinColumn?uncap_first];
 </#if>
 </#if>
 </#if>
</#list>
 </#if>  
 </#if>
  <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
  <#if DescriptiveField[relationValue.fName]??>
  <#if DescriptiveField[relationValue.fName].isPrimaryKey == false>
  	private [=DescriptiveField[relationValue.fName].fieldType?cap_first] [=relationValue.eName?uncap_first][=DescriptiveField[relationValue.fName].fieldName?cap_first];  
  </#if>
  </#if>
  </#if>
</#list>

}
