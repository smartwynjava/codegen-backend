ldap_id,user_name
<#if AuthenticationType == "ldap">
<#if UserFieldsInfo??>
<#list UserFieldsInfo as key>
<#if key.fieldName == "userName">
[=key.fieldValue],[=key.fieldValue]
<#break>
</#if>
</#list>
<#else>
admin,admin
</#if>
</#if>
