package [=PackageName].application.reportuser;

import [=PackageName].application.reportuser.dto.*;
import [=PackageName].domain.reportuser.IReportuserRepository;
import [=PackageName].domain.reportuser.QReportuser;
import [=PackageName].domain.reportuser.Reportuser;
import [=PackageName].domain.reportuser.ReportuserId;
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]RepositoryExtended;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].domain.report.IReportRepository;
import [=PackageName].domain.report.Report;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import java.net.MalformedURLException;
import javax.persistence.EntityNotFoundException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ReportuserAppService implements IReportuserAppService {

    static final int case1=1;
	static final int case2=2;
	static final int case3=3;
	
	@Autowired
	@Qualifier("reportuserRepository")
	private IReportuserRepository _reportuserRepository;

    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]RepositoryExtended")
	private I[=AuthenticationTable]RepositoryExtended _[=AuthenticationTable?uncap_first]Repository;
    
    @Autowired
    @Qualifier("reportRepository")
	private IReportRepository _reportRepository;
    
	@Autowired
	@Qualifier("IReportuserMapperImpl")
	private IReportuserMapper mapper;
	
	@Autowired
	private LoggingHelper logHelper;

    @Transactional(propagation = Propagation.REQUIRED)
	public CreateReportuserOutput create(CreateReportuserInput input) {

		Reportuser reportuser = mapper.createReportuserInputToReportuser(input);
		if(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first]()!=null && <#else>input.getUser[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	        
			if(found[=AuthenticationTable]!=null) {
				reportuser.set[=AuthenticationTable](found[=AuthenticationTable]);
			}
		}
	  	if(input.getReportId()!=null) {
			Report foundReport = _reportRepository.findById(input.getReportId()).orElse(null);
			if(foundReport!=null) {
				reportuser.setReport(foundReport);
			}
		}
		Reportuser createdReportuser = _reportuserRepository.save(reportuser);
		
		return mapper.reportuserToCreateReportuserOutput(createdReportuser);
	}
    
    public Boolean addReportsTo[=AuthenticationTable]([=AuthenticationTable] [=AuthenticationTable?uncap_first], List<Report> reportsList)
    {
    	Boolean status = true;
    	Reportuser reportuser = new Reportuser();
    	<#if (AuthenticationType!="none" && !UserInput??)>
		reportuser.setUserId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		reportuser.setUser[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]());
		</#list>
		</#if>
        reportuser.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
    
    	for(Report report : reportsList)
    	{
    		reportuser.setReport(report);
    		reportuser.setReportId(report.getId());
    		
    		Reportuser createdReportuser = _reportuserRepository.save(reportuser);
    		
    		if(createdReportuser == null)
    		{
    		status = false;	
    		}
    	}
    	
    	return status;
    }
	
	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateReportuserOutput update(ReportuserId reportuserId , UpdateReportuserInput input) {

		Reportuser reportuser = mapper.updateReportuserInputToReportuser(input);
	  	if(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first]()!=null && <#else>input.getUser[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	      
			if(found[=AuthenticationTable]!=null) {
				reportuser.set[=AuthenticationTable](found[=AuthenticationTable]);
			}
		}
	  	if(input.getReportId()!=null) {
			Report foundReport = _reportRepository.findById(input.getReportId()).orElse(null);
			if(foundReport!=null) {
				reportuser.setReport(foundReport);
			}
		}
		
		Reportuser updatedReportuser = _reportuserRepository.save(reportuser);
		
		return mapper.reportuserToUpdateReportuserOutput(updatedReportuser);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(ReportuserId reportuserId) {

		Reportuser existing = _reportuserRepository.findById(reportuserId).orElse(null); 
		_reportuserRepository.delete(existing);
		
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindReportuserByIdOutput findById(ReportuserId reportuserId) {

		Reportuser foundReportuser = _reportuserRepository.findById(reportuserId).orElse(null);
		if (foundReportuser == null)  
			return null ; 
 	   
 	    FindReportuserByIdOutput output=mapper.reportuserToFindReportuserByIdOutput(foundReportuser); 
		return output;
	}
	
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetReportOutput getReport(ReportuserId reportuserId) {

		Reportuser foundReportuser = _reportuserRepository.findById(reportuserId).orElse(null);
		
		if (foundReportuser == null) {
			logHelper.getLogger().error("There does not exist a reportuser wth a id=%s", reportuserId);
			return null;
		}
		
		Report re = foundReportuser.getReport();
		return mapper.reportToGetReportOutput(re, foundReportuser);
	}
	
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindReportuserByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Reportuser> foundReportuser = _reportuserRepository.findAll(search(search), pageable);
		List<Reportuser> reportuserList = foundReportuser.getContent();
		Iterator<Reportuser> reportuserIterator = reportuserList.iterator(); 
		List<FindReportuserByIdOutput> output = new ArrayList<>();

		while (reportuserIterator.hasNext()) {
			output.add(mapper.reportuserToFindReportuserByIdOutput(reportuserIterator.next()));
		}
		return output;
	}
	
	public BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QReportuser reportuser= QReportuser.reportuser;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(reportuser, map,search.getJoinColumns());
		}
		return null;
	}
	
	public void checkProperties(List<String> list) throws MalformedURLException  {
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
				list.get(i).replace("%20","").trim().equals("report") ||
				list.get(i).replace("%20","").trim().equals("reportId")
			)) 
			{
			 throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}
	
	public BooleanBuilder searchKeyValuePair(QReportuser reportuser, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
        
		<#if (AuthenticationType!="none" && !UserInput??)>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        if(joinCol != null && joinCol.getKey().equals("userId")) {
		    builder.and(reportuser.user.id.eq(Long.parseLong(joinCol.getValue())));
		}
        }
		<#elseif AuthenticationType!="none" && UserInput??>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#list PrimaryKeys as key,value>
		<#if value == "String">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportuser.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif value == "Long" ||value == "Double" || value == "Float" || value == "Boolean">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportuser.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parse[=value](joinCol.getValue())));
		}
		<#elseif value == "Integer">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportuser.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
		</#if>
		</#list>
		}
		</#if>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
        if(joinCol != null && joinCol.getKey().equals("reportId")) {
		    builder.and(reportuser.report.id.eq(Long.parseLong(joinCol.getValue())));
		}
        }
		return builder;
	}
	
	public ReportuserId parseReportuserKey(String keysString) {
		
		String[] keyEntries = keysString.split(",");
		ReportuserId reportuserId = new ReportuserId();
		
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
		reportuserId.setUserId(Long.valueOf(keyMap.get("userId")));
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		<#if value == "String">
		reportuserId.setUser[=key?cap_first](keyMap.get("user[=key?cap_first]"));
		<#elseif value == "Integer" || value == "Long" ||value == "Double" || value == "Float" || value == "Boolean">
		reportuserId.setUser[=key?cap_first]([=value].valueOf(keyMap.get("user[=key?cap_first]")));
		</#if>
		</#list>
		</#if>
		reportuserId.setReportId(Long.valueOf(keyMap.get("reportId")));
		return reportuserId;
		
	}	
	
    
	
}


