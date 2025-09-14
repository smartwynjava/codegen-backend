ldap_id,name
<#if AuthenticationType == "ldap">
<#if RoleFieldsInfo??>
<#list RoleFieldsInfo as key>
<#if key.fieldName == "name">
[=key.fieldValue],[=key.fieldValue]
<#break>
</#if>
</#list>
<#else>
ROLE_Admin,ROLE_Admin
</#if>
</#if>
