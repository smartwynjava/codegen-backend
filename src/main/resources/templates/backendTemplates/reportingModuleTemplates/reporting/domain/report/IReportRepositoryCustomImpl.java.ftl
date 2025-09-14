package [=PackageName].domain.report;

import java.util.ArrayList;
import java.util.List;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import [=PackageName].application.report.dto.ReportDetailsOutput;

@Repository("reportRepositoryCustomImpl")
@SuppressWarnings({"unchecked"})
public class IReportRepositoryCustomImpl implements IReportRepositoryCustom {

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired 
	private Environment env;

	@Override
	public Page<ReportDetailsOutput> getAllReportsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String search, Pageable pageable) throws org.springframework.expression.ParseException {
		String schema = env.getProperty("spring.jpa.properties.hibernate.default_schema");
		
		<#if !IncludeSharing>
		String qlString = "" +
				"SELECT r.id, rep.report_version, rep.ctype," + 
				"   rep.description," + 
				"   rep.query, rep.report_type, rep.title,  r.is_published, rep.is_refreshed," + 
				<#if (AuthenticationType!="none" && !UserInput??)>
				"   us.user_name, " +
				<#elseif AuthenticationType!="none" && UserInput??>
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				"   us.[=DescriptiveField[AuthenticationTable].fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case], " +
				<#else>
   				<#if AuthenticationFields??>
   				<#list AuthenticationFields as authKey,authValue>
   				<#if authKey== "UserName">
   				"   us.[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case], " +
				</#if>
   				</#list>
   				</#if>
   				</#if>
				</#if>
				" <#if (AuthenticationType!="none" && !UserInput??)>rep.user_id " +<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> " +</#if>
				"   FROM (( " + schema + ".report r " + 
				"      RIGHT OUTER JOIN " + 
				"         (SELECT rv.* FROM " + schema + ".reportversion rv " + 
				"            WHERE " + 
				<#if (AuthenticationType!="none" && !UserInput??)>
				"          rv.user_id = :userId " +
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				"         rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] " +
				</#list>
				</#if>
				"               AND rv.report_version = 'running'" + 
				"     AND (cast(:search as varchar) is null OR rv.title like cast(:search as varchar)) ) AS rep " + 
				"         ON r.id = rep.report_id " + 
				<#if (AuthenticationType!="none" && !UserInput??)>
				"         AND r.owner_id = rep.user_id ) " + 
				"      JOIN (" + 
                "  SELECT id,user_name FROM " + schema + ".f_user where id = :userId) AS us ON us.id = rep.user_id) " ;
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				" AND r.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] " +
				</#list>
				" ) JOIN  ( " +
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				" SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !DescriptiveField[AuthenticationTable].isPrimaryKey>,[=DescriptiveField[AuthenticationTable].fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] FROM " + schema + ".[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>,</#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)";
				<#else>
   				<#if AuthenticationFields??>
   				<#list AuthenticationFields as authKey,authValue>
   				<#if authKey== "UserName">
   				" SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !PrimaryKeys[authValue.fieldName]??>,[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> FROM " + schema + ".[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>and </#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)" ;
				</#if>
   				</#list>
   				</#if>
   				</#if>
				</#if>
		<#else>
		String qlString = ""
				+ "SELECT rep.id, rep.report_version, rep.ctype, rep.description, rep.query, rep.report_type, rep.title, rep.is_published, rep.is_assigned_by_dashboard,rep.shared_with_others, rep.shared_with_me,"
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
				+ "<#if (AuthenticationType!="none" && !UserInput??)>rep.user_id, rep.owner_id "<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case], rep.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list>"</#if>
				+ " FROM ((" +schema+ ".reportuser ru "
				+ " RIGHT OUTER JOIN "
				+ "  (SELECT rv.*, r.id, r.is_published,"
				+ "<#if (AuthenticationType!="none" && !UserInput??)>r.owner_id, "
				<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>r.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case],</#list>"
				</#if>
				+ "          (CASE "
				+ "               WHEN rv.report_id NOT IN "
				+ "                      (SELECT report_id "
				+ "                       FROM "+ schema+ ".reportuser ru "
				+ "                       WHERE ru.report_id = rv.report_id) THEN 0 "
				+ "               ELSE 1 "
				+ "           END) AS shared_with_others, "
				+ "          (CASE "
				+ "               WHEN "
				+ "                      (SELECT count(*) "
				+ "                       FROM "+ schema+ ".reportuser ru WHERE"
				+ " <#if (AuthenticationType!="none" && !UserInput??)> ru.user_id =rv.user_id "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				ru.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]<#sep> and </#list>"
				</#if>
				+ "                         AND ru.report_id = rv.report_id) >0 THEN 1 "
				+ "               ELSE 0 "
				+ "           END) AS shared_with_me "
				+ "   FROM "+ schema +".report r, "
				+     schema + ".reportversion rv "
				+ "   WHERE rv.report_id = r.id "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ "   AND rv.user_id = :userId "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ "   AND rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first]"
				</#list>
				</#if>
				+ "     AND (cast(:search as varchar) is null OR rv.title like cast(:search as varchar)) "
				+ "     AND rv.report_version = 'running' AND rv.is_assigned_by_dashboard = false ) AS rep ON ru.report_id = rep.id "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " AND ru.user_id = rep.user_id )"
				+ " JOIN  ( "
                + " SELECT id,user_name FROM " + schema + ".f_user where id = :userId) AS us ON us.id = rep.user_id) "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " and ru.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]"
				</#list>
				+ ") JOIN  ( "
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
   				+ " SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !DescriptiveField[AuthenticationTable].isPrimaryKey>,[=DescriptiveField[AuthenticationTable].fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] FROM "+schema+".[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>,</#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)"
				<#else>
   				<#if AuthenticationFields??>
   				<#list AuthenticationFields as authKey,authValue>
   				<#if authKey== "UserName">
   				+ " SELECT <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>,</#list> <#if !PrimaryKeys[authValue.fieldName]??>,[=authValue.fieldName?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case]</#if> FROM "+schema+".[=AuthenticationTable?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] where <#list PrimaryKeys as key,value>[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = :user[=key?cap_first] <#sep>and </#list>) AS us ON <#list PrimaryKeys as key,value>us.[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] = rep.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>AND </#list>)"
				</#if>
   				</#list>
   				</#if>
   				</#if>
				</#if>
				+ " WHERE (ru.recipient_sharing_status IS NULL OR ru.recipient_sharing_status=true)";
        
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
		List<ReportDetailsOutput> finalResults = new ArrayList<>();
		
		for(Object[] obj : results) {
			ReportDetailsOutput reportDetails = new ReportDetailsOutput();

			// Here you manually obtain value from object and map to your pojo setters
			reportDetails.setId(obj[0] !=null ? Long.parseLong(obj[0].toString()) : null);
			reportDetails.setReportVersion(obj[1] !=null ? (obj[1].toString()) : null);
			reportDetails.setCtype(obj[2] !=null ? (obj[2].toString()) : null);
			reportDetails.setDescription(obj[3] !=null ? (obj[3].toString()) : null);
			
			JSONParser parser = new JSONParser();
			JSONObject json;
			try {
				json = (JSONObject) parser.parse(obj[4].toString());
				reportDetails.setQuery(json);
			} catch (ParseException e) {
				throw new org.springframework.expression.ParseException(e.getPosition(), "Error occured while parsing query");
			}

			reportDetails.setReportType(obj[5]!=null ? (obj[5].toString()) : null);
			reportDetails.setTitle(obj[6]!=null ? (obj[6].toString()) : null);
			
			reportDetails.setIsPublished(obj[7] != null && obj[7].toString().equals("true"));
			<#if IncludeSharing>
			reportDetails.setIsAssignedByDashboard(obj[8] != null && obj[8].toString().equals("true"));
			reportDetails.setSharedWithOthers(Integer.parseInt(obj[9].toString()) == 0 ? false :true);
			reportDetails.setSharedWithMe(Integer.parseInt(obj[10].toString()) == 0 ? false :true);
			
			reportDetails.setIsResetted(obj[11] != null && obj[11].toString().equals("true"));
			reportDetails.setOwnerSharingStatus(obj[12] != null && obj[12].toString().equals("true"));
			reportDetails.setRecipientSharingStatus(obj[13] != null && obj[13].toString().equals("true"));
			reportDetails.setEditable(obj[14] != null && obj[14].toString().equals("true") ? true : false);
			reportDetails.setIsAssignedByRole(obj[15] != null && obj[15].toString().equals("true"));
			reportDetails.setIsRefreshed(obj[16] != null && obj[16].toString().equals("true"));
			reportDetails.setOwnerDescriptiveField(obj[17] != null ? (obj[17].toString()) : null);
			<#assign count = 18>
			<#if (AuthenticationType!="none" && !UserInput??)>
            reportDetails.setUserId(obj[18]!=null ? Long.parseLong(obj[18].toString()) : null);
            reportDetails.setOwnerId(obj[19]!=null ? Long.parseLong(obj[19].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            reportDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            reportDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "string">
            reportDetails.setUser[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            reportDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "integer">
            reportDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            reportDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            </#if>
            <#assign count= count + 1>
            </#list>
            </#if>
            <#else>
            <#assign sCount = 8>
            reportDetails.setIsPublished(obj[[=sCount]] != null && obj[[=sCount]].toString().equals("true"));
            <#assign sCount= sCount + 1>
            reportDetails.setOwnerDescriptiveField(obj[[=sCount]] != null ? (obj[[=sCount]].toString()) : null);
			<#assign sCount= sCount + 1>
			<#if (AuthenticationType!="none" && !UserInput??)>
            reportDetails.setUserId(obj[[=sCount]]!=null ? Long.parseLong(obj[[=sCount]].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            reportDetails.setUser[=key?cap_first](obj[[=sCount]]!=null ? [=value?cap_first].parse[=value?cap_first](obj[[=sCount]].toString()) : null);
            <#elseif value?lower_case == "string">
            reportDetails.setUser[=key?cap_first](obj[[=sCount]]!=null ? (obj[[=sCount]].toString()) : null);
            <#elseif value?lower_case == "integer">
            reportDetails.setUser[=key?cap_first](obj[[=sCount]]!=null ? [=value?cap_first].parseInt(obj[[=sCount]].toString()) : null);
            </#if>
            <#assign sCount = sCount + 1>
            </#list>
            </#if>
			</#if>
			
			finalResults.add(reportDetails);

		}
		
		int totalRows = results.size();
		Page<ReportDetailsOutput> result = new PageImpl<ReportDetailsOutput>(finalResults, pageable, totalRows);

		return result;
	}

<#if IncludeSharing>
	@Override
	public Page<ReportDetailsOutput> getSharedReportsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String search, Pageable pageable) throws org.springframework.expression.ParseException {
		String schema = env.getProperty("spring.jpa.properties.hibernate.default_schema");
			
		String qlString = "SELECT rv.report_id, rv.report_version, rv.ctype, rv.description, rv.is_assigned_by_dashboard, rv.query, rv.report_type, rv.title,"
				+ "u.editable,"
				+ "u.is_assigned_by_role,"
				+ "u.is_refreshed,"
				+ "u.is_resetted,"
				+ "u.owner_sharing_status,"
				+ "u.recipient_sharing_status,"
				+ "<#if (AuthenticationType!="none" && !UserInput??)> rv.user_id, r.owner_id "<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case], r.owner_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] <#sep>, </#list>"</#if>
				+ " FROM "+ schema +".reportversion rv, "
				+ schema +".reportuser u, "
				+ schema +".report r "
				+ "WHERE rv.report_id IN " 
				+ "(SELECT report_id"
				+ " FROM "+ schema+".reportuser WHERE"
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " user_id =rv.user_id and "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] and "
				</#list>
				</#if>
				+ " rv.report_id= report_id) " 
				+ " and rv.report_id = u.report_id "
				+ " and rv.report_id = r.id "
				<#if (AuthenticationType!="none" && !UserInput??)>
				+ " and rv.user_id =:userId "
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				+ " and rv.user_[=key?uncap_first?replace("[A-Z]", "_$0", 'r')?lower_case] =:user[=key?cap_first] "
				</#list>
				</#if>
				+ " and rv.report_version = 'running' "
				+ "AND rv.is_assigned_by_dashboard = false "
				+ "AND " + 
				"(cast(:search as varchar) is null OR rv.title like cast(:search as varchar))";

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
		List<ReportDetailsOutput> finalResults = new ArrayList<>();
		for(Object[] obj : results){
			ReportDetailsOutput reportDetails = new ReportDetailsOutput();

			// Here you manually obtain value from object and map to your pojo setters
			reportDetails.setId(obj[0] !=null ? Long.parseLong(obj[0].toString()) : null);
			reportDetails.setReportVersion(obj[1] !=null ? (obj[1].toString()) : null);
	
			reportDetails.setCtype(obj[2] !=null ? (obj[2].toString()) : null);
			reportDetails.setDescription(obj[3] !=null ? (obj[3].toString()) : null);
			reportDetails.setIsAssignedByDashboard(obj[4] != null && obj[4].toString().equals("true"));
			
			JSONParser parser = new JSONParser();
			JSONObject json;
			try {
				json = (JSONObject) parser.parse(obj[5].toString());
				reportDetails.setQuery(json);
			} catch (ParseException e) {
				throw new org.springframework.expression.ParseException(e.getPosition(), "Error occured while parsing query");
			}

			reportDetails.setReportType(obj[6] !=null ? (obj[6].toString()) : null);
			reportDetails.setTitle(obj[7] !=null ? (obj[7].toString()) : null);
			reportDetails.setEditable(obj[8].toString().equals("true"));
			reportDetails.setIsAssignedByRole(obj[9].toString().equals("true"));
			reportDetails.setIsRefreshed(obj[10].toString().equals("true"));
			reportDetails.setIsResetted(obj[11].toString().equals("true"));
			reportDetails.setOwnerSharingStatus(obj[12].toString().equals("true"));
			reportDetails.setRecipientSharingStatus(obj[13].toString().equals("true"));
			reportDetails.setSharedWithMe(true);
			<#assign count = 14>
			<#if (AuthenticationType!="none" && !UserInput??)>
            reportDetails.setUserId(obj[14] !=null ? Long.parseLong(obj[14].toString()) : null);
            reportDetails.setOwnerId(obj[15] !=null ? Long.parseLong(obj[15].toString()) : null);
            <#elseif AuthenticationType!="none" && UserInput??>
            <#list PrimaryKeys as key,value>
            <#if value?lower_case  == "long" || value?lower_case  == "double" || value?lower_case  == "float" || value?lower_case  == "short">
            reportDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            reportDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parse[=value?cap_first](obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "string">
            reportDetails.setUser[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            reportDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? (obj[[=count]].toString()) : null);
            <#elseif value?lower_case == "integer">
            reportDetails.setUser[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            <#assign count= count + 1>
            reportDetails.setOwner[=key?cap_first](obj[[=count]] !=null ? [=value?cap_first].parseInt(obj[[=count]].toString()) : null);
            </#if>
            <#assign count= count + 1>
            </#list>
            </#if>

			finalResults.add(reportDetails);
		}

		int totalRows = results.size();
		Page<ReportDetailsOutput> result = new PageImpl<ReportDetailsOutput>(finalResults, pageable, totalRows);

		return result;
	}
</#if>	
}

