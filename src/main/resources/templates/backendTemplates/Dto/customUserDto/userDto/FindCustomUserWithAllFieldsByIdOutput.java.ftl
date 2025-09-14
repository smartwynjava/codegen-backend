package [=PackageName].application.core<#if (AuthenticationType == "database" || AuthenticationType == "ldap") && ClassName == AuthenticationTable>.authorization</#if>.[=ClassName?lower_case].dto;

import java.time.*;
import java.util.Date;
import java.util.UUID;
import java.sql.SQLXML;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;
import java.math.BigInteger;

@Getter @Setter
public class Find[=ClassName]WithAllFieldsByIdOutput {

<#list Fields as key,value>
	private [=value.fieldType] [=value.fieldName?uncap_first];
</#list>
<#list Relationship as relationKey,relationValue>
 <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
 <#if CompositeKeyClasses?seq_contains(ClassName)>
 <#list relationValue.joinDetails as joinDetails>
 <#if joinDetails.joinEntityName == relationValue.eName>
 <#if joinDetails.joinColumn?? && joinDetails.joinColumnType??>
 <#if !(Fields[joinDetails.joinColumn?uncap_first]??)>
  	private [=joinDetails.joinColumnType] [=joinDetails.joinColumn?uncap_first];
 </#if>
 </#if>
</#if>
</#list>
 <#else>
 <#list relationValue.joinDetails as joinDetails>
 <#if joinDetails.joinEntityName == relationValue.eName>
 <#if joinDetails.joinColumn?? && joinDetails.joinColumnType??>
 <#if !(Fields[joinDetails.joinColumn?uncap_first]??)>
  	private [=joinDetails.joinColumnType] [=joinDetails.joinColumn?uncap_first];
 </#if>
 </#if>
 </#if>
</#list>
 </#if>  
 </#if>
  <#if relationValue.relation == "ManyToOne" || relationValue.relation == "OneToOne">
  <#if DescriptiveField[relationValue.fName]?? && DescriptiveField[relationValue.fName].description??>
  	private [=DescriptiveField[relationValue.fName].fieldType?cap_first] [=DescriptiveField[relationValue.fName].description?uncap_first];
  </#if>
  </#if>
</#list>
  	private Long versiono;

}
