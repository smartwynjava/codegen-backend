<?xml version="1.0" encoding="UTF-8"?>

<databaseChangeLog
  xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog
         http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.1.xsd">
        
        <#list EnumDetails as key, value>
		<changeSet id="[=value.enumName]" author="fastcode-inc">
  		<sql>CREATE TYPE [=value.enumName] AS ENUM (<#list value.enumValues as ek, ev>'[=ev]'<#sep>,</#list>)</sql>
		</changeSet>
		</#list>
         
</databaseChangeLog>
