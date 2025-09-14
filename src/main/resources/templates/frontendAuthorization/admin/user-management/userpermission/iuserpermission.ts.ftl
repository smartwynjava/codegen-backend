export interface I[=AuthenticationTable]permission {  

  revoked?: boolean,
	permissionId: number;
	permissionDescriptiveField?: string;
	<#if !UserInput??>
  [=AuthenticationTable?uncap_first]Id: number;
  [=AuthenticationTable?uncap_first]DescriptiveField?: string;
  <#elseif UserInput??>
  <#if PrimaryKeys??>
  <#list PrimaryKeys as key,value>
  <#assign fType=value?lower_case>
  <#if fType == "long" || fType == "integer" || fType == "short" || fType == "double" || fType == "float">
  [=AuthenticationTable?uncap_first + key?cap_first] : number;
  <#elseif fType == "date" || fType == "string" || fType == "java.sql.time">
  [=AuthenticationTable?uncap_first + key?cap_first] : string;
  <#elseif fType == "boolean">
  [=AuthenticationTable?uncap_first + key?cap_first] : boolean;
  </#if> 
  </#list>
  </#if>
  <#if DescriptiveField?? && DescriptiveField[AuthenticationTable]??>
  [=DescriptiveField[AuthenticationTable].description?uncap_first]: string;
    <#else>
  <#if AuthenticationFields??>
    <#list AuthenticationFields as authKey,authValue>
    <#if authKey== "UserName">
    <#if !PrimaryKeys[authValue.fieldName]??>
    [=AuthenticationTable?uncap_first][=authValue.fieldName?cap_first]: string;
    </#if>
    </#if>
    </#list>
    </#if>
  </#if>
  </#if>
  }
