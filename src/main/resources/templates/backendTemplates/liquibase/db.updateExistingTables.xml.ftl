<?xml version="1.0" encoding="UTF-8"?>

<databaseChangeLog
  xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog
         http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.1.xsd">
         
	<#assign count = 100>
	<#list TableNamesList as key>
	<#if !(AuthenticationType != "database" && key == "tokenverification")>
	<changeSet author="fastCode, Inc" id="[=key][=count]">
	    <preConditions onFail="MARK_RAN">
        	<tableExists tableName="[=key]" schemaName="[=SchemaName]"/>
        </preConditions>
	    <addColumn tableName="[=key]">
	    	<column name="versiono" type="BIGINT" defaultValue="0">
	      		<constraints nullable="false"/>
			</column>
	   	</addColumn>
	</changeSet>
	<#assign count = count +1>
	</#if>
	</#list>
         
</databaseChangeLog>
