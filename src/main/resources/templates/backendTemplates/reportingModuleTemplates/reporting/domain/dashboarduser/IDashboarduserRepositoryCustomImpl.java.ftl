package [=PackageName].domain.dashboarduser;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];

@Repository("dashboarduserRepositoryCustomImpl")
@SuppressWarnings({"unchecked", "rawtypes"})
public class IDashboarduserRepositoryCustomImpl implements IDashboarduserRepositoryCustom {

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired 
	private Environment env;

	@Override
	public Page<[=AuthenticationTable]> getAvailableDashboardusersList(Long dashboardId, String search, Pageable pageable) {
		String schema = env.getProperty("spring.jpa.properties.hibernate.default_schema");
		String qlString = String.format(""
				+ "SELECT * "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " FROM %s.f_user e WHERE "
				+ " e.id NOT IN "
				+ "    (SELECT user_id FROM %s.dashboarduser "
                + " WHERE dashboard_id = :dashboardId"
                + " AND owner_sharing_status = TRUE )"
				<#elseif AuthenticationType!="none" && UserInput??>
				+ " FROM %s.[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] e WHERE "
				<#list PrimaryKeys as key,value>
				+ " e.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] NOT IN "
				+ "    (SELECT "
				+ "user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]"
				+ " FROM %s.dashboarduser "
				+ "WHERE dashboard_id = :dashboardId "
				+ "AND owner_sharing_status = TRUE ) <#sep>AND " </#list>"
				</#if>
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ "  AND e.id NOT IN "
				+ "    (SELECT "
				+ " owner_id "
				+ "     FROM %s.dashboard "
				+ "     WHERE id = :dashboardId) "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ "  AND e.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] NOT IN "
				+ "    (SELECT "
				+ "owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]"
				+ "     FROM %s.dashboard "
				+ "     WHERE id = :dashboardId)"</#list>
				</#if>
				<#if (AuthenticationType!="none" && !UserInput??)>
		        + "  AND (cast(:search as varchar) IS NULL "
				+ "       OR e.user_name ILIKE cast(:search as varchar))"
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].fieldName??>
   				+ "  AND (cast(:search as varchar) IS NULL "
				+ "       OR e.[=DescriptiveField[AuthenticationTable].fieldName?uncap_first] ILIKE cast(:search as varchar))"
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   				+ "  AND (cast(:search as varchar) IS NULL "
				+ "       OR e.[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] ILIKE cast(:search as varchar))"
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>   
				, schema,<#if (AuthenticationType!="none" && !UserInput??)>schema,schema<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>schema,schema<#sep>,  </#list></#if>);
		
		Query query = entityManager.createNativeQuery(qlString, [=AuthenticationTable].class)
				.setParameter("dashboardId",dashboardId)
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());
		List results = query.getResultList();
		int totalRows = results.size();

		Page<[=AuthenticationTable]> result = new PageImpl<[=AuthenticationTable]>(results, pageable, totalRows);

		return result;
	}
	
	@Override
	public Page<[=AuthenticationTable]> getDashboardusersList(Long dashboardId, String search, Pageable pageable) {
		String schema = env.getProperty("spring.jpa.properties.hibernate.default_schema");
		String qlString = String.format(""
				+ "SELECT * "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " FROM %s.f_user e WHERE "
				+ " e.id IN "
				+ "    (SELECT "
				+ "user_id"
				<#elseif AuthenticationType!="none" && UserInput??>
				+ " FROM %s.[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] e WHERE "
				<#list PrimaryKeys as key,value>
				+ " e.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] IN "
				+ "    (SELECT "
				+ " user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]"
				+ "     FROM %s.dashboarduser du"
				+ "     WHERE dashboard_id = :dashboardId "
				+ "       AND du.owner_sharing_status = TRUE ) <#sep> AND "</#list>"
				</#if>
				<#if (AuthenticationType!="none" && !UserInput??)>
		        + "  AND (cast(:search as varchar) IS NULL "
				+ "       OR e.user_name ILIKE cast(:search as varchar))"
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				+ "  AND (cast(:search as varchar) IS NULL "
				+ "       OR e.[=DescriptiveField[AuthenticationTable].fieldName?uncap_first] ILIKE cast(:search as varchar))"
   		<#else>
   		<#if AuthenticationFields??>
   		<#list AuthenticationFields as authKey,authValue>
   		<#if authKey== "UserName">
   				+ "  AND (cast(:search as varchar) IS NULL "
				+ "       OR e.[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] ILIKE cast(:search as varchar))"
   		</#if>
   		</#list>
   		</#if>
   		</#if> 
	</#if>   
				, schema,<#if (AuthenticationType!="none" && !UserInput??)>schema<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>schema<#sep>,  </#list></#if>);
		
		Query query = entityManager.createNativeQuery(qlString, [=AuthenticationTable].class)
				.setParameter("dashboardId",dashboardId)
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());

		List results = query.getResultList();
		int totalRows = results.size();

		Page<[=AuthenticationTable]> result = new PageImpl<[=AuthenticationTable]>(results, pageable, totalRows);

		return result;
	}
}
