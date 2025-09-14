<#if !UserInput??>
id,language,theme,versiono
1,en,default-theme,0
<#elseif UserInput??>
language,theme,versiono<#if Fields??><#list Fields as key,value><#if value.isPrimaryKey><#if value.annoColName??>,[=value.annoColName?replace("\\\"", "")]<#else>,[=value.fieldName]</#if></#if></#list></#if>
<#if AuthenticationType == "ldap">
en,default-theme,0,
<#else>
<#if DatasourceType == "h2">
en,default-theme,0,1
<#else>
en,default-theme,0,
</#if>
</#if>
</#if>
