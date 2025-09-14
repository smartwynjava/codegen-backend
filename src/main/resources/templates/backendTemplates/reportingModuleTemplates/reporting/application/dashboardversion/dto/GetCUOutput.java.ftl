package [=PackageName].application.dashboardversion.dto;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.util.Date;
import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Get[=AuthenticationTable]Output {
	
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

   	private String dashboardVersion;
	private Long dashboardversionId;

}