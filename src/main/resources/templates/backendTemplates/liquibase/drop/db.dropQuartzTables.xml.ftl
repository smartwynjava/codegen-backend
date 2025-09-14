<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog xmlns="http://www.liquibase.org/xml/ns/dbchangelog" xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext" xmlns:pro="http://www.liquibase.org/xml/ns/pro" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-3.8.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">
  
    <changeSet  author="fastCode, Inc"  id="dropTable-qrtz_paused_trigger_grps">  
    <preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_paused_trigger_grps" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_paused_trigger_grps"/>  
	</changeSet>
    
    <changeSet  author="fastCode, Inc"  id="dropTable-qrtz_job_details">  
    <preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_job_details" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_job_details"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_triggers"> 
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_triggers" schemaName="[=SchemaName]"/>
    </preConditions> 
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_triggers"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_cron_triggers"> 
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_cron_triggers" schemaName="[=SchemaName]"/>
    </preConditions>  
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_cron_triggers"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_calendars">  
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_calendar" schemaName="[=SchemaName]"/>
    </preConditions>  
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_calendars"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-job_history"> 
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="job_history" schemaName="[=SchemaName]"/>
    </preConditions>  
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="job_history"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_blob_triggers">  
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_blob_triggers" schemaName="[=SchemaName]"/>
    </preConditions>  
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_blob_triggers"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_simprop_triggers">  
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_simprop_triggers" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_simprop_triggers"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_simple_triggers">  
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_simple_triggers" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_simple_triggers"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_fired_triggers">  
    <preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_fired_triggers" schemaName="[=SchemaName]"/>
    </preConditions>
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_fired_triggers"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_scheduler_state"> 
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_scheduler_state" schemaName="[=SchemaName]"/>
    </preConditions> 
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_scheduler_state"/>  
	</changeSet>
	
	<changeSet  author="fastCode, Inc"  id="dropTable-qrtz_locks">  
	<preConditions onFail="MARK_RAN">
        	<tableExists tableName="qrtz_locks" schemaName="[=SchemaName]"/>
    </preConditions> 
    <dropTable  cascadeConstraints="true" 
            schemaName="[=SchemaName]"  
            tableName="qrtz_locks"/>  
	</changeSet>
    
</databaseChangeLog>