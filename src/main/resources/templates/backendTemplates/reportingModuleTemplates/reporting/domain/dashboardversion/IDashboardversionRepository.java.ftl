package [=PackageName].domain.dashboardversion;

import java.time.*;
import java.util.List;
import java.math.BigInteger;
import java.math.BigDecimal;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;

import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.dashboardversion.DashboardversionId;

@Repository("dashboardversionRepository")
public interface IDashboardversionRepository extends JpaRepository<Dashboardversion, DashboardversionId>,QuerydslPredicateExecutor<Dashboardversion> {

	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboardversion r where r.dashboard.id = ?1 and r.user.id = ?2")
	Dashboardversion findByDashboardversionIdAnd[=AuthenticationTable]Id(Long dashboardversionId, Long userId);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=2>
	@Query("select r from Dashboardversion r where r.id = ?1 and<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i] <#assign i = i + 1><#sep>and </#list>")
	Dashboardversion findByDashboardversionIdAnd[=AuthenticationTable]Id(Long dashboardversionId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
    </#if>
	
    <#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboardversion r where r.user.id = ?1")
	List<Dashboardversion> findBy[=AuthenticationTable]Id(Long userId);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Dashboardversion r where<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i] <#assign i = i + 1><#sep>and </#list>")
	List<Dashboardversion> findBy[=AuthenticationTable]Id(<#list PrimaryKeys as key,value>[=value?cap_first] [=key?uncap_first] <#sep>,</#list>);
	</#if>

}
