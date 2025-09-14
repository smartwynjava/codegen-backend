<#if ConnectionStringInfo.database == "h2">
spring.h2.console.enabled=true
spring.h2.console.path=/h2
<#if Schema?? && Schema?has_content>
spring.datasource.url=jdbc:h2:~/[=Schema?upper_case]
</#if>
<#else>
spring.datasource.url=[=ConnectionStringInfo.url]
</#if>
spring.datasource.username=[=ConnectionStringInfo.username]
spring.datasource.password=[=ConnectionStringInfo.password]
spring.datasource.driverClassName=[=ConnectionStringInfo.driverName]

<#if Scheduler>
quartz.enabled=true
#spring.quartz.job-store-type=jdbc
#spring.quartz.jdbc.initialize-schema=always
</#if>
<#if ProcessManagement>
spring.jpa.properties.hibernate.hbm2ddl.schema_filter_provider=[=PackageName].domain.CustomSchemaFilterProvider
</#if>

spring.jpa.show-sql=true
#spring.jpa.generate-ddl=true
#spring.jpa.hibernate.ddl-auto=create