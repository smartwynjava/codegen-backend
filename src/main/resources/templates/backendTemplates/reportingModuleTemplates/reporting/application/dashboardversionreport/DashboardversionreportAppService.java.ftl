package [=PackageName].application.dashboardversionreport;

import [=PackageName].application.dashboard.dto.CreateDashboardOutput;
import [=PackageName].application.dashboardversionreport.dto.*;
import [=PackageName].application.report.dto.CreateReportOutput;
import [=PackageName].domain.dashboardversionreport.QDashboardversionreport;
import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;
import [=PackageName].domain.dashboardversionreport.DashboardversionreportId;
import [=PackageName].domain.dashboardversion.IDashboardversionRepository;
import [=PackageName].domain.dashboardversionreport.IDashboardversionreportRepository;
import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.dashboardversion.DashboardversionId;
import [=PackageName].domain.report.IReportRepository;
import [=PackageName].domain.report.Report;
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
import javax.persistence.EntityNotFoundException;
import java.net.MalformedURLException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service("dashboardversionreportAppService")
public class DashboardversionreportAppService implements IDashboardversionreportAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	@Qualifier("dashboardversionreportRepository")
	protected IDashboardversionreportRepository _reportdashboardRepository;

	@Autowired
	@Qualifier("dashboardversionRepository")
	protected IDashboardversionRepository _dashboardversionRepository;

	@Autowired
	@Qualifier("reportRepository")
	protected IReportRepository _reportRepository;
	
	@Autowired
	@Qualifier("IDashboardversionreportMapperImpl")
	protected IDashboardversionreportMapper mapper;

	@Autowired
	protected LoggingHelper logHelper;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateDashboardversionreportOutput create(CreateDashboardversionreportInput input) {

		Dashboardversionreport reportdashboard = mapper.createReportdashboardInputToDashboardversionreport(input);
		if(input.getDashboardId()!=null) {
			Dashboardversion foundDashboard = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getUser[=key?cap_first]() <#sep>,</#list></#if>,input.getDashboardId(), input.getDashboardVersion())).orElse(null);
			if(foundDashboard!=null) {
				foundDashboard.addDashboardversionreport(reportdashboard);
				<#--reportdashboard.setDashboardversion(foundDashboard); -->
			}
		}
		
		if(input.getReportId()!=null) {
			Report foundReport = _reportRepository.findById(input.getReportId()).orElse(null);
			if(foundReport!=null) {
				foundReport.addDashboardversionreport(reportdashboard);
				<#--reportdashboard.setReport(foundReport);-->
			}
		}
		
		Dashboardversionreport createdReportdashboard = _reportdashboardRepository.save(reportdashboard);
		return mapper.reportdashboardToCreateReportdashboardOutput(createdReportdashboard);
	}

	public Boolean addReportsToDashboard(Dashboard dashboard, List<Report> reportsList)
	{
		Boolean status = true;
		Dashboardversionreport reportdashboard = new Dashboardversionreport();
		reportdashboard.setDashboardId(dashboard.getId());
		
		for(Report report : reportsList)
		{
			report.addDashboardversionreport(reportdashboard);
			<#--  reportdashboard.setReport(report); -->
			reportdashboard.setReportId(report.getId());
		}

		return status;
	}

	public Boolean addReportsToDashboardRunningversion(CreateDashboardOutput dashboard, List<CreateReportOutput> reportsList)
	{
		Boolean status = true;
		Dashboardversionreport reportdashboard = new Dashboardversionreport();
		Dashboardversion dashboardrunningVersion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>dashboard.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.getOwner[=key?cap_first]() <#sep>,</#list></#if>,dashboard.getId(), "running")).orElse(null);
		if(dashboardrunningVersion !=null) {
			reportdashboard.setDashboardId(dashboardrunningVersion.getDashboardId());
			reportdashboard.setDashboardVersion(dashboardrunningVersion.getDashboardVersion());
			<#if (AuthenticationType!="none" && !UserInput??)>
			reportdashboard.setUserId(dashboardrunningVersion.getUserId());
			<#elseif AuthenticationType!="none" && UserInput??>
			<#list PrimaryKeys as key,value>
			reportdashboard.setUser[=key?cap_first](dashboardrunningVersion.getUser[=key?cap_first]()); 
			</#list>
			</#if>
			<#-- reportdashboard.setDashboardversion(dashboardrunningVersion);-->
		}

		List<Dashboardversionreport> list = _reportdashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]IdInDesc(reportdashboard.getDashboardId(), "running", <#if (AuthenticationType!="none" && !UserInput??)>dashboard.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.getOwner[=key?cap_first]() <#sep>,</#list></#if>);

		Long count = 0L;
		if(list != null && !list.isEmpty())
		{
			count = list.get(0).getOrderId();
			count ++;
		}

		for(CreateReportOutput report : reportsList)
		{
			Report foundReport = _reportRepository.findById(report.getId()).orElse(null);
			
			reportdashboard.setReportWidth(report.getReportWidth());
			reportdashboard.setOrderId(count);
			
			if(foundReport !=null) {
				<#--reportdashboard.setReport(foundReport); -->
				reportdashboard.setReportId(foundReport.getId());
				foundReport.addDashboardversionreport(reportdashboard);
			}
		
		    if(dashboardrunningVersion != null) {
				dashboardrunningVersion.addDashboardversionreport(reportdashboard);
			}
			
			Dashboardversionreport createdReportdashboard = _reportdashboardRepository.save(reportdashboard);
			
			if(createdReportdashboard == null) {
				status = false;	
			}
			count++;
		}

		return status;
	}

	public Boolean addReportsToDashboardPublishedversion(CreateDashboardOutput dashboard, List<CreateReportOutput> reportsList)
	{
		Boolean status = true;
		Dashboardversionreport reportdashboard = new Dashboardversionreport();
		Dashboardversion dashboardPublishedVersion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>dashboard.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.getOwner[=key?cap_first]() <#sep>,</#list></#if>,dashboard.getId(), "published")).orElse(null);
		if(dashboardPublishedVersion !=null) {
			reportdashboard.setDashboardId(dashboardPublishedVersion.getDashboardId());
			reportdashboard.setDashboardVersion(dashboardPublishedVersion.getDashboardVersion());
			<#if (AuthenticationType!="none" && !UserInput??)>
			reportdashboard.setUserId(dashboardPublishedVersion.getUserId());
			<#elseif AuthenticationType!="none" && UserInput??>
			<#list PrimaryKeys as key,value>
			reportdashboard.setUser[=key?cap_first](dashboardPublishedVersion.getUser[=key?cap_first]()); 
			</#list>
			</#if>
			<#-- reportdashboard.setDashboardversion(dashboardPublishedVersion); -->
		}

		List<Dashboardversionreport> list = _reportdashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]IdInDesc(reportdashboard.getDashboardId(),"published", <#if (AuthenticationType!="none" && !UserInput??)>dashboard.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.getOwner[=key?cap_first]() <#sep>,</#list></#if>);

		Long count = 0L;
		if(list != null && !list.isEmpty())
		{
			count = list.get(0).getOrderId();
			count ++;
		}

		for(CreateReportOutput report : reportsList)
		{
			Report foundReport = _reportRepository.findById(report.getId()).orElse(null);
			
			reportdashboard.setReportWidth(report.getReportWidth());
			reportdashboard.setOrderId(count);
			
			if(foundReport !=null) {
				<#-- reportdashboard.setReport(foundReport); -->
				reportdashboard.setReportId(foundReport.getId());
				foundReport.addDashboardversionreport(reportdashboard);
			}
			
			if(dashboardPublishedVersion != null) {
				dashboardPublishedVersion.addDashboardversionreport(reportdashboard);
			}
			
			Dashboardversionreport createdReportdashboard = _reportdashboardRepository.save(reportdashboard);
			
			if(createdReportdashboard == null)
			{
				status = false;	
			}
			count++;
		}

		return status;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateDashboardversionreportOutput update(DashboardversionreportId reportdashboardId , UpdateDashboardversionreportInput input) {

		Dashboardversionreport reportdashboard = mapper.updateReportdashboardInputToDashboardversionreport(input);
		if(input.getDashboardId()!=null) {
			Dashboardversion foundDashboard = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getUser[=key?cap_first]() <#sep>,</#list></#if>,input.getDashboardId(), input.getDashboardVersion())).orElse(null);
			if(foundDashboard!=null) {
				foundDashboard.addDashboardversionreport(reportdashboard);
				<#--reportdashboard.setDashboardversion(foundDashboard);-->
			}
		}
		if(input.getReportId()!=null) {
			Report foundReport = _reportRepository.findById(input.getReportId()).orElse(null);
			if(foundReport!=null) {
				foundReport.addDashboardversionreport(reportdashboard);
				<#--reportdashboard.setReport(foundReport); -->
			}
		}

		Dashboardversionreport updatedReportdashboard = _reportdashboardRepository.save(reportdashboard);
		return mapper.reportdashboardToUpdateReportdashboardOutput(updatedReportdashboard);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(DashboardversionreportId reportdashboardId) {

		Dashboardversionreport existing = _reportdashboardRepository.findById(reportdashboardId).orElseThrow(() -> new EntityNotFoundException("Dashboard version report not found")); 
		
		Report report = _reportRepository.findById(reportdashboardId.getReportId()).orElseThrow(() -> new EntityNotFoundException("Report not found")); 
		report.removeDashboardversionreport(existing);
		
		Dashboardversion dashboardversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>reportdashboardId.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportdashboardId.getUser[=key?cap_first]() <#sep>,</#list></#if>, reportdashboardId.getDashboardId(), reportdashboardId.getDashboardVersion())).orElseThrow(() -> new EntityNotFoundException("Dashboard version not found")); 
		dashboardversion.removeDashboardversionreport(existing);
		
		_reportdashboardRepository.delete(existing);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindDashboardversionreportByIdOutput findById(DashboardversionreportId reportdashboardId) {

		Dashboardversionreport foundReportdashboard = _reportdashboardRepository.findById(reportdashboardId).orElse(null);
		if (foundReportdashboard == null)  
			return null ; 

		FindDashboardversionreportByIdOutput output=mapper.reportdashboardToFindReportdashboardByIdOutput(foundReportdashboard); 
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetDashboardversionOutput getDashboard(DashboardversionreportId reportdashboardId) {

		Dashboardversionreport foundReportdashboard = _reportdashboardRepository.findById(reportdashboardId).orElse(null);
		if (foundReportdashboard == null) {
			logHelper.getLogger().error("There does not exist a reportdashboard wth a id='{}'", reportdashboardId);
			return null;
		}
		Dashboardversion re = foundReportdashboard.getDashboardversionEntity();
		return mapper.dashboardversionToGetDashboardversionOutput(re, foundReportdashboard);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetReportOutput getReport(DashboardversionreportId reportdashboardId) {

		Dashboardversionreport foundReportdashboard = _reportdashboardRepository.findById(reportdashboardId).orElse(null);
		if (foundReportdashboard == null) {
			logHelper.getLogger().error("There does not exist a reportdashboard wth a id='{}'", reportdashboardId);
			return null;
		}
		Report re = foundReportdashboard.getReport();
		return mapper.reportToGetReportOutput(re, foundReportdashboard);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindDashboardversionreportByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Dashboardversionreport> foundReportdashboard = _reportdashboardRepository.findAll(search(search), pageable);
		List<Dashboardversionreport> reportdashboardList = foundReportdashboard.getContent();
		Iterator<Dashboardversionreport> reportdashboardIterator = reportdashboardList.iterator(); 
		List<FindDashboardversionreportByIdOutput> output = new ArrayList<>();

		while (reportdashboardIterator.hasNext()) {
			output.add(mapper.reportdashboardToFindReportdashboardByIdOutput(reportdashboardIterator.next()));
		}
		return output;
	}

	protected BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QDashboardversionreport reportdashboard= QDashboardversionreport.dashboardversionreport;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(reportdashboard, map,search.getJoinColumns());
		}
		return null;
	}

	protected void checkProperties(List<String> list) throws MalformedURLException  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("dashboardversion") ||
					list.get(i).replace("%20","").trim().equals("dashboardId") ||
					<#if (AuthenticationType!="none" && !UserInput??)>
					list.get(i).replace("%20","").trim().equals("userId") ||
				    <#elseif AuthenticationType!="none" && UserInput??>
					<#list PrimaryKeys as key,value>
					list.get(i).replace("%20","").trim().equals("user[=key?cap_first]") ||
					</#list>
					</#if>
					list.get(i).replace("%20","").trim().equals("version") ||
					list.get(i).replace("%20","").trim().equals("report") ||
					list.get(i).replace("%20","").trim().equals("reportId")
					)) 
			{
				throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	protected BooleanBuilder searchKeyValuePair(QDashboardversionreport reportdashboard, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("dashboardId")) {
				builder.and(reportdashboard.dashboardversionEntity.dashboardId.eq(Long.parseLong(joinCol.getValue())));
			}

			<#if (AuthenticationType!="none" && !UserInput??)>
			if(joinCol != null && joinCol.getKey().equals("userId")) {
				builder.and(reportdashboard.dashboardversionEntity.userId.eq(Long.parseLong(joinCol.getValue())));
			}
		<#elseif AuthenticationType!="none" && UserInput??>
		
			<#list PrimaryKeys as key,value>
		<#if value == "String">
			if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    	builder.and(reportdashboard.dashboardversionEntity.user[=key?cap_first].eq(joinCol.getValue()));
			}
		<#elseif value == "Long" ||value == "Double" || value == "Float" || value == "Boolean" || value == "Short">
			if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    	builder.and(reportdashboard.dashboardversionEntity.user[=key?cap_first].eq([=value].parse[=value](joinCol.getValue())));
			}
		<#elseif value == "Integer">
			if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    	builder.and(reportdashboard.dashboardversionEntity.user[=key?cap_first].eq(Integer.parseInt(joinCol.getValue())));
			}
		<#elseif value == "Date">
			if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    	builder.and(reportdashboard.dashboardversionEntity.user[=key?cap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
			}
		<#elseif value == "java.sql.Time">
			if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    	builder.and(reportdashboard.dashboardversionEntity.user[=key?cap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
			}
		</#if>
		</#list>
		</#if>

			if(joinCol != null && joinCol.getKey().equals("dashboardVersion")) {
				builder.and(reportdashboard.dashboardversionEntity.dashboardVersion.eq((joinCol.getValue())));
			}

			if(joinCol != null && joinCol.getKey().equals("reportId")) {
				builder.and(reportdashboard.report.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		return builder;
	}

	public DashboardversionreportId parseReportdashboardKey(String keysString) {

		String[] keyEntries = keysString.split(",");
		DashboardversionreportId reportdashboardId = new DashboardversionreportId();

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

		reportdashboardId.setDashboardId(Long.valueOf(keyMap.get("dashboardId")));
		<#if (AuthenticationType!="none" && !UserInput??)>
		reportdashboardId.setDashboardId(Long.valueOf(keyMap.get("userId")));
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		reportdashboardId.setDashboardId(Long.valueOf(keyMap.get("user[=key]")));
		</#list>
		</#if>
		reportdashboardId.setDashboardId(Long.valueOf(keyMap.get("dashboardVersion")));
		reportdashboardId.setReportId(Long.valueOf(keyMap.get("reportId")));
		return reportdashboardId;

	}	



}


