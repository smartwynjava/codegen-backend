<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog 
		xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
		xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext"
		xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
		xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-3.8.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">
    
     <#if AuthenticationType != "none">
    <#list PermissionFilesCountList as key>
    <changeSet author="fastCode, Inc" id="permission_[=key]">
    	<loadData encoding="UTF-8" file="db/data/permission_[=key].csv" separator="," tableName="permission"/>
    </changeSet>
	</#list>
    <changeSet author="fastCode, Inc" id="role">
    	<loadData encoding="UTF-8" file="db/data/role.csv" separator="," tableName="role"/>
    </changeSet>
    <changeSet author="fastCode, Inc" id="rolepermission">
    	<loadData encoding="UTF-8" file="db/data/rolepermission.csv" separator="," tableName="rolepermission"/>
	</changeSet>
	<#if !(AuthenticationType == "ldap" && !UserOnly)>
	<changeSet author="fastCode, Inc" id="user">
    	<loadData encoding="UTF-8" file="db/data/user.csv" separator="," tableName="<#if UserInput??>[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]<#else>f_user</#if>"/>
	</changeSet>
    <changeSet author="fastCode, Inc" id="userrole">
    	<loadData encoding="UTF-8" file="db/data/userrole.csv" separator="," tableName="<#if AuthenticationType!="none" && !UserInput??>userrole<#elseif AuthenticationType!="none" && UserInput??>[=TableName]role</#if>"/>
	</changeSet>
	<changeSet author="fastCode, Inc" id="userpreference">
    	<loadData encoding="UTF-8" file="db/data/userpreference.csv" separator="," tableName="<#if AuthenticationType!="none" && !UserInput??>userpreference<#elseif AuthenticationType!="none" && UserInput??>[=TableName]preference</#if>"/>
	</changeSet>
	</#if>
    <#if Upgrade>
	<#list DeleteEntitiesList as item>
	<changeSet author="fastCode, Inc"  id="permission-[=item]">  
    <delete schemaName="[=SchemaName]"  
            tableName="permission">  
        <where>name='[=item?upper_case]'</where>  
    </delete>  
    </changeSet>
    </#list>
    
    <#list EntitiesList as key, value>
    <changeSet author="fastCode, Inc" id="assign-rolepermission-[=value]">
    <insert tableName="rolepermission">
        <column name="permission_id" valueComputed="(SELECT id from permission where name='[=value?upper_case]')"/>
        <column name="role_id" value="1"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
	</#list>
	</#if>
	</#if>
	 <#if Email>
	 <changeSet author="fastCode, Inc" id="email_variable_type_data">
    	<loadData encoding="UTF-8" file="db/data/emailVariableType.csv" separator="," tableName="email_variable_type"/>
		</changeSet>
		
	 <changeSet author="fastCode, Inc" id="master_entity_data">
    	<loadData encoding="UTF-8" file="db/data/emailMasterEntity.csv" separator="," tableName="master_entity"/>
		</changeSet>	
	 </#if>
</databaseChangeLog>
