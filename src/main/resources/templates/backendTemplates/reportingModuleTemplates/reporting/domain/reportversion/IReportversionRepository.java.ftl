package [=PackageName].domain.reportversion;

import java.time.*;
import java.util.List;
import java.math.BigInteger;
import java.math.BigDecimal;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;

import [=PackageName].domain.reportversion.Reportversion;
import [=PackageName].domain.reportversion.ReportversionId;

@Repository("reportversionRepository")
public interface IReportversionRepository extends JpaRepository<Reportversion, ReportversionId>,QuerydslPredicateExecutor<Reportversion> {


    <#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Reportversion r where r.user.id = ?1 and r.reportVersion = ?2")
	Reportversion findByReportversionAnd[=AuthenticationTable]Id(Long userId, String version);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Reportversion r where<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i] <#assign i = i + 1><#sep>and </#list> and r.reportVersion = ?[=i]")
	Reportversion findByReportversionAnd[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String version);
    </#if>
    
    <#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Reportversion r where r.user.id = ?1 and r.report.id = ?2 and r.reportVersion = ?3")
	Reportversion findByReportIdAndVersionAnd[=AuthenticationTable]Id(Long userId,Long reportId, String version);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Reportversion r where<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i] <#assign i = i + 1><#sep>and </#list> and r.report.id = ?[=i]<#assign i = i + 1> and r.reportVersion = ?[=i]")
	Reportversion findByReportIdAndVersionAnd[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>,Long reportId, String version);
	</#if>
	
	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Reportversion r where r.user.id = ?1")
	List<Reportversion> findBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
	
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Reportversion r where<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i] <#assign i = i + 1><#sep>and </#list>")
	List<Reportversion> findBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
    </#if>
}
