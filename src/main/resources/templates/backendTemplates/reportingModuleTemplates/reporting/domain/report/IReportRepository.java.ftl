package [=PackageName].domain.report;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.util.List;

import [=PackageName].domain.report.Report;

@Repository("reportRepository")
public interface IReportRepository extends JpaRepository<Report, Long> , QuerydslPredicateExecutor<Report> , IReportRepositoryCustom {

	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Report r where r.id = ?1 and r.user.id = ?2")
	Report findByReportIdAnd[=AuthenticationTable]Id(Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=2>
	@Query("select r from Report r where r.id = ?1 and<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i] <#assign i= i + 1><#sep> and</#list>")
	Report findByReportIdAnd[=AuthenticationTable]Id(Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
    </#if>
    
    <#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Report r where r.user.id = ?1")
	List<Report> findBy[=AuthenticationTable]Id(Long userId);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Report r where<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i]<#assign i = i + 1><#sep> and</#list>")
	List<Report> findBy[=AuthenticationTable]Id(<#list PrimaryKeys as key,value>[=value?cap_first] [=key?uncap_first] <#sep>,</#list>);
	</#if>
}
