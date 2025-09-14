<?xml version="1.1" encoding="UTF-8" standalone="no"?>
<databaseChangeLog 
		xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
		xmlns:ext="http://www.liquibase.org/xml/ns/dbchangelog-ext"
		xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
		xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog-ext http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-ext.xsd http://www.liquibase.org/xml/ns/pro http://www.liquibase.org/xml/ns/pro/liquibase-pro-3.8.xsd http://www.liquibase.org/xml/ns/dbchangelog http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.8.xsd">
    <changeSet author="fastcode" id="1603018409941-1">
        <createTable tableName="users">
            <column name="username" type="VARCHAR(20)">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_users"/>
            </column>
            <column name="password" type="VARCHAR(128)">
                <constraints nullable="false"/>
            </column>
            <column defaultValueBoolean="true" name="enabled" type="BOOLEAN">
                <constraints nullable="false"/>
            </column>
            <column name="emailaddress" type="VARCHAR">
                <constraints nullable="false"/>
            </column>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-2">
        <createTable tableName="visits">
            <column autoIncrement="true" name="id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_visits"/>
            </column>
            <column name="pet_id" type="INTEGER">
                <constraints nullable="false"/>
            </column>
            <column name="visit_date" type="date"/>
            <column name="description" type="VARCHAR(255)"/>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-3">
        <createTable tableName="vet_specialties">
            <column name="vet_id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="vs_pk"/>
            </column>
            <column name="specialty_id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="vs_pk"/>
            </column>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-4">
        <createTable tableName="types">
            <column autoIncrement="true" name="id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_types"/>
            </column>
            <column name="name" type="VARCHAR(80)"/>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-5">
        <createTable tableName="specialties">
            <column autoIncrement="true" name="id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_specialties"/>
            </column>
            <column name="name" type="VARCHAR(80)"/>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-6">
        <createTable tableName="pets">
            <column autoIncrement="true" name="id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_pets"/>
            </column>
            <column name="name" type="VARCHAR(30)"/>
            <column name="birth_date" type="date"/>
            <column name="type_id" type="INTEGER">
                <constraints nullable="false"/>
            </column>
            <column name="owner_id" type="INTEGER">
                <constraints nullable="false"/>
            </column>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-7">
        <createTable tableName="vets">
            <column autoIncrement="true" name="id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_vets"/>
            </column>
            <column name="first_name" type="VARCHAR(30)"/>
            <column name="last_name" type="VARCHAR(30)"/>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-8">
        <createTable tableName="owners">
            <column autoIncrement="true" name="id" type="INTEGER">
                <constraints nullable="false" primaryKey="true" primaryKeyName="pk_owners"/>
            </column>
            <column name="first_name" type="VARCHAR(30)"/>
            <column name="last_name" type="VARCHAR(30)"/>
            <column name="address" type="VARCHAR(255)"/>
            <column name="city" type="VARCHAR(80)"/>
            <column name="telephone" type="VARCHAR(20)"/>
        </createTable>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-9">
        <createIndex indexName="idx_types_name" tableName="types">
            <column name="name"/>
        </createIndex>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-10">
        <createIndex indexName="idx_specialties_name" tableName="specialties">
            <column name="name"/>
        </createIndex>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-11">
        <addForeignKeyConstraint baseColumnNames="specialty_id" baseTableName="vet_specialties" constraintName="vet_specialties_specialty_id_fkey" deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" referencedTableName="specialties" validate="true"/>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-12">
        <createIndex indexName="idx_pets_name" tableName="pets">
            <column name="name"/>
        </createIndex>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-13">
        <addForeignKeyConstraint baseColumnNames="type_id" baseTableName="pets" constraintName="pets_type_id_fkey" deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" referencedTableName="types" validate="true"/>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-14">
        <addForeignKeyConstraint baseColumnNames="pet_id" baseTableName="visits" constraintName="visits_pet_id_fkey" deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" referencedTableName="pets" validate="true"/>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-15">
        <createIndex indexName="idx_vets_last_name" tableName="vets">
            <column name="last_name"/>
        </createIndex>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-16">
        <addForeignKeyConstraint baseColumnNames="vet_id" baseTableName="vet_specialties" constraintName="vet_specialties_vet_id_fkey" deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" referencedTableName="vets" validate="true"/>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-17">
        <createIndex indexName="idx_owners_last_name" tableName="owners">
            <column name="last_name"/>
        </createIndex>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-18">
        <addForeignKeyConstraint baseColumnNames="owner_id" baseTableName="pets" constraintName="pets_owner_id_fkey" deferrable="false" initiallyDeferred="false" onDelete="NO ACTION" onUpdate="NO ACTION" referencedColumnNames="id" referencedTableName="owners" validate="true"/>
    </changeSet>
    <changeSet author="fastcode" id="1603018409941-19">
    	<loadData encoding="UTF-8" file="db/data/owners.csv" separator="," tableName="owners"/>
		</changeSet>
		    <changeSet author="fastcode" id="1603018409941-22">
    	<loadData encoding="UTF-8" file="db/data/types.csv" separator="," tableName="types"/>
		</changeSet>
    <changeSet author="fastcode" id="1603018409941-20">
    	<loadData encoding="UTF-8" file="db/data/pets.csv" separator="," tableName="pets"/>
		</changeSet>
		<changeSet author="fastcode" id="1603018409941-24">
    	<loadData encoding="UTF-8" file="db/data/vets.csv" separator="," tableName="vets"/>
		</changeSet>
    <changeSet author="fastcode" id="1603018409941-21">
    	<loadData encoding="UTF-8" file="db/data/specialties.csv" separator="," tableName="specialties"/>
		</changeSet>
    <changeSet author="fastcode" id="1603018409941-23">
    	<loadData encoding="UTF-8" file="db/data/vet_specialties.csv" separator="," tableName="vet_specialties"/>
		</changeSet>
    <changeSet author="fastcode" id="1603018409941-25">
    	<loadData encoding="UTF-8" file="db/data/visits.csv" separator="," tableName="visits"/>
		</changeSet>
</databaseChangeLog>
