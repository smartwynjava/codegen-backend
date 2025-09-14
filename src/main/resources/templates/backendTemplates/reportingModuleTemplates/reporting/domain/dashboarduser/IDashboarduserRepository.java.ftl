package [=PackageName].domain.dashboarduser;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import [=PackageName].domain.dashboarduser.DashboarduserId;
import [=PackageName].domain.dashboarduser.Dashboarduser;

@Repository("dashboarduserRepository")
public interface IDashboarduserRepository extends JpaRepository<Dashboarduser, DashboarduserId>,
      QuerydslPredicateExecutor<Dashboarduser> , IDashboarduserRepositoryCustom{

	<#if (AuthenticationType!="none" && !UserInput??)>
    @Query("select r from Dashboarduser r where r.user.id = ?1")
	List<Dashboarduser> findBy[=AuthenticationTable]Id(Long userId);

	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i=1>
	@Query("select r from Dashboarduser r where<#list PrimaryKeys as key,value> r.[=AuthenticationTable?uncap_first].[=key?uncap_first]=?[=i]<#assign i = i + 1><#sep> and </#list>")
	List<Dashboarduser> findBy[=AuthenticationTable]Id(<#list PrimaryKeys as key,value>[=value?cap_first] [=key?uncap_first] <#sep>,</#list>);
	</#if>
	
	@Query("select r from Dashboarduser r where r.dashboard.id = ?1")
	List<Dashboarduser> findByDashboardId(Long id);
	
	@Transactional
	@Modifying
    @Query("UPDATE Dashboarduser r SET r.isRefreshed = ?1 WHERE r.dashboardId = ?2")
	List<Dashboarduser> updateRefreshFlag(Boolean refresh,Long dashboardId);
	
	@Transactional
	@Modifying
    @Query("UPDATE Dashboarduser r SET r.ownerSharingStatus = ?1 WHERE r.dashboardId = ?2")
	List<Dashboarduser> updateOwnerSharingStatus(Boolean status, Long dashboardId);
	
}
