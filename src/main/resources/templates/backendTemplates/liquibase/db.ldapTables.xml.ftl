<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog xmlns="http://www.liquibase.org/xml/ns/dbchangelog" xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext" xmlns:pro="http://www.liquibase.org/xml/ns/pro" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-3.8.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">
   <#if !IsUsers>
    <changeSet author="fastCode, Inc" id="000000-000038">
        <createTable tableName="ldap_role_history">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="ldap_role_history_pkey"/>
            </column>
            <column name="ldap_id" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="name" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="creation_time_stamp" type="TIMESTAMP"/>
            <column name="modification_time_stamp" type="TIMESTAMP"/>
        </createTable>
    </changeSet>
    </#if>
     <changeSet author="fastCode, Inc" id="000000-000039">
        <createTable tableName="ldap_user_history">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="ldap_user_history_pkey"/>
            </column>
            <column name="ldap_id" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="user_name" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="creation_time_stamp" type="TIMESTAMP"/>
            <column name="modification_time_stamp" type="TIMESTAMP"/>
        </createTable>
    </changeSet>
    
    
</databaseChangeLog>