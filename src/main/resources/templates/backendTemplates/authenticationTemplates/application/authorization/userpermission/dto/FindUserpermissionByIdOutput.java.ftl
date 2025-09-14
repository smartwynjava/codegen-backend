package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Find[=AuthenticationTable]permissionByIdOutput {

    private Long permissionId;
  	<#if AuthenticationType!="none" && !UserInput??>
    private Long [=AuthenticationTable?uncap_first]Id;
    private String [=AuthenticationTable?uncap_first]DescriptiveField;
  	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#list PrimaryKeys as key,value>
   	<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
    private [=value] [=AuthenticationTable?uncap_first][=key?cap_first];
  	</#if> 
  	</#list>
  	</#if>
    </#if>
    <#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
    private [=DescriptiveField[AuthenticationTable].fieldType] [=DescriptiveField[AuthenticationTable].description?uncap_first];
    <#else>
    <#if AuthenticationFields??>
  	<#list AuthenticationFields as authKey,authValue>
  	<#if authKey== "UserName">
  	private String [=AuthenticationTable?uncap_first]DescriptiveField;
    </#if>
    </#list>
    </#if>
    </#if>
  	private String permissionDescriptiveField;
  	private Boolean revoked;	
  	private Long version;
  
}
