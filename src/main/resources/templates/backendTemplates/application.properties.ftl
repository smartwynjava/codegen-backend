spring.profiles.active= dev

############### Should not change any property in application.properties ############### 

############# Core Properties #############

spring.application.name=[=AppName]
spring.main.banner-mode=off
spring.jackson.serialization.fail-on-empty-beans=false
spring.jpa.properties.hibernate.enable_lazy_load_no_trans=true
spring.jpa.properties.hibernate.jdbc.lob.non_contextual_creation=true
spring.main.allow-bean-definition-overriding=true

#application context path
server.servlet.contextPath=/
spring.jpa.hibernate.naming.physical-strategy=org.hibernate.boot.model.naming.PhysicalNamingStrategyStandardImpl

#Liquibase
spring.liquibase.change-log=classpath:db/changelog/db.changelog-master.xml

############# SSL Properties #############

# Enable SSL
server.ssl.enabled=true

############# AddOns Properties #############
<#if History>
#History

springdoc.paths-to-exclude = /audit/**
</#if>

<#if EmailApi || DocumentApi>
#Document Management Api

spring.content.fs.filesystem-root=src/main/java
</#if>
<#if Scheduler>
#Scheduler

quartz.enabled=true
</#if>

<#if Email>
mjmlFile.base.dir= [=MjmlTempPath]
mjmlFile.path=${mjmlFile.base.dir}/%s.mjml
</#if>