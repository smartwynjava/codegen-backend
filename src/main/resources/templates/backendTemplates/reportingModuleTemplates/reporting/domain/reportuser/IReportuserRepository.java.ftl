package [=PackageName].domain.reportuser;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import [=PackageName].domain.reportuser.Reportuser;
import [=PackageName].domain.reportuser.ReportuserId;

@Repository("reportuserRepository")
public interface IReportuserRepository extends JpaRepository<Reportuser, ReportuserId>,
QuerydslPredicateExecutor<Reportuser> ,IReportuserRepositoryCustom {

	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Reportuser r where r.user.id = ?1")
	List<Reportuser> findBy[=AuthenticationTable]Id(Long userId);
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Reportuser r where<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i]<#assign i = i + 1><#sep> and </#list>")
	List<Reportuser> findBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>);
    </#if>
	
	@Query("select r from Reportuser r where r.report.id = ?1")
	List<Reportuser> findByReportId(Long id);
	
	@Transactional
	@Modifying
    @Query("UPDATE Reportuser r SET r.isRefreshed = ?1 WHERE r.reportId = ?2")
	List<Reportuser> updateRefreshFlag(Boolean refresh,Long reportId);
	
	@Transactional
	@Modifying
    @Query("UPDATE Reportuser r SET r.ownerSharingStatus = ?1 WHERE r.reportId = ?2")
	List<Reportuser> updateOwnerSharingStatus(Boolean status, Long reportId);
}
