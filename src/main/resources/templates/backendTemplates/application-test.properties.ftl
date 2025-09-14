############### Should not change any property in test profile ############### 

<#if ConnectionStringInfo.database == "h2">
<#if Schema?? && Schema?has_content>
spring.datasource.url=jdbc:postgresql://localhost:5432/timesheet?currentSchema=timesheet
spring.datasource.username=postgres
spring.datasource.password=fastcode
spring.datasource.driverClassName=org.postgresql.Driver

spring.jpa.properties.hibernate.default_schema=timesheet
</#if>
<#else>
spring.datasource.url=[=ConnectionStringInfo.url]
spring.datasource.username=[=ConnectionStringInfo.username]
spring.datasource.password=[=ConnectionStringInfo.password]
spring.datasource.driverClassName=[=ConnectionStringInfo.driverName]

<#if Schema?? && ConnectionStringInfo.database != "h2">
spring.jpa.properties.hibernate.default_schema=[=Schema]
</#if>
</#if>
<#if ConnectionStringInfo.database == "postgresql">
spring.jpa.hibernate.naming.physical-strategy=org.hibernate.boot.model.naming.PhysicalNamingStrategyStandardImpl
</#if>
spring.liquibase.enabled= true

# Disable SSL
server.ssl.enabled=false
#spring.liquibase.enabled=false
jdbc.basic.maxOpenPreparedStatements=-1

spring.jpa.show-sql=true
spring.jpa.hibernate.ddl-auto=none
spring.jpa.properties.hibernate.format_sql=true
spring.jpa.properties.hibernate.event.merge.entity_copy_observer=allow

<#if Properties??>
<#if AuthenticationType == "ldap">
# LDAP Server Setup - /login

fastCode.ldap.contextsourceurl=<#if Properties['fastCode.ldap.contextsourceurl']??>[=Properties['fastCode.ldap.contextsourceurl']]</#if>
fastCode.ldap.manager.dn=<#if Properties['fastCode.ldap.manager.dn']??>[=Properties['fastCode.ldap.manager.dn']]</#if>
fastCode.ldap.manager.password=<#if Properties['fastCode.ldap.manager.password']??>[=Properties['fastCode.ldap.manager.password']]</#if>
fastCode.ldap.usersearchbase=<#if Properties['fastCode.ldap.usersearchbase']??>[=Properties['fastCode.ldap.usersearchbase']]</#if>
fastCode.ldap.usersearchfilter=<#if Properties['fastCode.ldap.usersearchfilter']??>[=Properties['fastCode.ldap.usersearchfilter']]</#if>
fastCode.ldap.logon.name =<#if Properties['fastCode.ldap.logon.name']??>[=Properties['fastCode.ldap.logon.name']]</#if>
<#if !UserOnly>
fastCode.ldap.groupsearchbase=<#if Properties['fastCode.ldap.groupsearchbase']??>[=Properties['fastCode.ldap.groupsearchbase']]</#if>
fastCode.ldap.groupsearchfilter=<#if Properties['fastCode.ldap.groupsearchfilter']??>[=Properties['fastCode.ldap.groupsearchfilter']]</#if>
fastCode.ldap.useronly=false
<#else>
fastCode.ldap.useronly=true
</#if>

<#elseif AuthenticationType == "oidc">
#OIDC

spring.security.oauth2.client.registration.oidc.client-id=<#if Properties['spring.security.oauth2.client.registration.oidc.client-id']??>[=Properties['spring.security.oauth2.client.registration.oidc.client-id']]</#if>
spring.security.oauth2.client.provider.oidc.issuer-uri=<#if Properties['spring.security.oauth2.client.provider.oidc.issuer-uri']??>[=Properties['spring.security.oauth2.client.provider.oidc.issuer-uri']]</#if>
</#if>
</#if>

############# AddOns Properties #############

<#if Email || EmailApi || AuthenticationType == "database">
#Email
spring.mail.host=smtp.gmail.com
spring.mail.port=587
spring.mail.test-connection=false

# Other properties
spring.mail.properties.mail.smtp.ssl.trust=smtp.gmail.com
spring.mail.properties.mail.transport.protocol= smtp
spring.mail.properties.mail.smtp.auth=true
spring.mail.properties.mail.smtp.connectiontimeout=5000
spring.mail.properties.mail.smtp.timeout=5000
spring.mail.properties.mail.smtp.writetimeout=5000

# TLS for mail
spring.mail.properties.mail.smtp.starttls.enable=true
</#if>
<#if Scheduler>
#Scheduler
quartz.enabled=false
</#if>
