<#if ConnectionStringInfo.database == "h2">
url=jdbc:postgresql://localhost:5432/timesheet?currentSchema=timesheet
username=postgres
password=fastcode
driver=org.postgresql.Driver
defaultSchemaName=timesheet
<#else>
url=[=ConnectionStringInfo.url]
username=[=ConnectionStringInfo.username]
password=[=ConnectionStringInfo.password]
driver=[=ConnectionStringInfo.driverName]
<#if Schema?? && ConnectionStringInfo.database != "h2">
defaultSchemaName=[=Schema]
</#if>
</#if>
outputChangeLogFile=src/main/resources/db/changelog/db.changelog-0.1.xml