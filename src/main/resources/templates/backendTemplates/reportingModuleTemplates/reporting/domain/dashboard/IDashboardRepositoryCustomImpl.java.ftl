package [=PackageName].domain.dashboard;

import java.util.ArrayList;
import java.util.List;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import [=PackageName].application.dashboard.dto.DashboardDetailsOutput;

@Repository("dashboardRepositoryCustomImpl")
@SuppressWarnings({"unchecked"})
public class IDashboardRepositoryCustomImpl implements IDashboardRepositoryCustom {

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired 
	private Environment env;

	@Override
	public Page<DashboardDetailsOutput> getAllDashboardsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String search, Pageable pageable) {
		String schema = env.getProperty("spring.jpa.properties.hibernate.default_schema");
		<#if !IncludeSharing>
		String qlString = String.format(""
				+ "SELECT d.id, rep.dashboard_version, rep.description, rep.title, d.is_published, rep.is_refreshed, "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " us.user_name,"
				<#elseif AuthenticationType!="none" && UserInput??>
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				+ " us.[=DescriptiveField[AuthenticationTable].fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case],"
				<#else>
   				<#if AuthenticationFields??>
   				<#list AuthenticationFields as authKey,authValue>
   				<#if authKey== "UserName">
   				+ " us.[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case],"
				</#if>
   				</#list>
   				</#if>
   				</#if>
				</#if>
				+ "<#if (AuthenticationType!="none" && !UserInput??)>rep.user_id"<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>, </#list>"</#if>
				+ " FROM ((%s.dashboard d "
				+ " RIGHT OUTER JOIN "
				+ "  (SELECT dv.* "
				+ "   FROM "
				+ "        %s.dashboardversion dv "
				+ "   WHERE "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ "   dv.user_id = :userId "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ "   dv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first]"
				</#list>
				</#if>
				+ "     AND (cast(:search as varchar) is null OR dv.title like cast(:search as varchar)) "
				+ "     AND dv.dashboard_version = 'running' ) AS rep ON rep.dashboard_id = d.id "
                <#if (AuthenticationType!="none" && !UserInput??)>
				+ " AND d.owner_id = rep.user_id )"
				+ " JOIN  ( "
                + "SELECT id,user_name FROM %s.f_user where id = :userId) AS us ON us.id = rep.user_id)"
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " AND d.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]"
				</#list>
				+ " ) JOIN  ( "
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				+ " SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !DescriptiveField[AuthenticationTable].isPrimaryKey>,[=DescriptiveField[AuthenticationTable].fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> FROM %s.[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>,</#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)"
				<#else>
   				<#if AuthenticationFields??>
   				<#list AuthenticationFields as authKey,authValue>
   				<#if authKey== "UserName">
   				+ " SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !PrimaryKeys[authValue.fieldName]??>,[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> FROM %s.[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>and </#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)"
				</#if>
   				</#list>
   				</#if>
   				</#if>
				</#if>
		         ,schema,schema,schema);
		<#else>
		String qlString = String.format(""
				+ "SELECT rep.id, rep.dashboard_version, rep.description, rep.title, rep.is_published, "
				+ "rep.is_shareable,rep.shared_with_others, rep.shared_with_me,"
				+ "       ru.is_resetted, "
				+ "       ru.owner_sharing_status, "
				+ "       ru.recipient_sharing_status, "
				+ "       ru.editable, "
				+ "       ru.is_assigned_by_role, "
				+ "       ru.is_refreshed, "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " us.user_name,"
				<#elseif AuthenticationType!="none" && UserInput??>
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				+ " us.[=DescriptiveField[AuthenticationTable].fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case],"
				<#else>
   				<#if AuthenticationFields??>
   				<#list AuthenticationFields as authKey,authValue>
   				<#if authKey== "UserName">
   				+ " us.[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case],"
				</#if>
   				</#list>
   				</#if>
   				</#if>
				</#if>
				+ "<#if (AuthenticationType!="none" && !UserInput??)>rep.user_id, rep.owner_id "<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case], rep.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>, </#list>"</#if>
				+ " FROM ((%s.dashboarduser ru "
				+ " RIGHT OUTER JOIN "
				+ "  (SELECT rv.*, r.id, r.is_published, r.is_shareable,"
				+ "<#if (AuthenticationType!="none" && !UserInput??)>r.owner_id, "
				<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>r.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case],</#list>"
				</#if>
				+ "          (CASE "
				+ "               WHEN rv.dashboard_id NOT IN "
				+ "                      (SELECT dashboard_id "
				+ "                       FROM %s.dashboarduser ru "
				+ "                       WHERE ru.dashboard_id = rv.dashboard_id) THEN 0 "
				+ "               ELSE 1 "
				+ "           END) AS shared_with_others, "
				+ "          (CASE "
				+ "               WHEN "
				+ "                      (SELECT count(*)"
				+ "                       FROM %s.dashboarduser ru WHERE"
				+ " <#if (AuthenticationType!="none" && !UserInput??)> ru.user_id =rv.user_id "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				ru.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>and </#list>"
				</#if>
				+ "                         AND ru.dashboard_id = rv.dashboard_id) > 0 THEN 1 "
				+ "               ELSE 0 "
				+ "           END) AS shared_with_me "
				+ "   FROM %s.dashboard r, "
				+ "        %s.dashboardversion rv "
				+ "   WHERE rv.dashboard_id = r.id "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ "   AND rv.user_id = :userId "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ "   AND rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first]"
				</#list>
				</#if>
				+ "     AND (cast(:search as varchar) is null OR rv.title like cast(:search as varchar)) "
				+ "     AND rv.dashboard_version = 'running' ) AS rep ON ru.dashboard_id = rep.id "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " and ru.user_id = rep.user_id )"
				+ " JOIN  ( "
                + "SELECT id,user_name FROM %s.f_user where id = :userId) AS us ON us.id = rep.user_id)"
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " and ru.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]"
				</#list>
				+ " ) JOIN  ( "
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				+ " SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !DescriptiveField[AuthenticationTable].isPrimaryKey>,[=DescriptiveField[AuthenticationTable].fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> FROM %s.[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>,</#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)"
				<#else>
   				<#if AuthenticationFields??>
   				<#list AuthenticationFields as authKey,authValue>
   				<#if authKey== "UserName">
   				+ " SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !PrimaryKeys[authValue.fieldName]??>,[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> FROM %s.[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>and </#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)"
				</#if>
   				</#list>
   				</#if>
   				</#if>
				</#if>
				+ " WHERE (ru.recipient_sharing_status IS NULL OR ru.recipient_sharing_status=true)" ,schema,schema,schema,schema,schema,schema);
		</#if>
		Query query = 
				entityManager.createNativeQuery(qlString)
				<#if (AuthenticationType!="none" && !UserInput??)>
				.setParameter("userId",userId)
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				.setParameter("user[=key?cap_first]",user[=key?cap_first])
				</#list>
				</#if>
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());
		List<Object[]> results = query.getResultList();
		List<DashboardDetailsOutput> finalResults = new ArrayList<>();
		
		for(Object[] obj : results){
			DashboardDetailsOutput dashboardDetails = new DashboardDetailsOutput();

			// Here you manually obtain value from object and map to your pojo setters
			dashboardDetails.setId(obj[0] !=null ? Long.parseLong(obj[0].toString()) : null);
			dashboardDetails.setDashboardVersion(obj[1] !=null ? (obj[1].toString()) : null);
			dashboardDetails.setDescription(obj[2] !=null ? (obj[2].toString()) : null);
			dashboardDetails.setTitle(obj[3]!=null ? (obj[3].toString()) : null);
	
			dashboardDetails.setIsPublished(obj[4] != null && obj[4].toString().equals("true"));
			<#if IncludeSharing>
			dashboardDetails.setIsShareable(obj[5] != null && obj[5].toString().equals("true"));
			dashboardDetails.setSharedWithOthers(Integer.parseInt(obj[6].toString()) == 0 ? false :true);
			dashboardDetails.setSharedWithMe(Integer.parseInt(obj[7].toString()) == 0 ? false :true);
			
			
			dashboardDetails.setIsResetted(obj[8] != null && obj[8].toString().equals("true"));
			dashboardDetails.setOwnerSharingStatus(obj[9] != null && obj[9].toString().equals("true"));
			dashboardDetails.setRecipientSharingStatus(obj[10] != null && obj[10].toString().equals("true"));
			dashboardDetails.setEditable(obj[11] != null && obj[11].toString().equals("true"));
			dashboardDetails.setIsAssignedByRole(obj[12] != null && obj[12].toString().equals("true"));
			dashboardDetails.setIsRefreshed(obj[13] != null && obj[13].toString().equals("true"));
			dashboardDetails.setOwnerDescriptiveField(obj[14] != null ? (obj[14].toString()) : null);
			
			<#assign count = 15>
			<#if (AuthenticationType!="none" && !UserInput??)>
            dashboardDetails.setUserId(obj[15]!=null ? Long.parseLong(obj[15].toString()) : null);
            dashboardDetails.setOwnerId(obj[16]!=null ? Long.parseLong(obj[16].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "string">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "integer">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]]!=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            </#if>
            <#assign count= count + 1>
            </#list>
            </#if>
            <#else>
            <#assign count = 5>
            dashboardDetails.setIsRefreshed(obj[[=count]] != null && obj[[=count]].toString().equals("true"));
            <#assign count= count + 1>
            dashboardDetails.setOwnerDescriptiveField(obj[[=count]] != null ? (obj[[=count]].toString()) : null);
			<#assign count= count + 1>
			<#if (AuthenticationType!="none" && !UserInput??)>
            dashboardDetails.setUserId(obj[[=count]] !=null ? Long.parseLong(obj[[=count]].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "string">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "integer">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            </#if>
            <#assign count= count + 1>
            </#list>
            </#if>
            </#if>
			finalResults.add(dashboardDetails);

		}
		int totalRows = results.size();

		Page<DashboardDetailsOutput> result = new PageImpl<DashboardDetailsOutput>(finalResults, pageable, totalRows);

		return result;
	}

<#if IncludeSharing>
	@Override
	public Page<DashboardDetailsOutput> getSharedDashboardsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String search, Pageable pageable) {
		
		String schema = env.getProperty("spring.jpa.properties.hibernate.default_schema");
		
		String qlString = "SELECT rv.dashboard_id, rv.dashboard_version, rv.description, rv.title,"
				+ "u.editable,"
				+ "u.is_assigned_by_role,"
				+ "u.is_refreshed,"
				+ "u.is_resetted,"
				+ "u.owner_sharing_status,"
				+ "u.recipient_sharing_status,"
				+ "r.is_shareable, "
				+ "<#if (AuthenticationType!="none" && !UserInput??)> rv.user_id,r.owner_id"
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value> rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case], r.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]<#sep>, </#list>"
				</#if>
				+ " FROM "+ schema +".dashboardversion rv, "
				+ schema+".dashboarduser u, " + schema+".dashboard r "
				+ "WHERE rv.dashboard_id IN " + 
					"(SELECT dashboard_id "
						+ "FROM "+ schema +".dashboarduser WHERE"
						<#if (AuthenticationType!="none" && !UserInput??)>
				        + " user_id =rv.user_id  and "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				        + " user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] and"
				</#list>
				</#if>
						+ " rv.dashboard_id= dashboard_id) " 
				+ " and rv.dashboard_id = u.dashboard_id "
				+ " and rv.dashboard_id = r.id "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " and rv.user_id =:userId "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " and rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =:user[=key?cap_first]"
				</#list>
				</#if>
				+ " and rv.dashboard_version = 'running' "
				+ "AND " + 
				"(cast(:search as varchar) is null OR rv.title ilike cast(:search as varchar))";

		Query query = 
				entityManager.createNativeQuery(qlString)
				<#if (AuthenticationType!="none" && !UserInput??)>
				.setParameter("userId",userId)
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				.setParameter("user[=key?cap_first]",user[=key?cap_first])
				</#list>
				</#if>
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());
		List<Object[]> results = query.getResultList();
		List<DashboardDetailsOutput> finalResults = new ArrayList<>();
		for(Object[] obj : results){
			DashboardDetailsOutput dashboardDetails = new DashboardDetailsOutput();

			// Here you manually obtain value from object and map to your pojo setters
			dashboardDetails.setId(obj[0]!=null ? Long.parseLong(obj[0].toString()) : null);
			dashboardDetails.setDashboardVersion(obj[1] !=null ? (obj[1].toString()) : null);
			dashboardDetails.setDescription(obj[2] !=null ? (obj[2].toString()) : null);
			dashboardDetails.setTitle(obj[3] !=null ? (obj[3].toString()) : null);
			dashboardDetails.setEditable(obj[4].toString().equals("true"));
			dashboardDetails.setIsAssignedByRole(obj[5].toString().equals("true"));
			dashboardDetails.setIsRefreshed(obj[6].toString().equals("true"));
			dashboardDetails.setIsResetted(obj[7].toString().equals("true"));
			dashboardDetails.setOwnerSharingStatus(obj[8].equals("true"));
			dashboardDetails.setRecipientSharingStatus(obj[9].toString().equals("true"));
			dashboardDetails.setIsShareable(obj[10].toString().equals("true"));
			dashboardDetails.setSharedWithMe(true);
            <#assign count = 11>
			<#if (AuthenticationType!="none" && !UserInput??)>
            dashboardDetails.setUserId(obj[11]!=null ? Long.parseLong(obj[11].toString()) : null);
            dashboardDetails.setOwnerId(obj[12]!=null ? Long.parseLong(obj[12].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "string">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "integer">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            </#if>
            <#assign count= count + 1>
            </#list>
            </#if>
			finalResults.add(dashboardDetails);
		}


		int totalRows = results.size();

		Page<DashboardDetailsOutput> result = new PageImpl<DashboardDetailsOutput>(finalResults, pageable, totalRows);

		return result;
	}
</#if>

	@Override
	public Page<DashboardDetailsOutput> getAvailableDashboardsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>,Long reportId, String search, Pageable pageable) {
			String schema = env.getProperty("spring.jpa.properties.hibernate.default_schema");
		<#if !IncludeSharing>
		String qlString= ""
		       + "SELECT d.id, dv.dashboard_version, dv.description, dv.title , d.is_published, "
		       + "<#if (AuthenticationType!="none" && !UserInput??)> dv.user_id "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>dv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>, </#list>"
				</#if>
				+ " FROM "+ schema +".dashboard d, "+ schema +".dashboardversion dv "
				+ "	WHERE dv.dashboard_id = d.id "
					<#if (AuthenticationType!="none" && !UserInput??)>
				+ " AND dv.user_id = :userId "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " AND dv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =:user[=key?cap_first] "
				</#list>
				</#if>
				+ "	 AND dv.dashboard_id NOT IN "
				+ "	(SELECT dashboard_id AS id "
				+ "	FROM "+ schema +".dashboardversionreport "
				+ "	WHERE report_id = :reportId "
				+ "	GROUP BY (report_id, dashboard_id)) "
				+ "	AND dv.dashboard_version = 'running' "
				+ "	   AND (cast(:search as varchar) is null OR dv.title like cast(:search as varchar))";
		<#else>
		String qlString= ""
		       + "SELECT d.id, dv.dashboard_version, dv.description, dv.title , d.is_published, d.is_shareable, "
		       + "<#if (AuthenticationType!="none" && !UserInput??)> dv.user_id, d.owner_id"
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>dv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case], d.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]<#sep>, </#list>"
				</#if>
				+ " FROM "+ schema +".dashboard d, "+ schema +".dashboardversion dv "
				+ "	WHERE dv.dashboard_id = d.id "
					<#if (AuthenticationType!="none" && !UserInput??)>
				+ " AND dv.user_id = :userId "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " AND dv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =:user[=key?cap_first] "
				</#list>
				</#if>
				+ "	 AND dv.dashboard_id NOT IN "
				+ "	(SELECT dashboard_id AS id "
				+ "	FROM "+ schema +".dashboardversionreport "
				+ "	WHERE report_id = :reportId "
				+ "	GROUP BY (report_id, dashboard_id)) "
				+ "	AND dv.dashboard_id NOT IN "
				+ "	(SELECT dashboard_id AS id FROM " + schema + ".dashboarduser WHERE " 
					<#if (AuthenticationType!="none" && !UserInput??)>
				+ " user_id = :userId AND "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =:user[=key?cap_first] AND " 
				</#list>
				</#if> 
				+ " editable = false) AND dv.dashboard_version = 'running' "
				+ "	   AND (cast(:search as varchar) is null OR dv.title like cast(:search as varchar))";
		</#if>
		Query query = 
				entityManager.createNativeQuery(qlString)
				<#if (AuthenticationType!="none" && !UserInput??)>
				.setParameter("userId",userId)
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				.setParameter("user[=key?cap_first]",user[=key?cap_first])
				</#list>
				</#if>
				.setParameter("reportId",reportId)
				.setParameter("search","%" + search + "%")
				.setFirstResult(pageable.getPageNumber() * pageable.getPageSize())
				.setMaxResults(pageable.getPageSize());
		List<Object[]> results = query.getResultList();
		List<DashboardDetailsOutput> finalResults = new ArrayList<>();
		
		for(Object[] obj : results) {
			DashboardDetailsOutput dashboardDetails = new DashboardDetailsOutput();

			// Here you manually obtain value from object and map to your pojo setters
			dashboardDetails.setId(obj[0]!=null ? Long.parseLong(obj[0].toString()) : null);
			dashboardDetails.setDashboardVersion(obj[1]!=null ? (obj[1].toString()) : null);
			dashboardDetails.setDescription(obj[2]!=null ? (obj[2].toString()) : null);
			dashboardDetails.setTitle(obj[3]!=null ? (obj[3].toString()) : null);
	
			dashboardDetails.setIsPublished(obj[4].toString().equals("true"));
			<#if IncludeSharing>
			dashboardDetails.setIsShareable(obj[5].toString().equals("true"));
            <#assign count = 6>
			<#if (AuthenticationType!="none" && !UserInput??)>
            dashboardDetails.setUserId(obj[6] !=null ? Long.parseLong(obj[6].toString()) : null);
            dashboardDetails.setOwnerId(obj[7] !=null ? Long.parseLong(obj[7].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "string">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "integer">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]]!=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            dashboardDetails.setOwner[=key?cap_first](obj[[=count]]!=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            </#if>
            <#assign count= count + 1>
            </#list>
            </#if>
            <#else>
            <#assign count = 5>
			<#if (AuthenticationType!="none" && !UserInput??)>
            dashboardDetails.setUserId(obj[[=count]]!=null ? Long.parseLong(obj[[=count]].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]]!=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "string">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]]!=null ? (obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "integer">
            dashboardDetails.setUser[=key?cap_first](obj[[=count]]!=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            </#if>
            <#assign count= count + 1>
            </#list>
            </#if>
            </#if>
			finalResults.add(dashboardDetails);
		}
		
		int totalRows = results.size();
		Page<DashboardDetailsOutput> result = new PageImpl<DashboardDetailsOutput>(finalResults, pageable, totalRows);

		return result;
	}

}
