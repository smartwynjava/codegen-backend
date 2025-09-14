############### Should change properties in prod profile ############### 

############# Core Properties #############

spring.datasource.url=
spring.datasource.username=
spring.datasource.password=
spring.datasource.driverClassName=

<#if Schema?? && ConnectionStringInfo.database != "h2">
spring.jpa.properties.hibernate.default_schema=
<#if History>
javers.sqlSchema=
</#if>
</#if>

<#if ProcessManagement>
spring.jpa.properties.hibernate.hbm2ddl.schema_filter_provider=
</#if>
server.port=

<#if Properties??>
<#if AuthenticationType == "ldap">
# LDAP Server Setup - /login

fastCode.ldap.contextsourceurl=
fastCode.ldap.manager.dn=
fastCode.ldap.manager.password=
fastCode.ldap.usersearchbase=
fastCode.ldap.usersearchfilter=
fastCode.ldap.logon.name =
<#if !UserOnly>
fastCode.ldap.groupsearchbase=
fastCode.ldap.groupsearchfilter=
fastCode.ldap.useronly=false
<#else>
fastCode.ldap.useronly=true
</#if>

<#elseif AuthenticationType == "oidc">
#OIDC

spring.security.oauth2.client.registration.oidc.client-id=
spring.security.oauth2.client.provider.oidc.issuer-uri=
</#if>
</#if>

fastCode.offset.default=
fastCode.limit.default=
fastCode.sort.direction.default=

############# SSL Properties #############

# The keystore format
server.ssl.key-store-type=

# The path to the keystore containing the certificate
server.ssl.key-store=

# The password used to generate the certificate
server.ssl.key-store-password=

# The alias mapped to the certificate
server.ssl.key-alias=

############# AddOns Properties #############

<#if Email || EmailApi || AuthenticationType == "database">
#Email
spring.mail.username=
spring.mail.password=
spring.mail.host=
spring.mail.port=
spring.mail.test-connection=

# Other properties
spring.mail.properties.mail.smtp.ssl.trust=
spring.mail.properties.mail.transport.protocol=
spring.mail.properties.mail.smtp.auth=
spring.mail.properties.mail.smtp.connectiontimeout=
spring.mail.properties.mail.smtp.timeout=
spring.mail.properties.mail.smtp.writetimeout=

# TLS for mail
spring.mail.properties.mail.smtp.starttls.enable=
</#if>

<#if Scheduler>
#Scheduler

fastCode.jobs.default=
</#if>