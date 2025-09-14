org.quartz.scheduler.rmi.export=true
org.quartz.scheduler.rmi.createRegistry=true
org.quartz.scheduler.rmi.registryHost=localhost
org.quartz.scheduler.rmi.registryPort=1099
org.quartz.threadPool.class=org.quartz.simpl.SimpleThreadPool
org.quartz.threadPool.threadCount=20
#Quartz Server Properties
quartz.scheduler.instanceName=ServerScheduler
org.quartz.scheduler.instanceId=AUTO
org.quartz.scheduler.skipUpdateCheck=true
org.quartz.scheduler.jobFactory.class=org.quartz.simpl.SimpleJobFactory
org.quartz.jobStore.class=org.quartz.impl.jdbcjobstore.JobStoreTX
<#if ConnectionStringInfo.database == "postgresql">
org.quartz.jobStore.driverDelegateClass=org.quartz.impl.jdbcjobstore.PostgreSQLDelegate
<#elseif ConnectionStringInfo.database == "mysql" || ConnectionStringInfo.database == "h2">
org.quartz.jobStore.driverDelegateClass=org.quartz.impl.jdbcjobstore.StdJDBCDelegate
<#elseif ConnectionStringInfo.database == "oracle">
org.quartz.jobStore.driverDelegateClass=org.quartz.impl.jdbcjobstore.oracle.OracleDelegate
<#elseif ConnectionStringInfo.database == "sqlserver">
org.quartz.jobStore.driverDelegateClass=org.quartz.impl.jdbcjobstore.MSSQLDelegate
</#if>
org.quartz.jobStore.dataSource=quartzDataSource
org.quartz.jobStore.tablePrefix=QRTZ_
org.quartz.jobStore.isClustered=false
org.quartz.scheduler.misfirePolicy=doNothing
org.quartz.job-store-type=jdbc

#Database
<#if ConnectionStringInfo.database == "h2">
org.quartz.dataSource.quartzDataSource.URL=jdbc:postgresql://localhost:5432/timesheet?currentSchema=timesheet
org.quartz.dataSource.quartzDataSource.driver=org.postgresql.Driver
org.quartz.dataSource.quartzDataSource.user=postgres
org.quartz.dataSource.quartzDataSource.password=fastcode
<#else>
org.quartz.dataSource.quartzDataSource.URL=<#if ConnectionStringInfo??>[=ConnectionStringInfo.url]</#if>
org.quartz.dataSource.quartzDataSource.driver=<#if ConnectionStringInfo??>[=ConnectionStringInfo.driverName]</#if>
org.quartz.dataSource.quartzDataSource.user=[=ConnectionStringInfo.username]
org.quartz.dataSource.quartzDataSource.password=[=ConnectionStringInfo.password]
</#if>

org.quartz.dataSource.quartzDataSource.maxConnections=15
        