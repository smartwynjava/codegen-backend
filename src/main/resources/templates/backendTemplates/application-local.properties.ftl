<#if ConnectionStringInfo.database == "h2">
spring.h2.console.enabled=true
spring.h2.console.path=/h2

spring.datasource.url=[=ConnectionStringInfo.url];<#if Schema?? && Schema?has_content>INIT=CREATE SCHEMA IF NOT EXISTS [=Schema?upper_case];</#if>DB_CLOSE_DELAY=-1
<#else>
spring.datasource.url=[=ConnectionStringInfo.url]
</#if>
spring.datasource.username=[=ConnectionStringInfo.username]
spring.datasource.password=[=ConnectionStringInfo.password]
spring.datasource.driverClassName=[=ConnectionStringInfo.driverName]

<#if Scheduler>
quartz.enabled=true
</#if>
<#if ProcessManagement>
spring.jpa.properties.hibernate.hbm2ddl.schema_filter_provider=[=PackageName].domain.CustomSchemaFilterProvider
</#if>
spring.jpa.show-sql=true
#spring.jpa.generate-ddl=true
spring.jpa.hibernate.dialect=[=ConnectionStringInfo.dialect]

#spring.jpa.hibernate.ddl-auto=update

