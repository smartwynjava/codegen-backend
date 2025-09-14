<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog xmlns="http://www.liquibase.org/xml/ns/dbchangelog" xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext" xmlns:pro="http://www.liquibase.org/xml/ns/pro" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" 
xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-4.1.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-4.1.xsd">
    
     <changeSet author="fastCode, Inc" id="users">
        <createTable tableName="users">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="users_pkey"/>
            </column>
            <column name="emailaddress" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="firstname" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="isactive" type="BOOLEAN">
                <constraints nullable="false"/>
            </column>
            <column name="isemailconfirmed" type="BOOLEAN"/>
            <column name="lastname" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="password" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="username" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="join_date" type="date"/>
        </createTable>
    </changeSet>
    
    <changeSet author="fastCode, Inc" id="customer">
        <createTable tableName="customer">
            <column autoIncrement="true" name="customerid" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="customer_pkey"/>
            </column>
            <column name="name" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="description" type="VARCHAR(255)"/>
            <column name="isactive" type="BOOLEAN">
                <constraints nullable="false"/>
            </column>
        </createTable>
    </changeSet>
    
    <changeSet author="fastCode, Inc" id="timesheetstatus">
        <createTable tableName="timesheetstatus">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="timesheetstatus_pkey"/>
            </column>
            <column name="statusname" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
        </createTable>
    </changeSet>
    
    <changeSet author="fastCode, Inc" id="timeofftype">
        <createTable tableName="timeofftype">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="timeofftype_pkey"/>
            </column>
            <column name="typename" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
        </createTable>
    </changeSet>
   
    <changeSet author="fastCode, Inc" id="project">
        <createTable tableName="project">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="project_pkey"/>
            </column>
            <column name="customerid" type="BIGINT">
                <constraints nullable="false"/>
            </column>
            <column name="name" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="description" type="VARCHAR(255)"/>
            <column name="startdate" type="date">
                <constraints nullable="false"/>
            </column>
            <column name="enddate" type="date">
                <constraints nullable="false"/>
            </column>
        </createTable>
        
        <addForeignKeyConstraint baseColumnNames="customerid" baseTableName="project" constraintName="project_customerid_fkey" 
        deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="customerid" 
        referencedTableName="customer" validate="true"/>
  
    </changeSet>
    
    <changeSet author="fastCode, Inc" id="task">
        <createTable tableName="task">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="task_pkey"/>
            </column>
            <column name="projectid" type="BIGINT"/>
            <column name="name" type="VARCHAR(255)">
                <constraints nullable="false"/>
            </column>
            <column name="description" type="VARCHAR(255)"/>
            <column name="isactive" type="BOOLEAN">
                <constraints nullable="false"/>
            </column>
        </createTable>
        
        <addForeignKeyConstraint baseColumnNames="projectid" baseTableName="task" constraintName="task_projectid_fkey" 
        deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" 
        referencedTableName="project" validate="true"/>
   
    </changeSet>
    
    <changeSet author="fastCode, Inc" id="timesheet">
        <createTable tableName="timesheet">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="timesheet_pkey"/>
            </column>
            <column name="userid" type="BIGINT">
                <constraints nullable="false"/>
            </column>
            <column name="timesheetstatusid" type="BIGINT">
                <constraints nullable="false"/>
            </column>
            <column name="periodendingdate" type="date">
                <constraints nullable="false"/>
            </column>
            <column name="notes" type="VARCHAR(255)"/>
            <column name="periodstartingdate" type="date">
                <constraints nullable="false"/>
            </column>
        </createTable>
        
        <addForeignKeyConstraint baseColumnNames="timesheetstatusid" baseTableName="timesheet" constraintName="timesheet_timesheetstatusid_fkey" 
        deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" 
        referencedTableName="timesheetstatus" validate="true"/>
        
        <addForeignKeyConstraint baseColumnNames="userid" baseTableName="timesheet" constraintName="timesheet_userid_fkey" 
        deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" 
        referencedTableName="users" validate="true"/>
  
    </changeSet>
   
    <changeSet author="fastCode, Inc" id="timesheetdetails">
        <createTable tableName="timesheetdetails">
            <column autoIncrement="true" name="id" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="timesheetdetails_pkey"/>
            </column>
            <column name="taskid" type="BIGINT"/>
            <column name="timesheetid" type="BIGINT">
                <constraints nullable="false"/>
            </column>
            <column name="timeofftypeid" type="BIGINT"/>
            <column name="workdate" type="date">
                <constraints nullable="false"/>
            </column>
            <column name="hours" type="numeric(10)"/>
            <column name="notes" type="VARCHAR(255)"/>
        </createTable>
        
        <addForeignKeyConstraint baseColumnNames="taskid" baseTableName="timesheetdetails" constraintName="timesheetdetails_taskid_fkey" 
        deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" 
        referencedTableName="task" validate="true"/>
        
        <addForeignKeyConstraint baseColumnNames="timeofftypeid" baseTableName="timesheetdetails" 
        constraintName="timesheetdetails_timeofftypeid_fkey" deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" 
        onUpdate="NO ACTION" referencedColumnNames="id" referencedTableName="timeofftype" validate="true"/>
        
        <addForeignKeyConstraint baseColumnNames="timesheetid" baseTableName="timesheetdetails" 
        constraintName="timesheetdetails_timesheetid_fkey" deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" 
        onUpdate="NO ACTION" referencedColumnNames="id" referencedTableName="timesheet" validate="true"/>
  
    </changeSet>
  
    <changeSet author="fastCode, Inc" id="usertask">
        <createTable tableName="usertask">
            <column name="userid" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_timesheet_usertask"/>
            </column>
            <column name="taskid" type="BIGINT">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_timesheet_usertask"/>
            </column>
        </createTable>
        
        <addForeignKeyConstraint baseColumnNames="taskid" baseTableName="usertask" constraintName="usertask_taskid_fkey" 
        deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" 
        referencedTableName="task" validate="true"/>
        
        <addForeignKeyConstraint baseColumnNames="userid" baseTableName="usertask" constraintName="usertask_userid_fkey" 
        deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" 
        referencedTableName="users" validate="true"/>
  
    </changeSet>
   
</databaseChangeLog>
