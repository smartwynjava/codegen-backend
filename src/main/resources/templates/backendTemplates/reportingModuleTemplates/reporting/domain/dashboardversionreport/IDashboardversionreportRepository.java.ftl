package [=PackageName].domain.dashboardversionreport;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.util.List;
import java.time.*;

import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;
import [=PackageName].domain.dashboardversionreport.DashboardversionreportId;

@Repository("dashboardversionreportRepository")
public interface IDashboardversionreportRepository extends JpaRepository<Dashboardversionreport, DashboardversionreportId>,QuerydslPredicateExecutor<Dashboardversionreport> {

    <#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboardversionreport r where r.dashboardversionEntity.dashboardId = ?1 and r.dashboardversionEntity.dashboardVersion =?2 and r.dashboardversionEntity.userId = ?3")
	List<Dashboardversionreport> findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(Long dashboardId, String version, Long userId);

	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=3>
	@Query("select r from Dashboardversionreport r where r.dashboardversionEntity.dashboardId = ?1 and r.dashboardversionEntity.dashboardVersion =?2 and<#list PrimaryKeys as key,value> r.dashboardversionEntity.user[=key?cap_first]=?[=i] <#assign i = i + 1><#sep>and </#list>")
	List<Dashboardversionreport> findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(Long dashboardId, String version, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
    </#if>
    
	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboardversionreport r where r.dashboardversionEntity.dashboardId = ?1 and r.dashboardversionEntity.dashboardVersion =?2 and r.dashboardversionEntity.userId = ?3 ORDER BY r.orderId DESC")
	List<Dashboardversionreport> findByDashboardIdAndVersionAnd[=AuthenticationTable]IdInDesc(Long id, String version, Long userId);
   
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=3>
	@Query("select r from Dashboardversionreport r where r.dashboardversionEntity.dashboardId = ?1 and r.dashboardversionEntity.dashboardVersion =?2 and<#list PrimaryKeys as key,value> r.dashboardversionEntity.user[=key?cap_first]=?[=i] <#assign i = i + 1><#sep>and </#list> ORDER BY r.orderId DESC")
	List<Dashboardversionreport> findByDashboardIdAndVersionAnd[=AuthenticationTable]IdInDesc(Long id, String version, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
    </#if>

	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboardversionreport r where r.report.id = ?1 and r.dashboardversionEntity.userId = ?2 and r.dashboardversionEntity.dashboardVersion =?3")
	List<Dashboardversionreport> findByReportIdAnd[=AuthenticationTable]IdAndVersion(Long reportId, Long userId, String version);
   
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=2>
    @Query("select r from Dashboardversionreport r where r.report.id = ?1 and<#list PrimaryKeys as key,value> r.dashboardversionEntity.user[=key?cap_first]=?[=i] <#assign i = i + 1><#sep>and </#list> and r.dashboardversionEntity.dashboardVersion =?[=i]")
	List<Dashboardversionreport> findByReportIdAnd[=AuthenticationTable]IdAndVersion(Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String version);
    </#if>
    
	@Query("select r from Dashboardversionreport r where r.dashboardversionEntity.dashboardId = ?1")
	List<Dashboardversionreport> findByDashboardId(Long dashboardId);
	
	@Query("select r from Dashboardversionreport r where r.report.id = ?1")
	List<Dashboardversionreport> findByReportId(Long reportId);

    <#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboardversionreport r where r.dashboardversionEntity.dashboardId = ?1 and r.report.id = ?2 and r.dashboardversionEntity.userId <> ?3 and r.dashboardversionEntity.dashboardVersion =?4")
	List<Dashboardversionreport> findByIdIf[=AuthenticationTable]IdNotSame(Long dashboardId, Long reportId, Long userId, String version);

	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=3>
    @Query("select r from Dashboardversionreport r where r.dashboardversionEntity.dashboardId = ?1 and r.report.id = ?2 and<#list PrimaryKeys as key,value> r.dashboardversionEntity.user[=key?cap_first] != ?[=i] <#assign i = i + 1><#sep>and </#list> and r.dashboardversionEntity.dashboardVersion =?[=i]")
	List<Dashboardversionreport> findByIdIf[=AuthenticationTable]IdNotSame(Long dashboardId,Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String version);
    </#if>

	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboardversionreport r where r.dashboardversionEntity.userId = ?1")
	List<Dashboardversionreport> findBy[=AuthenticationTable]Id(Long userId);

	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Dashboardversionreport r where <#list PrimaryKeys as key,value>r.dashboardversionEntity.user[=key?cap_first]=?[=i] <#assign i = i + 1><#sep>and </#list>")
	List<Dashboardversionreport> findBy[=AuthenticationTable]Id( <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value?cap_first] [=key?uncap_first] <#sep>,</#list></#if>);
	</#if>
}
