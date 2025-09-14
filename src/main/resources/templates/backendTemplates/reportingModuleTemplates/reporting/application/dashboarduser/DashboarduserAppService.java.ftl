package [=PackageName].application.dashboarduser;

import [=PackageName].application.dashboarduser.dto.*;
import [=PackageName].domain.dashboarduser.IDashboarduserRepository;
import [=PackageName].domain.dashboarduser.QDashboarduser;
import [=PackageName].domain.dashboarduser.Dashboarduser;
import [=PackageName].domain.dashboarduser.DashboarduserId;
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]RepositoryExtended;
import [=PackageName].domain.dashboard.IDashboardRepository;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].domain.dashboard.Dashboard;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import java.net.MalformedURLException;
import javax.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Validated
public class DashboarduserAppService implements IDashboarduserAppService {

    static final int case1=1;
	static final int case2=2;
	static final int case3=3;
	
	@Autowired
	@Qualifier("dashboarduserRepository")
	private IDashboarduserRepository _dashboarduserRepository;

    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]RepositoryExtended")
	private I[=AuthenticationTable]RepositoryExtended _[=AuthenticationTable?uncap_first]Repository;
    
    @Autowired
    @Qualifier("dashboardRepository")
	private IDashboardRepository _dashboardRepository;
    
	@Autowired
	@Qualifier("IDashboarduserMapperImpl")
	private IDashboarduserMapper mapper;
	
	@Autowired
	private LoggingHelper logHelper;

    @Transactional(propagation = Propagation.REQUIRED)
	public CreateDashboarduserOutput create(CreateDashboarduserInput input) {

		Dashboarduser dashboarduser = mapper.createDashboarduserInputToDashboarduser(input);
	  	if(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first]()!=null && <#else>input.getUser[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	        
			if(found[=AuthenticationTable]!=null) {
				dashboarduser.set[=AuthenticationTable](found[=AuthenticationTable]);
			}
		}
	  	if(input.getDashboardId()!=null) {
			Dashboard foundDashboard = _dashboardRepository.findById(input.getDashboardId()).orElse(null);
			if(foundDashboard!=null) {
				dashboarduser.setDashboard(foundDashboard);
			}
		}
		Dashboarduser createdDashboarduser = _dashboarduserRepository.save(dashboarduser);
		
		return mapper.dashboarduserToCreateDashboarduserOutput(createdDashboarduser);
	}
    
    public Boolean addDashboardsTo[=AuthenticationTable]([=AuthenticationTable] [=AuthenticationTable?uncap_first], List<Dashboard> dashboardsList)
    {
    	Boolean status = true;
    	Dashboarduser dashboarduser = new Dashboarduser();
    	
    	<#if (AuthenticationType!="none" && !UserInput??)>
		dashboarduser.setUserId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		dashboarduser.setUser[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]()); 
		</#list>
		</#if>
    	dashboarduser.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
    
    	for(Dashboard dashboard : dashboardsList)
    	{
    		dashboarduser.setDashboard(dashboard);
    		dashboarduser.setDashboardId(dashboard.getId());
    		
    		Dashboarduser createdDashboarduser = _dashboarduserRepository.save(dashboarduser);
    		
    		if(createdDashboarduser == null)
    		{
    		status = false;	
    		}
    	}
    	
    	return status;
    }
	
	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateDashboarduserOutput update(DashboarduserId dashboarduserId , UpdateDashboarduserInput input) {

		Dashboarduser dashboarduser = mapper.updateDashboarduserInputToDashboarduser(input);
	 
		if(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first]()!=null && <#else>input.getUser[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	        
			if(found[=AuthenticationTable]!=null) {
				dashboarduser.set[=AuthenticationTable](found[=AuthenticationTable]);
			}
		}
		
	  	if(input.getDashboardId()!=null) {
			Dashboard foundDashboard = _dashboardRepository.findById(input.getDashboardId()).orElse(null);
			if(foundDashboard!=null) {
				dashboarduser.setDashboard(foundDashboard);
			}
		}
		
		Dashboarduser updatedDashboarduser = _dashboarduserRepository.save(dashboarduser);
		
		return mapper.dashboarduserToUpdateDashboarduserOutput(updatedDashboarduser);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(DashboarduserId dashboarduserId) {

		Dashboarduser existing = _dashboarduserRepository.findById(dashboarduserId).orElse(null); 
		if(existing !=null) {
		_dashboarduserRepository.delete(existing);
		}
		
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindDashboarduserByIdOutput findById(DashboarduserId dashboarduserId) {

		Dashboarduser foundDashboarduser = _dashboarduserRepository.findById(dashboarduserId).orElse(null);
		if (foundDashboarduser == null)  
			return null ; 
 	   
 	    FindDashboarduserByIdOutput output=mapper.dashboarduserToFindDashboarduserByIdOutput(foundDashboarduser); 
		return output;
	}
	
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetDashboardOutput getDashboard(DashboarduserId dashboarduserId) {
		Dashboarduser foundDashboarduser = _dashboarduserRepository.findById(dashboarduserId).orElse(null);
		
		if (foundDashboarduser == null) {
			logHelper.getLogger().error("There does not exist a dashboarduser wth a id=%s", dashboarduserId);
			return null;
		}
		
		Dashboard re = foundDashboarduser.getDashboard();
		return mapper.dashboardToGetDashboardOutput(re, foundDashboarduser);
	}
	
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindDashboarduserByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Dashboarduser> foundDashboarduser = _dashboarduserRepository.findAll(search(search), pageable);
		List<Dashboarduser> dashboarduserList = foundDashboarduser.getContent();
		Iterator<Dashboarduser> dashboarduserIterator = dashboarduserList.iterator(); 
		List<FindDashboarduserByIdOutput> output = new ArrayList<>();

		while (dashboarduserIterator.hasNext()) {
			output.add(mapper.dashboarduserToFindDashboarduserByIdOutput(dashboarduserIterator.next()));
		}
		return output;
	}
	
	public BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QDashboarduser dashboarduser= QDashboarduser.dashboarduser;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(dashboarduser, map,search.getJoinColumns());
		}
		return null;
	}
	
	public void checkProperties(List<String> list) throws MalformedURLException {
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
				list.get(i).replace("%20","").trim().equals("dashboard") ||
				list.get(i).replace("%20","").trim().equals("dashboardId")
			)) 
			{
			 throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}
	
	public BooleanBuilder searchKeyValuePair(QDashboarduser dashboarduser, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
        
        <#if (AuthenticationType!="none" && !UserInput??)>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        if(joinCol != null && joinCol.getKey().equals("userId")) {
		    builder.and(dashboarduser.user.id.eq(Long.parseLong(joinCol.getValue())));
		}
        }
		<#elseif AuthenticationType!="none" && UserInput??>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#list PrimaryKeys as key,value>
		<#if value == "String">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboarduser.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif value == "Long" ||value == "Double" || value == "Float" || value == "Boolean">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboarduser.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parse[=value](joinCol.getValue())));
		}
		<#elseif value == "Integer">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(dashboarduser.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
		</#if>
		</#list>
		}
		</#if>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        if(joinCol != null && joinCol.getKey().equals("dashboardId")) {
		    builder.and(dashboarduser.dashboard.id.eq(Long.parseLong(joinCol.getValue())));
		}
        }
		return builder;
	}
	
	public DashboarduserId parseDashboarduserKey(String keysString) {
		
		String[] keyEntries = keysString.split(",");
		DashboarduserId dashboarduserId = new DashboarduserId();
		
		Map<String,String> keyMap = new HashMap<String,String>();
		if(keyEntries.length > 1) {
			for(String keyEntry: keyEntries)
			{
				String[] keyEntryArr = keyEntry.split(":");
				if(keyEntryArr.length > 1) {
					keyMap.put(keyEntryArr[0], keyEntryArr[1]);					
				}
				else {
					return null;
				}
			}
		}
		else {
			return null;
		}
		
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		dashboarduserId.setUserId(Long.valueOf(keyMap.get("userId")));
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		<#if value == "String">
		dashboarduserId.setUser[=key?cap_first](keyMap.get("user[=key?cap_first]"));
		<#elseif value == "Integer" || value == "Long" ||value == "Double" || value == "Float" || value == "Boolean">
		dashboarduserId.setUser[=key?cap_first]([=value].valueOf(keyMap.get("user[=key?cap_first]")));
		</#if>
		</#list>
		</#if>
		dashboarduserId.setDashboardId(Long.valueOf(keyMap.get("dashboardId")));
		return dashboarduserId;
		
	}	
	
    
	
}


