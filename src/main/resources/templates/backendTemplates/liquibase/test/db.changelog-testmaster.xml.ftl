<?xml version="1.0" encoding="UTF-8"?>

<databaseChangeLog
  xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog
         http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.1.xsd">
         
         <#if DatasourceType == "postgresql">
         <include file="db/changelog/test/db.enums.xml" relativeToChangelogFile="false"/>
         </#if>
         <include file="db/changelog/test/db.schemaChangeLog.xml" relativeToChangelogFile="false"/>
         <include file="db/changelog/db.initialTables.xml" relativeToChangelogFile="false"/>
         <#if TestChangelogVersionCountList??>
         <#list TestChangelogVersionCountList as key>
  		 <include file="db/changelog/db.addVersionToExistingTables_[=key].xml" relativeToChangelogFile="false"/>
		 </#list>
		 </#if>
         <#if ReportingModule>
         <include file="db/changelog/db.reportingTables.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if PrevReportingModule?? && PrevReportingModule && !ReportingModule>
         <include file="db/changelog/db.dropReportingTables.xml" relativeToChangelogFile="false"/>
         </#if>
         
</databaseChangeLog>
