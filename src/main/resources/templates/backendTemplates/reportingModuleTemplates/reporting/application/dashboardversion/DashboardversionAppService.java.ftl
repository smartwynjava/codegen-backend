package [=PackageName].application.dashboardversion;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import [=PackageName].application.dashboardversion.dto.*;
import [=PackageName].domain.dashboardversion.IDashboardversionRepository;
import [=PackageName].domain.dashboardversion.QDashboardversion;
import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.dashboardversion.DashboardversionId;
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]RepositoryExtended;
import [=PackageName].domain.dashboard.IDashboardRepository;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import java.util.*;
import java.net.MalformedURLException;
import javax.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service("dashboardversionAppService")
public class DashboardversionAppService implements IDashboardversionAppService {

    static final int case1=1;
	static final int case2=2;
	static final int case3=3;
	
	@Autowired
	@Qualifier("dashboardversionRepository")
	protected IDashboardversionRepository _dashboardversionRepository;

    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]RepositoryExtended")
	protected I[=AuthenticationTable]RepositoryExtended _[=AuthenticationTable?uncap_first]Repository;
    
    @Autowired
    @Qualifier("dashboardRepository")
   	protected IDashboardRepository _dashboardRepository;
    
	@Autowired
	@Qualifier("IDashboardversionMapperImpl")
	protected IDashboardversionMapper mapper;
	
	@Autowired
	protected LoggingHelper logHelper;

    @Transactional(propagation = Propagation.REQUIRED)
	public CreateDashboardversionOutput create(CreateDashboardversionInput input) {

		Dashboardversion dashboardversion = mapper.createDashboardversionInputToDashboardversion(input);
		if(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first]()!=null && <#else>input.getUser[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	        
			if(found[=AuthenticationTable]!=null) {
				found[=AuthenticationTable].addDashboardversions(dashboardversion);
				<#-- dashboardversion.set[=AuthenticationTable](found[=AuthenticationTable]);-->
			}
		}
		
	  	if(input.getDashboardId()!=null) { 
			Dashboard foundDashboard = _dashboardRepository.findById(input.getDashboardId()).orElse(null);
			if(foundDashboard!=null) {
				foundDashboard.addDashboardversion(dashboardversion);
				<#-- dashboardversion.setDashboard(foundDashboard);-->
			}
		}
	  	dashboardversion.setDashboardVersion("running");
	  	dashboardversion.setIsRefreshed(true);
		Dashboardversion createdRunningDashboardversion = _dashboardversionRepository.save(dashboardversion);
		dashboardversion = mapper.createDashboardversionInputToDashboardversion(input);
		dashboardversion.setDashboardVersion("published");
		Dashboardversion createdPublishedDashboardversion = _dashboardversionRepository.save(dashboardversion);
		
		return mapper.dashboardversionToCreateDashboardversionOutput(createdRunningDashboardversion);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateDashboardversionOutput update(DashboardversionId dashboardversionId, UpdateDashboardversionInput input) {

		Dashboardversion dashboardversion = mapper.updateDashboardversionInputToDashboardversion(input);
	  	
		if(<#if (AuthenticationType !="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getUser[=key?cap_first]()!=null <#sep>&& </#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	        
			if(found[=AuthenticationTable]!=null) {
				found[=AuthenticationTable].addDashboardversions(dashboardversion);
				<#--dashboardversion.set[=AuthenticationTable](found[=AuthenticationTable]);-->
			}
		}
	  	
	  	if(input.getDashboardId()!=null) {
			Dashboard foundDashboard = _dashboardRepository.findById(input.getDashboardId()).orElse(null);
			if(foundDashboard != null) {
			foundDashboard.addDashboardversion(dashboardversion);
			}
			<#--dashboardversion.setDashboard(foundDashboard);-->
		}
		
	  	dashboardversion.setDashboardVersion(dashboardversionId.getDashboardVersion());
	  	Dashboardversion updatedDashboardversion = _dashboardversionRepository.save(dashboardversion);

		return mapper.dashboardversionToUpdateDashboardversionOutput(updatedDashboardversion);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(DashboardversionId dashboardversionId) {
		
		Dashboardversion existing = _dashboardversionRepository.findById(dashboardversionId).orElseThrow(() -> new EntityNotFoundException("Dashboard version not found")); 
		
		Dashboard dashboard = _dashboardRepository.findById(dashboardversionId.getDashboardId()).orElseThrow(() -> new EntityNotFoundException("Dashboard not found"));
		dashboard.removeDashboardversion(existing);
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>dashboardversionId.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>dashboardversionId.getUser[=key?cap_first](),<#else>dashboardversionId.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		[=AuthenticationTable?uncap_first].removeDashboardversions(existing);
		
		_dashboardversionRepository.delete(existing);
		
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindDashboardversionByIdOutput findById(DashboardversionId dashboardversionId) {

		Dashboardversion foundDashboardversion = _dashboardversionRepository.findById(dashboardversionId).orElse(null);
		if (foundDashboardversion == null)  
			return null ; 
 	   
 	    FindDashboardversionByIdOutput output=mapper.dashboardversionToFindDashboardversionByIdOutput(foundDashboardversion); 
		return output;
	}

    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Get[=AuthenticationTable]Output get[=AuthenticationTable](DashboardversionId dashboardversionId) {

		Dashboardversion foundDashboardversion = _dashboardversionRepository.findById(dashboardversionId).orElse(null);
		if (foundDashboardversion == null) {
			logHelper.getLogger().error("There does not exist a dashboardversion wth a id='{}'", dashboardversionId);
			return null;
		}
		
		[=AuthenticationTable] re = foundDashboardversion.get[=AuthenticationTable]();
		return mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output(re, foundDashboardversion);
	}
	
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindDashboardversionByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Dashboardversion> foundDashboardversion = _dashboardversionRepository.findAll(search(search), pageable);
		List<Dashboardversion> dashboardversionList = foundDashboardversion.getContent();
		Iterator<Dashboardversion> dashboardversionIterator = dashboardversionList.iterator(); 
		List<FindDashboardversionByIdOutput> output = new ArrayList<>();

		while (dashboardversionIterator.hasNext()) {
			output.add(mapper.dashboardversionToFindDashboardversionByIdOutput(dashboardversionIterator.next()));
		}
		return output;
	}
    
	protected BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QDashboardversion dashboardversion= QDashboardversion.dashboardversion;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(dashboardversion, map,search.getJoinColumns());
		}
		return null;
	}
	
	protected void checkProperties(List<String> list) throws MalformedURLException  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
			<#if (AuthenticationType!="none" && !UserInput??)>
			list.get(i).replace("%20","").trim().equals("userId") ||
			list.get(i).replace("%20","").trim().equals("user") ||
			<#elseif AuthenticationType!="none" && UserInput??>
			list.get(i).replace("%20","").trim().equals("[=AuthenticationTable?uncap_first]") ||
			<#list PrimaryKeys as key,value>
			list.get(i).replace("%20","").trim().equals("user[=key?cap_first]") ||
			</#list>
			</#if>
			list.get(i).replace("%20","").trim().equals("description") ||
			list.get(i).replace("%20","").trim().equals("id") ||
			list.get(i).replace("%20","").trim().equals("reportdashboard") ||
			list.get(i).replace("%20","").trim().equals("title")
			
			)) 
			{
			 throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}
	
	protected BooleanBuilder searchKeyValuePair(QDashboardversion dashboardversion, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
		
        Iterator<Map.Entry<String, SearchFields>> iterator = map.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, SearchFields> details = iterator.next();

            if(details.getKey().replace("%20","").trim().equals("description")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(dashboardversion.description.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(dashboardversion.description.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(dashboardversion.description.ne(details.getValue().getSearchValue()));
			}
            if(details.getKey().replace("%20","").trim().equals("title")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(dashboardversion.title.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(dashboardversion.title.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(dashboardversion.title.ne(details.getValue().getSearchValue()));
			}
		}
		
		<#if (AuthenticationType !="none" && !UserInput??)>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        if(joinCol != null && joinCol.getKey().equals("userId")) {
		    builder.and(dashboardversion.user.id.eq(Long.parseLong(joinCol.getValue())));
		}
		}
		<#elseif AuthenticationType !="none" && UserInput??>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#list PrimaryKeys as key,value>
		<#if value == "String">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboardversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif value == "Long" ||value == "Double" || value == "Float" || value == "Boolean" || value == "Short" >
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboardversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parse[=value](joinCol.getValue())));
		}
		<#elseif value == "Integer">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboardversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
		<#elseif value == "Date">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboardversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
		}
		<#elseif value == "java.sql.Time">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboardversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
		}
		</#if>
		</#list>
		}
		</#if>
        
		return builder;
	}
	
	public Map<String,String> parseReportdashboardJoinColumn(String keysString) {
		
		Map<String,String> joinColumnMap = new HashMap<String,String>();
		joinColumnMap.put("dashboardversionId", keysString);
		return joinColumnMap;
	}
    
	
}


