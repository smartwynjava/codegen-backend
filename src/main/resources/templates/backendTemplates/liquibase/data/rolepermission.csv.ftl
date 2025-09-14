permission_id,role_id,versiono
<#list 1..Count as i>
[=i],1,0
</#list>
<#if AuthenticationType == "ldap" && UserOnly>
<#list 1..DefaultRolePermissionsCount as i>
[=i],2,0
</#list>
</#if>
