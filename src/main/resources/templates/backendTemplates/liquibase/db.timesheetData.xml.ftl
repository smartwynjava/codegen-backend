<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog
	xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
	xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext"
	xmlns:pro="http://www.liquibase.org/xml/ns/pro"
	xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
	xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-3.8.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">


<#list roles as role>
    <changeSet author="fastCode, Inc" id="role-[=role.name]">
    <insert tableName="role">
        <column name="name" value="[=role.name]"/>
        <column name="display_name" value="[=role.displayName]"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>

<#list timesheetPermissions as permission>
    <changeSet author="fastCode, Inc" id="permission-[=permission.name]">
    <insert tableName="permission">
        <column name="name" value="[=permission.name]"/>
        <column name="display_name" value="[=permission.displayName]"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>
<#list employeePermissions as permission>
    <changeSet author="fastCode, Inc" id="assign-rolepermission-employee-[=permission]">
    <insert tableName="rolepermission">
        <column name="permission_id" valueComputed="(SELECT id from permission where name='[=permission]')"/>
        <column name="role_id" valueComputed="(SELECT id from role where name='ROLE_Employee')"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>
<#list managerPermissions as permission>
    <changeSet author="fastCode, Inc" id="assign-rolepermission-manager-[=permission]">
    <insert tableName="rolepermission">
        <column name="permission_id" valueComputed="(SELECT id from permission where name='[=permission]')"/>
        <column name="role_id" valueComputed="(SELECT id from role where name='ROLE_Manager')"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>
<#list adminPermissions as permission>
    <changeSet author="fastCode, Inc" id="assign-rolepermission-admin-[=permission]">
    <insert tableName="rolepermission">
        <column name="permission_id" valueComputed="(SELECT id from permission where name='[=permission]')"/>
        <column name="role_id" valueComputed="(SELECT id from role where name='ROLE_Admin')"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>

<#list users as user>
    <changeSet author="fastCode, Inc" id="user-[=user.username]">
    <insert tableName="users">
        <column name="firstname" value="[=user.firstname]"/>
        <column name="lastname" value="[=user.lastname]"/>
        <column name="username" value="[=user.username]"/>
        <column name="password" value="[=user.password]"/>
        <column name="isactive" value="[=user.isactive?c]"/>
        <column name="emailaddress" value="[=user.emailaddress]"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>

<#list users as user>
    <changeSet author="fastCode, Inc" id="userpreference-[=user.username]">
    <insert tableName="userspreference">
        <column name="id" valueComputed="(SELECT id from users where username='[=user.username]')"/>
        <column name="language" value="[=userPreference.language]"/>
        <column name="theme" value="[=userPreference.theme]"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>

<#list employees as employee>
    <changeSet author="fastCode, Inc" id="assign-userrole-employee-[=employee]">
    <insert tableName="usersrole">
        <column name="users_id" valueComputed="(SELECT id from users where username='[=employee]')"/>
        <column name="role_id" valueComputed="(SELECT id from role where name='ROLE_Employee')"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>

<#list managers as manager>
    <changeSet author="fastCode, Inc" id="assign-userrole-manager-[=manager]">
    <insert tableName="usersrole">
        <column name="users_id" valueComputed="(SELECT id from users where username='[=manager]')"/>
        <column name="role_id" valueComputed="(SELECT id from role where name='ROLE_Manager')"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>

<#list employees1Tasks as task>
    <changeSet author="fastCode, Inc" id="assign-usertask-employee1-[=task]">
    <insert tableName="usertask">
        <column name="userid" valueComputed="(SELECT id from users where username='employee1')"/>
        <column name="taskid" value="[=task]"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>

<#list employees2Tasks as task>
    <changeSet author="fastCode, Inc" id="assign-usertask-employee2-[=task]">
    <insert tableName="usertask">
        <column name="userid" valueComputed="(SELECT id from users where username='employee2')"/>
        <column name="taskid" value="[=task]"/>
        <column name="versiono" value="0"/>
    </insert>
    </changeSet>
</#list>
</databaseChangeLog>
