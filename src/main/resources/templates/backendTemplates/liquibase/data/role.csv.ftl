versiono,display_name,name
<#if AuthenticationType == "database" || AuthenticationType == "oidc">
0,Admin,ROLE_Admin
<#elseif AuthenticationType == "ldap">
<#if RoleFieldsInfo??>
<#list RoleFieldsInfo as key>
<#if key.fieldName == "name">
0,[=key.fieldValue],[=key.fieldValue]
<#break>
</#if>
</#list>
</#if>
<#if UserOnly>
0,DefaultRole,ROLE_Default
</#if>
</#if>
