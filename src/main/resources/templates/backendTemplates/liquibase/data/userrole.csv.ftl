<#if !UserInput??>
role_id,user_id,versiono
1,1,0
<#elseif UserInput??>
role_id,versiono<#if Fields??><#list Fields as key,value><#if value.isPrimaryKey><#if value.annoColName??>,[=TableName?uncap_first]_[=value.annoColName?replace("\\\"", "")]<#else>,[=TableName?uncap_first]_[=value.fieldName]</#if></#if></#list></#if>
<#if DatasourceType == "h2">
1,0,1
<#else>
1,0,
</#if>
</#if>
