<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog xmlns="http://www.liquibase.org/xml/ns/dbchangelog" xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext" xmlns:pro="http://www.liquibase.org/xml/ns/pro" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-3.8.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">
   
    <changeSet author="fastCode, Inc"  id="dropTable-dashboard">  
    <preConditions onFail="MARK_RAN">
        <tableExists tableName="dashboard" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="dashboard"/>  
	</changeSet>
    
    <changeSet author="fastCode, Inc"  id="dropTable-report">  
    <preConditions onFail="MARK_RAN">
        <tableExists tableName="report" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="report"/>  
	</changeSet>
	
	<changeSet author="fastCode, Inc"  id="dropTable-dashboardversion"> 
	<preConditions onFail="MARK_RAN">
        <tableExists tableName="dashboardversion" schemaName="[=SchemaName]"/>
    </preConditions>  
    <dropTable cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="dashboardversion"/>  
	</changeSet>
    
    <changeSet author="fastCode, Inc"  id="dropTable-reportversion">  
    <preConditions onFail="MARK_RAN">
        <tableExists tableName="reportversion" schemaName="[=SchemaName]"/>
    </preConditions> 
    <dropTable cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="reportversion"/>  
	</changeSet>
	
	<changeSet author="fastCode, Inc"  id="dropTable-dashboardversionreport">  
	<preConditions onFail="MARK_RAN">
        <tableExists tableName="dashboardversionreport" schemaName="[=SchemaName]"/>
    </preConditions> 
    <dropTable cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="dashboardversionreport"/>  
	</changeSet>
    
</databaseChangeLog>