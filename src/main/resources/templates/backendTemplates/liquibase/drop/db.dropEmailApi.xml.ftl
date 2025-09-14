<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog xmlns="http://www.liquibase.org/xml/ns/dbchangelog" xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext" xmlns:pro="http://www.liquibase.org/xml/ns/pro" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-3.8.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">
  
    <changeSet  author="fastCode, Inc"  id="email_history">  
    <preConditions onFail="MARK_RAN">
        <tableExists tableName="email_history" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="email_history"/>  
	</changeSet>
    
    <changeSet  author="fastCode, Inc"  id="email_attachments">  
    <preConditions onFail="MARK_RAN">
        <tableExists tableName="email_attachments" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="email_attachments"/>  
	</changeSet>
    
</databaseChangeLog>