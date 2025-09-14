<?xml version="1.0" encoding="UTF-8"?>

<databaseChangeLog
  xmlns="http://www.liquibase.org/xml/ns/dbchangelog"
  xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
  xsi:schemaLocation="http://www.liquibase.org/xml/ns/dbchangelog
         http://www.liquibase.org/xml/ns/dbchangelog/dbchangelog-3.1.xsd">
         
         <#if DatasourceType == "h2">
         <include file="db/changelog/db.timesheetTables.xml" relativeToChangelogFile="false"/>
         </#if>
         <include file="db/changelog/db.initialTables.xml" relativeToChangelogFile="false"/>
         <#list FileCountList as key>
  		 <include file="db/changelog/db.addVersionToExistingTables_[=key].xml" relativeToChangelogFile="false"/>
		 </#list>
         <#if Scheduler>
         <include file="db/changelog/db.quartzTables.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if ReportingModule>
         <include file="db/changelog/db.reportingTables.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if DocumentApi || EmailApi>
         <include file="db/changelog/db.documentApi.xml" relativeToChangelogFile="false"/>
         </#if>
          <#if EmailApi>
         <include file="db/changelog/db.emailApi.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if AuthenticationType != "none" || Email>
  		 <include file="db/changelog/db.data.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if PrevScheduler?? && PrevScheduler && !Scheduler>
         <include file="db/changelog/db.dropQuartzTables.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if PrevReportingModule?? && PrevReportingModule && !ReportingModule>
         <include file="db/changelog/db.dropReportingTables.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if PrevDocumentApi?? && PrevDocumentApi && !DocumentApi>
         <include file="db/changelog/db.dropDocumentApi.xml" relativeToChangelogFile="false"/>
         </#if>
         <#if PrevEmailApi?? && PrevEmailApi && !EmailApi>
         <include file="db/changelog/db.dropEmailApi.xml" relativeToChangelogFile="false"/>
         </#if>
</databaseChangeLog>
