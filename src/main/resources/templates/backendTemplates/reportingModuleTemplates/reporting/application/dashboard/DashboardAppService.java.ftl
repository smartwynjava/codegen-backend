package [=PackageName].application.dashboard;

import [=PackageName].application.dashboard.dto.*;
<#if IncludeSharing>
import [=PackageName].application.dashboardrole.IDashboardroleAppService;
import [=PackageName].application.dashboarduser.IDashboarduserAppService;
import [=PackageName].application.dashboardrole.dto.CreateDashboardroleInput;
import [=PackageName].application.dashboarduser.dto.CreateDashboarduserInput;
import [=PackageName].domain.dashboardrole.IDashboardroleRepository;
import [=PackageName].domain.dashboarduser.IDashboarduserRepository;

import [=PackageName].domain.dashboardrole.Dashboardrole;
import [=PackageName].domain.dashboardrole.DashboardroleId;
import [=PackageName].domain.reportuser.Reportuser;
import [=PackageName].domain.reportuser.ReportuserId;
import [=PackageName].domain.dashboarduser.Dashboarduser;
import [=PackageName].domain.dashboarduser.DashboarduserId;
import [=PackageName].domain.reportuser.IReportuserRepository;
import [=PackageName].application.report.dto.ShareReportInputByRole;
import [=PackageName].application.report.dto.ShareReportInputByUser;
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepositoryExtended;

import [=EntityPackage].domain.core.authorization.role.Role;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]role;
</#if>
import [=PackageName].application.dashboardversion.IDashboardversionAppService;
import [=PackageName].application.dashboardversion.IDashboardversionMapper;
import [=PackageName].application.dashboardversion.dto.CreateDashboardversionInput;
import [=PackageName].application.dashboardversion.dto.CreateDashboardversionOutput;
import [=PackageName].application.dashboardversion.dto.UpdateDashboardversionInput;
import [=PackageName].application.dashboardversion.dto.UpdateDashboardversionOutput;
import [=PackageName].application.dashboardversionreport.IDashboardversionreportAppService;
import [=PackageName].application.report.IReportAppService;
import [=PackageName].application.report.IReportMapper;
import [=PackageName].application.report.dto.CreateReportInput;
import [=PackageName].application.report.dto.CreateReportOutput;
import [=PackageName].application.report.dto.FindReportByIdOutput;
import [=PackageName].application.report.dto.UpdateReportInput;
import [=PackageName].domain.dashboard.IDashboardRepository;
import [=PackageName].domain.dashboardversion.IDashboardversionRepository;
import [=PackageName].domain.dashboardversionreport.IDashboardversionreportRepository;
import [=PackageName].domain.dashboard.QDashboard;
import [=PackageName].domain.report.Report;
import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.reportversion.Reportversion;
import [=PackageName].domain.reportversion.ReportversionId;
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.dashboardversion.DashboardversionId;
import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;
import [=PackageName].domain.dashboardversionreport.DashboardversionreportId;
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]RepositoryExtended;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].domain.report.IReportRepository;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import [=PackageName].domain.reportversion.IReportversionRepository;
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import java.util.stream.Collectors;
import org.apache.commons.lang3.StringUtils;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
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

@Service("dashboardAppService")
public class DashboardAppService implements IDashboardAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	@Qualifier("dashboardRepository")
	protected IDashboardRepository _dashboardRepository;

	@Autowired
	@Qualifier("dashboardversionreportAppService")
	protected IDashboardversionreportAppService _reportDashboardAppService;

	@Autowired
	@Qualifier("reportAppService")
	protected IReportAppService _reportAppService;

	@Autowired
	@Qualifier("dashboardversionAppService")
	protected IDashboardversionAppService _dashboardversionAppservice;

	@Autowired
	@Qualifier("IDashboardversionMapperImpl")
	protected IDashboardversionMapper dashboardversionMapper;
    <#if IncludeSharing>
    
	@Autowired
	@Qualifier("dashboardroleAppService")
	protected IDashboardroleAppService _dashboardroleAppservice;

	@Autowired
	@Qualifier("dashboarduserAppService")
	protected IDashboarduserAppService _dashboarduserAppservice;
	
	@Autowired
	@Qualifier("dashboarduserRepository")
	protected IDashboarduserRepository _dashboarduserRepository;

	@Autowired
	@Qualifier("reportuserRepository")
	protected IReportuserRepository _reportuserRepository;
	
	@Autowired
	@Qualifier("dashboardroleRepository")
	protected IDashboardroleRepository _dashboardroleRepository;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]roleRepositoryExtended")
	protected I[=AuthenticationTable]roleRepositoryExtended _[=AuthenticationTable?uncap_first]roleRepository;
	</#if>

	@Autowired
	@Qualifier("dashboardversionRepository")
	protected IDashboardversionRepository _dashboardversionRepository;

	@Autowired
	@Qualifier("reportversionRepository")
	protected IReportversionRepository _reportversionRepository;

	@Autowired
	@Qualifier("dashboardversionreportRepository")
	protected IDashboardversionreportRepository _reportDashboardRepository;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]RepositoryExtended")
	protected I[=AuthenticationTable]RepositoryExtended _[=AuthenticationTable?uncap_first]Repository;

	@Autowired
	@Qualifier("IDashboardMapperImpl")
	protected IDashboardMapper mapper;

	@Autowired
	@Qualifier("IReportMapperImpl")
	protected IReportMapper reportMapper;

	@Autowired
	@Qualifier("reportRepository")
	protected IReportRepository _reportRepository;

	@Autowired
	protected LoggingHelper logHelper;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateDashboardOutput create(CreateDashboardInput input) {

		Dashboard dashboard = mapper.createDashboardInputToDashboard(input); 
		if(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getOwner[=key?cap_first]()!=null && <#else>input.getOwner[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getOwner[=key?cap_first](),<#else>input.getOwner[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	        
			if(found[=AuthenticationTable]!=null) {
				found[=AuthenticationTable].addDashboards(dashboard);
		<#--	//	dashboard.set[=AuthenticationTable](found[=AuthenticationTable]);-->
			}
		}

		Dashboard createdDashboard = _dashboardRepository.save(dashboard);
		CreateDashboardversionInput dashboardversion = mapper.creatDashboardInputToCreateDashboardversionInput(input);
		dashboardversion.setDashboardId(createdDashboard.getId());

		CreateDashboardversionOutput dashboardversionOutput = _dashboardversionAppservice.create(dashboardversion);

		return mapper.dashboardAndCreateDashboardversionOutputToCreateDashboardOutput(createdDashboard,dashboardversionOutput);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateDashboardOutput update(Long dashboardId, UpdateDashboardInput input) {

		DashboardversionId dashboardversionId = new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getUser[=key?cap_first]()<#sep>,</#list></#if>, dashboardId, "running");

		Dashboardversion rv = _dashboardversionRepository.findById(dashboardversionId).orElseThrow(() -> new EntityNotFoundException("Dashboard not found"));
		UpdateDashboardversionInput dashboardversion = mapper.updateDashboardInputToUpdateDashboardversionInput(input);
		dashboardversion.setDashboardId(rv.getDashboard().getId());
		dashboardversion.setDashboardVersion(rv.getDashboardVersion());
		dashboardversion.setVersiono(rv.getVersiono());
		dashboardversion.setIsRefreshed(false);

		UpdateDashboardversionOutput dashboardversionOutput =  _dashboardversionAppservice.update(dashboardversionId, dashboardversion);
        <#if IncludeSharing>
        
		Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId,<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> input.getUser[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
		if(dashboarduser !=null)
		{
			dashboarduser.setIsResetted(false);
			_dashboarduserRepository.save(dashboarduser);
		}
        </#if>
		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElseThrow(() -> new EntityNotFoundException("Dashboard not found"));
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(foundDashboard.getUser() !=null && foundDashboard.getUser().getId() == input.getUserId())
		<#elseif AuthenticationType!="none" && UserInput??>
		if(foundDashboard.get[=AuthenticationTable]() !=null && <#list PrimaryKeys as key,value>foundDashboard.get[=AuthenticationTable]().get[=key?cap_first]() == input.getUser[=key?cap_first]() <#sep>&& </#list>)
		</#if>
		{
			foundDashboard.setIsPublished(false);
			foundDashboard = _dashboardRepository.save(foundDashboard);
		}

		Long count =0L;
		for(UpdateReportInput reportInput : input.getReportDetails()) {
			Dashboardversionreport dashboardreport = _reportDashboardRepository.findById(new DashboardversionreportId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> input.getUser[=key?cap_first]()<#sep>,</#list></#if>,"running", reportInput.getId())).orElseThrow(() -> new EntityNotFoundException("Dashboard version not found"));
			if(reportInput.getReportWidth() !=null) {
				dashboardreport.setReportWidth(reportInput.getReportWidth());
			}
			else {
				dashboardreport.setReportWidth("mediumchart");
			}
			dashboardreport.setOrderId(count);
			count ++;

			 _reportDashboardRepository.save(dashboardreport);
		}

		return mapper.dashboardAndUpdateDashboardversionOutputToUpdateDashboardOutput(foundDashboard,dashboardversionOutput);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>) {

		Dashboard existing = _dashboardRepository.findById(dashboardId).orElseThrow(() -> new EntityNotFoundException("Dashboard not found")); 
		<#if IncludeSharing>
		existing.removeDashboardversion(_dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, dashboardId, "running")).orElse(null));
		existing.removeDashboardversion(_dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, dashboardId, "published")).orElse(null));
		
		_dashboardversionAppservice.delete(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running"));
		_dashboardversionAppservice.delete(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published"));

		List<Dashboarduser> reportUserList = _dashboarduserRepository.findByDashboardId(existing.getId());
		for(Dashboarduser reportuser : reportUserList)
		{
			reportuser.setOwnerSharingStatus(false);
			_dashboarduserRepository.save(reportuser);
		}
		
		existing.set[=AuthenticationTable](null);
		existing.setIsPublished(true);
		_dashboardRepository.save(existing);
		
		<#else>
		 List<Dashboardversionreport> dvrList = _reportDashboardRepository.findByDashboardId(dashboardId);
	     
			for(Dashboardversionreport dvr : dvrList) {
				dvr.getDashboardversionEntity().removeDashboardversionreport(dvr);
				dvr.getReport().removeDashboardversionreport(dvr);
				_reportDashboardRepository.delete(dvr);
			}

		existing.removeDashboardversion(_dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElse(null));
		existing.removeDashboardversion(_dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published")).orElse(null));
		
		_dashboardversionAppservice.delete(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running"));
		_dashboardversionAppservice.delete(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published"));

		_dashboardRepository.delete(existing);
		</#if>
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void deleteReportFromDashboard(Long dashboardId, Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>) {

		Dashboardversionreport existing = _reportDashboardRepository.findById(new DashboardversionreportId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "running", reportId)).orElse(null);
		
		
		Dashboardversion dv = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElse(null);
		
		if(dv !=null) {
            dv.removeDashboardversionreport(existing);
        }
		_reportRepository.findByReportIdAnd[=AuthenticationTable]Id(reportId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>).removeDashboardversionreport(existing);
		
	    _reportDashboardAppService.delete(new DashboardversionreportId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "running", reportId));
	
	    <#if IncludeSharing>
		List<Dashboardversionreport> dashboardReportList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "running", <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);

		Boolean sharable = true;
		for (Dashboardversionreport dashboardreport : dashboardReportList)
		{
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(dashboardreport.getReportId(), <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
			if(reportuser != null)
				sharable = false;
		}

		if(sharable) {
			Dashboard dashboard = _dashboardRepository.findByDashboardIdAnd[=AuthenticationTable]Id(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);
			dashboard.setIsShareable(sharable);
			dashboard.setIsPublished(false);
			_dashboardRepository.save(dashboard);
		}
        </#if>
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindDashboardByIdOutput findById(Long dashboardId) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		if (foundDashboard == null)  
			return null ; 

		FindDashboardByIdOutput output = mapper.dashboardToFindDashboardByIdOutput(foundDashboard); 
		return output;
	}

	public List<FindReportByIdOutput> setReportsList(Long dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, String version)
	{
		List<Dashboardversionreport> reportDashboardList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, version, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);

		List<FindReportByIdOutput> reportDetails = new ArrayList<>();
		for(Dashboardversionreport rd : reportDashboardList)
		{
			Reportversion reportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>rd.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>rd.getUser[=key?cap_first]()<#sep>,</#list></#if>, rd.getReportId(), version)).orElse(null);
			<#if IncludeSharing>
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(rd.getReportId(), <#if (AuthenticationType!="none" && !UserInput??)>rd.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>rd.getUser[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
			</#if>
			FindReportByIdOutput output= reportMapper.reportEntitiesToFindReportByIdOutput(rd.getReport(), reportversion<#if IncludeSharing>, reportuser</#if>); 
            <#if IncludeSharing>
			if(reportuser !=null)
			{
				output.setSharedWithMe(true);
			}

			List<Reportuser> reportuserList = _reportuserRepository.findByReportId(rd.getReportId());
			if(reportuserList !=null && !reportuserList.isEmpty()) {
				output.setSharedWithOthers(true);
			}
			</#if>
			output.setOrderId(rd.getOrderId());
			output.setReportWidth(rd.getReportWidth());
			reportDetails.add(output);
		}

		List<FindReportByIdOutput>  sortedReports = reportDetails.stream()
				.sorted(Comparator.comparing(FindReportByIdOutput::getOrderId))
				.collect(Collectors.toList());

		return sortedReports;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindDashboardByIdOutput findByDashboardIdAnd[=AuthenticationTable]Id(Long dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, String version) {

		Dashboard foundDashboard = _dashboardRepository.findByDashboardIdAnd[=AuthenticationTable]Id(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>);
		<#if IncludeSharing>
		Dashboarduser dashboarduser =  _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>)).orElse(null);
        </#if>
		if (foundDashboard == null<#if IncludeSharing> && dashboarduser == null</#if>)  
			return null ; 

		Dashboardversion dashboardVersion, publishedversion;
		publishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, dashboardId, "published")).orElse(null);
		if(StringUtils.isNotBlank(version) && version.equalsIgnoreCase("published")) {
			dashboardVersion = publishedversion;
		} else {
			dashboardVersion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, dashboardId, "running")).orElse(null);	
		}
		FindDashboardByIdOutput output = mapper.dashboardEntitiesToFindDashboardByIdOutput(foundDashboard,dashboardVersion<#if IncludeSharing>, dashboarduser</#if>); 

		<#if IncludeSharing>
		if(dashboarduser != null) {
			output.setSharedWithMe(true);
		}

		List<Dashboarduser> dashboarduserList = _dashboarduserRepository.findByDashboardId(dashboardId);
		if(dashboarduserList !=null && !dashboarduserList.isEmpty()){
			output.setSharedWithOthers(true);
		}

		if(publishedversion == null){
			output.setIsResetable(false);
		}
		else{
			output.setIsResetable(true);
		}
    </#if>
		return output;

	}

    <#if IncludeSharing>
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Get[=AuthenticationTable]Output get[=AuthenticationTable](Long dashboardId) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		if (foundDashboard == null) {
			logHelper.getLogger().error(String.format("There does not exist a dashboard wth a id=%s", dashboardId));
			return null;
		}
		
		[=AuthenticationTable] re = foundDashboard.get[=AuthenticationTable?cap_first]();
		return mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output(re, foundDashboard);
	}
    
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<Get[=AuthenticationTable]Output> get[=AuthenticationTable]sAssociatedWithDashboard(Long dashboardId, String search, Pageable pageable) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		Page<[=AuthenticationTable]> found[=AuthenticationTable] = _dashboarduserRepository.getDashboardusersList(dashboardId,search,pageable);
		List<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]List = found[=AuthenticationTable].getContent();
		Iterator<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]Iterator = [=AuthenticationTable?uncap_first]List.iterator();
		List<Get[=AuthenticationTable]Output> [=AuthenticationTable?uncap_first]sList = new ArrayList<>();

		while ([=AuthenticationTable?uncap_first]Iterator.hasNext()) {
			[=AuthenticationTable] [=AuthenticationTable?uncap_first] = [=AuthenticationTable?uncap_first]Iterator.next();
			Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>, </#list></#if>)).orElse(null);
			Get[=AuthenticationTable]Output output = mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable?uncap_first], foundDashboard);
			
			if(dashboarduser != null)
			{
				output.setEditable(dashboarduser.getEditable());
			}
			
			[=AuthenticationTable?uncap_first]sList.add(output);
		}

		return [=AuthenticationTable?uncap_first]sList;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<Get[=AuthenticationTable]Output> getAvailable[=AuthenticationTable]s(Long dashboardId, String search, Pageable pageable) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		Page<[=AuthenticationTable]> found[=AuthenticationTable] = _dashboarduserRepository.getAvailableDashboardusersList(dashboardId,search,pageable);
		List<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]List = found[=AuthenticationTable].getContent();
		Iterator<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]Iterator = [=AuthenticationTable?uncap_first]List.iterator();
		List<Get[=AuthenticationTable]Output> [=AuthenticationTable?uncap_first]sList = new ArrayList<>();

		while ([=AuthenticationTable?uncap_first]Iterator.hasNext()) {
			[=AuthenticationTable] [=AuthenticationTable?uncap_first] = [=AuthenticationTable?uncap_first]Iterator.next();
			Get[=AuthenticationTable]Output output = mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable?uncap_first], foundDashboard);
			[=AuthenticationTable?uncap_first]sList.add(output);
		}

		return [=AuthenticationTable?uncap_first]sList;
	}

	//Role
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<GetRoleOutput> getRolesAssociatedWithDashboard(Long dashboardId, String search, Pageable pageable) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		Page<Role> foundRole = _dashboardroleRepository.getDashboardrolesList(dashboardId,search,pageable);
		List<Role> roleList = foundRole.getContent();
		Iterator<Role> roleIterator = roleList.iterator();
		List<GetRoleOutput> rolesList = new ArrayList<>();

		while (roleIterator.hasNext()) {
			Role role = roleIterator.next();
			Dashboardrole dashboardrole = _dashboardroleRepository.findById(new DashboardroleId(dashboardId, role.getId())).orElse(null);
			GetRoleOutput output = mapper.roleToGetRoleOutput(role, foundDashboard);
			if(dashboardrole != null)
			{
				output.setEditable(dashboardrole.getEditable());
			}
			rolesList.add(output);
		}

		return rolesList;
	}

	//User
	// ReST API Call - GET /dashboard/1/user
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<GetRoleOutput> getAvailableRoles(Long dashboardId, String search, Pageable pageable) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		Page<Role> foundRole = _dashboardroleRepository.getAvailableDashboardrolesList(dashboardId,search,pageable);
		List<Role> roleList = foundRole.getContent();
		Iterator<Role> roleIterator = roleList.iterator();
		List<GetRoleOutput> rolesList = new ArrayList<>();

		while (roleIterator.hasNext()) {
			Role role = roleIterator.next();
			GetRoleOutput output = mapper.roleToGetRoleOutput(role, foundDashboard);
			rolesList.add(output);
		}

		return rolesList;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public DashboardDetailsOutput shareDashboard(Long dashboardId, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList) {
		Dashboard dashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		Dashboardversion ownerPublishedVersion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>dashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>, </#list></#if>, dashboard.getId(), "published")).orElse(null);
		if(ownerPublishedVersion==null)
		{
			return null;
		}
		
		List<Dashboardversionreport> dashboardReportsList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "published", <#if (AuthenticationType!="none" && !UserInput??)>dashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>, </#list></#if>);
		List<ShareReportInputByUser> reportUsers = new ArrayList<>();
		<#if (AuthenticationType!="none" && !UserInput??)>
		List<Long> usersWithSharedReportsByRole = new ArrayList<>();
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		List<[=IdClass]> usersWithSharedReportsByRole = new ArrayList<>();
		<#else>
		<#list PrimaryKeys as key,value>
		List<[=value]> usersWithSharedReportsByRole = new ArrayList<>();
		</#list>
		</#if>
		</#if>
		for(ShareReportInputByRole roleInput : rolesList)
		{
			Dashboardrole dashboardrole = _dashboardroleRepository.findById(new DashboardroleId(dashboardId, roleInput.getId())).orElse(null);
			if(dashboardrole == null) {
				CreateDashboardroleInput dashboardRoleInput = new CreateDashboardroleInput();
				dashboardRoleInput.setRoleId(roleInput.getId());
				dashboardRoleInput.setDashboardId(dashboardId);
				dashboardRoleInput.setEditable(roleInput.getEditable());
				dashboardRoleInput.setOwnerSharingStatus(true);
				_dashboardroleAppservice.create(dashboardRoleInput);
			}
			else if (dashboardrole !=null && !dashboardrole.getOwnerSharingStatus())
			{
				dashboardrole.setOwnerSharingStatus(true);
				dashboardrole.setEditable(roleInput.getEditable());
				_dashboardroleRepository.save(dashboardrole);
			}

			List<[=AuthenticationTable]role> userroleList = _[=AuthenticationTable?uncap_first]roleRepository.findByRoleId(roleInput.getId());
			for([=AuthenticationTable]role userrole : userroleList)
			{
				<#if (AuthenticationType!="none" && !UserInput??)>
				usersWithSharedReportsByRole.add(userrole.getUserId());
				<#elseif AuthenticationType!="none" && UserInput??>
				<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
				usersWithSharedReportsByRole.add(new [=IdClass](<#list PrimaryKeys as key,value>userrole.get[=AuthenticationTable][=key?cap_first]()<#sep>, </#list>));
				<#else>
				<#list PrimaryKeys as key,value>
				usersWithSharedReportsByRole.add(userrole.get[=AuthenticationTable][=key?cap_first]());
				</#list>
				</#if>
				</#if>
				Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId,<#if (AuthenticationType!="none" && !UserInput??)>userrole.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>userrole.get[=AuthenticationTable][=key?cap_first]()<#sep>, </#list></#if>)).orElse(null);

				if(dashboarduser != null ) {
					<#if (AuthenticationType!="none" && !UserInput??)>
					if(!dashboard.getUser().getId().equals(dashboarduser.getUser().getId())) {
					<#elseif AuthenticationType!="none" && UserInput??>
					if(<#list PrimaryKeys as key,value>!dashboard.get[=AuthenticationTable]().get[=key?cap_first]().equals(dashboarduser.get[=AuthenticationTable]().get[=key?cap_first]())<#sep> && </#list>) {
					</#if>
						shareDashboardWith[=AuthenticationTable](dashboarduser,ownerPublishedVersion, roleInput.getEditable());
						dashboarduser.setEditable(roleInput.getEditable());
						dashboarduser.setIsAssignedByRole(true);
						_dashboarduserRepository.save(dashboarduser);
					}
				}

				else {
					createDashboarduserAndDashboardVersion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>userrole.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>userrole.get[=AuthenticationTable][=key?cap_first]()<#sep>, </#list></#if>, roleInput.getEditable(),true);

				}

				ShareReportInputByUser reportInput = new ShareReportInputByUser();
				<#if (AuthenticationType!="none" && !UserInput??)>
				reportInput.setId(userrole.getUserId());
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				reportInput.set[=key?cap_first](userrole.get[=AuthenticationTable][=key?cap_first]());
				</#list>
				</#if>
				reportInput.setEditable(roleInput.getEditable());
				reportUsers.add(reportInput);
				
			}
		}

		for(ShareReportInputByUser userInput : usersList)
		{
			<#if (AuthenticationType!="none" && !UserInput??)>
			if(!usersWithSharedReportsByRole.contains(userInput.getId())) {
			<#elseif AuthenticationType!="none" && UserInput??>
			<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
			if(!usersWithSharedReportsByRole.contains(new [=IdClass](<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>, </#list>))) {
			<#else>
			<#list PrimaryKeys as key,value>
			if(!usersWithSharedReportsByRole.contains(userInput.get[=key?cap_first]())) {
			</#list>
			</#if>
			</#if>

			Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userInput.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>, </#list></#if>)).orElse(null);

				if(dashboarduser !=null ) {
				<#if (AuthenticationType!="none" && !UserInput??)>
				if(!dashboard.getUser().getId().equals(dashboarduser.getUser().getId())) {
				<#elseif AuthenticationType!="none" && UserInput??>
				if(<#list PrimaryKeys as key,value>!dashboard.get[=AuthenticationTable]().get[=key?cap_first]().equals(dashboarduser.get[=AuthenticationTable]().get[=key?cap_first]())<#sep> && </#list>) {
				</#if>
					shareDashboardWith[=AuthenticationTable](dashboarduser,ownerPublishedVersion, userInput.getEditable());
					dashboarduser.setEditable(userInput.getEditable());
					dashboarduser.setIsAssignedByRole(false);
					_dashboarduserRepository.save(dashboarduser);
				}
				}

				else {
					createDashboarduserAndDashboardVersion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>userInput.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>, </#list></#if>,userInput.getEditable(),false);
				}

				ShareReportInputByUser reportInput = new ShareReportInputByUser();
				<#if (AuthenticationType!="none" && !UserInput??)>
				reportInput.setId(userInput.getId());
				<#elseif AuthenticationType!="none" && UserInput??>
				<#list PrimaryKeys as key,value>
				reportInput.set[=key?cap_first](userInput.get[=key?cap_first]());
				</#list>
				</#if>
				reportInput.setEditable(userInput.getEditable());
				reportUsers.add(reportInput);
			}
		}

		for(Dashboardversionreport dvr :dashboardReportsList)
		{
			_reportAppService.shareReport(dvr.getReportId(),true, usersList, rolesList);

			for(ShareReportInputByUser reportuser : reportUsers) {
				Dashboardversionreport running = _reportDashboardRepository.findById(new DashboardversionreportId(dvr.getDashboardId(), <#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "running", dvr.getReportId())).orElse(null);

				if(running == null) {
					running = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr, <#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "running");
					_reportDashboardRepository.save(running);
				}
				if(reportuser.getEditable()) {
					Dashboardversionreport published = _reportDashboardRepository.findById(new DashboardversionreportId(dvr.getDashboardId(), <#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "published", dvr.getReportId())).orElse(null);

					if(published == null) {
						published = dashboardversionMapper.dashboardversionreportToDashboardversionreport(running, <#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "published");
						_reportDashboardRepository.save(published);
					}
				}

			}
		}

		DashboardDetailsOutput dashboardDetails = mapper.dashboardEntitiesToDashboardDetailsOutput(dashboard, ownerPublishedVersion, null);
		dashboardDetails.setSharedWithOthers(true);
		return dashboardDetails;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public DashboardDetailsOutput editDashboardAccess(Long dashboardId, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList) {

		Dashboard dashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		Dashboardversion ownerPublishedVersion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>dashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>, </#list></#if>, dashboard.getId(), "published")).orElse(null);
		if(ownerPublishedVersion==null)
		{
			return null;
		}

		List<Dashboardversionreport> dashboardReportsList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "published", <#if (AuthenticationType!="none" && !UserInput??)>dashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>, </#list></#if>);
		List<ShareReportInputByUser> reportUsers = new ArrayList<>();
		<#if (AuthenticationType!="none" && !UserInput??)>
		List<Long> usersWithSharedReportsByRole = new ArrayList<>();
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		List<[=IdClass]> usersWithSharedReportsByRole = new ArrayList<>();
		<#else>
		<#list PrimaryKeys as key,value>
		List<[=value]> usersWithSharedReportsByRole = new ArrayList<>();
		</#list>
		</#if>
		</#if>
		for(ShareReportInputByRole roleInput : rolesList)
		{
			Dashboardrole dashboardRole= _dashboardroleRepository.findById(new DashboardroleId(dashboardId, roleInput.getId())).orElse(null);
			if(roleInput.getEditable() !=null)
			{
				dashboardRole.setEditable(roleInput.getEditable());
				dashboardRole.setOwnerSharingStatus(true);
				_dashboardroleRepository.save(dashboardRole);
			}
			else 
			{
				dashboardRole.setOwnerSharingStatus(false);
				_dashboardroleRepository.save(dashboardRole);
			}

			List<[=AuthenticationTable]role> userroleList = _[=AuthenticationTable?uncap_first]roleRepository.findByRoleId(roleInput.getId());
			for([=AuthenticationTable]role userrole : userroleList)
			{
				Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userrole.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>userrole.get[=AuthenticationTable?cap_first][=key?cap_first]()<#sep>, </#list></#if>)).orElse(null);

                <#if (AuthenticationType!="none" && !UserInput??)>
				if(!dashboarduser.getUser().getId().equals(userrole.getUserId())) {
				<#elseif AuthenticationType!="none" && UserInput??>
				if(<#list PrimaryKeys as key,value>!dashboard.get[=AuthenticationTable]().get[=key?cap_first]().equals(userrole.get[=AuthenticationTable?cap_first][=key?cap_first]())<#sep> && </#list>) {
				</#if>
					
               <#if (AuthenticationType!="none" && !UserInput??)>
				usersWithSharedReportsByRole.add(userrole.getUserId());
				<#elseif AuthenticationType!="none" && UserInput??>
				<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
				usersWithSharedReportsByRole.add(new [=IdClass](<#list PrimaryKeys as key,value>userrole.get[=AuthenticationTable][=key?cap_first]()<#sep>, </#list>));
				<#else>
				<#list PrimaryKeys as key,value>
				usersWithSharedReportsByRole.add(userrole.get[=AuthenticationTable][=key?cap_first]());
				</#list>
				</#if>
				</#if>
					if(dashboarduser.getIsAssignedByRole())
					{
						if(dashboarduser !=null && roleInput.getEditable() !=null) {

							shareDashboardWith[=AuthenticationTable](dashboarduser,ownerPublishedVersion, roleInput.getEditable());
							dashboarduser.setEditable(roleInput.getEditable());
							dashboarduser.setIsAssignedByRole(true);
							_dashboarduserRepository.save(dashboarduser);

						}
						else if (roleInput.getEditable() == null && dashboarduser !=null) {

							dashboarduser.setOwnerSharingStatus(false);
							_dashboarduserRepository.save(dashboarduser);
						}

						ShareReportInputByUser reportInput = new ShareReportInputByUser();
						<#if (AuthenticationType!="none" && !UserInput??)>
						reportInput.setId(userrole.getUserId());
				       <#elseif AuthenticationType!="none" && UserInput??>
					   <#list PrimaryKeys as key,value>
					   reportInput.set[=key?cap_first](userrole.get[=AuthenticationTable][=key?cap_first]());
					   </#list>
				       </#if>
						reportInput.setEditable(roleInput.getEditable());
						reportUsers.add(reportInput);
					}
				}
			}

		}

		for(ShareReportInputByUser userInput : usersList)
		{
			<#if (AuthenticationType!="none" && !UserInput??)>
			if(!usersWithSharedReportsByRole.contains(userInput.getId())) {
			<#elseif AuthenticationType!="none" && UserInput??>
			<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
			if(!usersWithSharedReportsByRole.contains(new [=IdClass](<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>, </#list>))) {
			<#else>
			<#list PrimaryKeys as key,value>
			if(!usersWithSharedReportsByRole.contains(userInput.get[=key?cap_first]())) {
			</#list>
			</#if>
			</#if>
				Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userInput.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>, </#list></#if>)).orElse(null);

				if(dashboarduser !=null && !dashboarduser.getIsAssignedByRole())
				{
					if(dashboarduser !=null && userInput.getEditable() != null) {
						shareDashboardWith[=AuthenticationTable](dashboarduser,ownerPublishedVersion, userInput.getEditable());
						dashboarduser.setEditable(userInput.getEditable());
						dashboarduser.setIsAssignedByRole(false);
						_dashboarduserRepository.save(dashboarduser);

					}
					else if (userInput.getEditable() == null && dashboarduser !=null) {
						dashboarduser.setOwnerSharingStatus(false);
						dashboarduser = _dashboarduserRepository.save(dashboarduser);
					}

					ShareReportInputByUser reportInput = new ShareReportInputByUser();
					<#if (AuthenticationType!="none" && !UserInput??)>
					reportInput.setId(userInput.getId());
				    <#elseif AuthenticationType!="none" && UserInput??>
					<#list PrimaryKeys as key,value>
					reportInput.set[=key?cap_first](userInput.get[=key?cap_first]());
					</#list>
				    </#if>
					reportInput.setEditable(userInput.getEditable());
					reportUsers.add(reportInput);
				}

			}
		}

		for(Dashboardversionreport dvr :dashboardReportsList)
		{
			_reportAppService.editReportAccess(dvr.getReportId(), usersList, rolesList);

			for(ShareReportInputByUser reportuser : reportUsers) {

				if(reportuser.getEditable() !=null) {
					Dashboardversionreport running = _reportDashboardRepository.findById(new DashboardversionreportId(dvr.getDashboardId(), <#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "running", dvr.getReportId())).orElse(null);
					if(running == null) {
						running = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr, <#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "published");
						_reportDashboardRepository.save(running);
					}

					if(reportuser.getEditable()) {
						Dashboardversionreport published = _reportDashboardRepository.findById(new DashboardversionreportId(dvr.getDashboardId(), <#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "published", dvr.getReportId())).orElse(null);

						if(published ==null) {
							published = dashboardversionMapper.dashboardversionreportToDashboardversionreport(running,<#if (AuthenticationType!="none" && !UserInput??)>reportuser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportuser.get[=key?cap_first]()<#sep>, </#list></#if>, "published");
						}

						_reportDashboardRepository.save(published);
					}
				}
			}
		}


		DashboardDetailsOutput dashboardDetails = mapper.dashboardEntitiesToDashboardDetailsOutput(dashboard, ownerPublishedVersion, null);
		return dashboardDetails;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void createDashboarduserAndDashboardVersion(Dashboardversion ownerReportversion, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Boolean editable, Boolean isAssigByRole)
	{
		CreateDashboarduserInput createDashboarduserInput = new CreateDashboarduserInput();
		createDashboarduserInput.setDashboardId(ownerReportversion.getDashboardId());
		<#if (AuthenticationType!="none" && !UserInput??)>
		createDashboarduserInput.setUserId(userId);
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		createDashboarduserInput.setUser[=key?cap_first](user[=key?cap_first]);
		</#list></#if>
		createDashboarduserInput.setEditable(editable);
		createDashboarduserInput.setIsAssignedByRole(isAssigByRole);
		createDashboarduserInput.setIsResetted(true);
		createDashboarduserInput.setIsRefreshed(true);
		createDashboarduserInput.setOwnerSharingStatus(true);
		createDashboarduserInput.setRecipientSharingStatus(true);
		_dashboarduserAppservice.create(createDashboarduserInput);

        <#if (AuthenticationType!="none" && !UserInput??)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(userId).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list>)).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		<#else>
		<#list PrimaryKeys as key,value>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>user[=key?cap_first] <#sep>,</#list>).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		</#list>
		</#if>
		</#if>
		       
		if(editable) {
			Dashboardversion publishedDashboardversion = dashboardversionMapper.dashboardversionToDashboardversion(ownerReportversion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
			publishedDashboardversion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
			_dashboardversionRepository.save(publishedDashboardversion);
			Dashboardversion runningDashboardversion = dashboardversionMapper.dashboardversionToDashboardversion(ownerReportversion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 
			runningDashboardversion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
			_dashboardversionRepository.save(runningDashboardversion);
		}
		else {
			Dashboardversion runningdashboardversion = dashboardversionMapper.dashboardversionToDashboardversion(ownerReportversion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 

			runningdashboardversion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
			_dashboardversionRepository.save(runningdashboardversion);
		}
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void shareDashboardWith[=AuthenticationTable](Dashboarduser dashboarduser, Dashboardversion ownerPublishedVersion, Boolean editable)
	{
        <#if (AuthenticationType!="none" && !UserInput??)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(dashboarduser.getUserId()).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
        <#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>dashboarduser.getUser[=key?cap_first]()<#sep>, </#list>)).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		<#else>
		<#list PrimaryKeys as key,value>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>dashboarduser.getUser[=key?cap_first]()<#sep>,</#list>).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		</#list>
		</#if>
		</#if>
		Dashboardversion dashboardPublishedVersion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>,dashboarduser.getDashboardId(),"published")).orElse(null);
		Dashboardversion dashboardRunningVersion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>,dashboarduser.getDashboardId(),"running")).orElse(null);

		if(dashboarduser.getEditable() && !editable) {

			if(dashboarduser.getOwnerSharingStatus()) {
				if(dashboarduser.getIsResetted()) {
					if (dashboardPublishedVersion != null) {
					   _dashboardversionRepository.delete(dashboardPublishedVersion);	
					}

					Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 
					publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
					_dashboardversionRepository.save(publishedVersion);
				}
				else if(!dashboarduser.getIsResetted()) {
					Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 

					publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
					_dashboardversionRepository.save(publishedVersion);
				}
			}
			else
			{
				if(dashboarduser.getIsResetted() && dashboardPublishedVersion != null) {
						_dashboardversionRepository.delete(dashboardPublishedVersion);	
				}
			}


		} else if(!dashboarduser.getEditable() && !editable) {
			if(dashboarduser.getOwnerSharingStatus()) {
				if(dashboardPublishedVersion !=null && !dashboarduser.getIsResetted()) {
					Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
					publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
					_dashboardversionRepository.save(publishedVersion);
				}
				else if(dashboarduser.getIsResetted()) {
					if (dashboardPublishedVersion != null) {
						_dashboardversionRepository.delete(dashboardPublishedVersion);	
					}
					Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 

					publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
					_dashboardversionRepository.save(publishedVersion);
				}
			}


		} else if(dashboarduser.getEditable() && editable) {
			if(dashboarduser.getOwnerSharingStatus()) {
				Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_dashboardversionRepository.save(publishedVersion);
			}

		} else if(!dashboarduser.getEditable() && editable) {
			if(dashboarduser.getOwnerSharingStatus()) {
				if(dashboardPublishedVersion !=null && !dashboarduser.getIsResetted()) {
					Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
					publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
					_dashboardversionRepository.save(publishedVersion);
				}
				else if(dashboarduser.getIsResetted()) {

					if (dashboardPublishedVersion != null) {
						_dashboardversionRepository.delete(dashboardPublishedVersion);	
					}

					Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
					publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
					_dashboardversionRepository.save(publishedVersion);
				}
			}
			else
			{
				Dashboardversion publishedVersion =dashboardversionMapper.dashboardversionToDashboardversion(dashboardRunningVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_dashboardversionRepository.save(publishedVersion);
			}

		}

		if(!dashboarduser.getOwnerSharingStatus()) {
			dashboarduser.setOwnerSharingStatus(true);
			dashboarduser.setIsRefreshed(false);
			_dashboarduserRepository.save(dashboarduser);	
		}
	}
	</#if>
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<DashboardDetailsOutput> getDashboards(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable) 
	{ 
		Page<DashboardDetailsOutput> foundDashboard = _dashboardRepository.getAllDashboardsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, search, pageable) ;
		List<DashboardDetailsOutput> dashboardList = foundDashboard.getContent();

		return dashboardList ;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<DashboardDetailsOutput> getAvailableDashboards(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId, String search, Pageable pageable) 
	{ 
		Page<DashboardDetailsOutput> foundDashboard = _dashboardRepository.getAvailableDashboardsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, search, pageable) ;
		List<DashboardDetailsOutput> dashboardList = foundDashboard.getContent();

		return dashboardList ;
	}

    <#if IncludeSharing>
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<DashboardDetailsOutput> getSharedDashboards(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable) 
	{ 
		Page<DashboardDetailsOutput> foundDashboard = _dashboardRepository.getSharedDashboardsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, search, pageable) ;
		List<DashboardDetailsOutput> dashboardList = foundDashboard.getContent();

		return dashboardList ;
	}


	@Transactional(propagation = Propagation.REQUIRED)
	public DashboardDetailsOutput updateRecipientSharingStatus (<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId, Boolean status) {

		Dashboarduser foundDashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		if(foundDashboarduser ==null)
			return null;
		foundDashboarduser.setRecipientSharingStatus(status);
		foundDashboarduser = _dashboarduserRepository.save(foundDashboarduser);

		Dashboardversion foundDashboardversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElse(null);
		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);

		return mapper.dashboardEntitiesToDashboardDetailsOutput(foundDashboard,foundDashboardversion,foundDashboarduser);

	}
    
    </#if>
	@Transactional(propagation = Propagation.REQUIRED)
	public FindDashboardByIdOutput publishDashboard(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
        <#if IncludeSharing>
		List<Dashboarduser> dashboarduserList = _dashboarduserRepository.findByDashboardId(dashboardId);
		for(Dashboarduser dashboarduser: dashboarduserList)
		{
			dashboarduser.setIsRefreshed(false);
			_dashboarduserRepository.save(dashboarduser);
		}
		
        </#if>
		foundDashboard.setIsPublished(true);
		foundDashboard = _dashboardRepository.save(foundDashboard);

		Dashboardversion foundDashboardversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElse(null);
		Dashboardversion foundPublishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published")).orElse(null);
		Dashboardversion publishedVersion = dashboardversionMapper.dashboardversionToDashboardversion(foundDashboardversion, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "published");
		
		if(foundPublishedversion !=null)
		{
			publishedVersion.setVersiono(foundPublishedversion.getVersiono());
		}
		else
			publishedVersion.setVersiono(0L);
		
		_dashboardversionRepository.save(publishedVersion);
		<#if !IncludeSharing>
		foundDashboardversion.setIsRefreshed(true);
		_dashboardversionRepository.save(foundDashboardversion);
		
        </#if>
		//check if report is added in running version
		List<Dashboardversionreport> dashboardreportList  = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "running", <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);

		for(Dashboardversionreport dashboardreport : dashboardreportList)
		{
			Dashboardversionreport publishedDashboardreport = _reportDashboardRepository.findById(new DashboardversionreportId(dashboardId,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>,"published", dashboardreport.getReportId())).orElse(null);
			if(publishedDashboardreport !=null) {
				publishedDashboardreport.setOrderId(dashboardreport.getOrderId());
				publishedDashboardreport.setReportWidth(dashboardreport.getReportWidth());
				_reportDashboardRepository.save(publishedDashboardreport);

			}
			else
			{
				publishedDashboardreport = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dashboardreport, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "published");
				_reportDashboardRepository.save(publishedDashboardreport);
			}

			_reportAppService.publishReport(<#if (AuthenticationType!="none" && !UserInput??)>dashboardreport.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboardreport.getUser[=key?cap_first]()<#sep>,</#list></#if>, dashboardreport.getReportId());
		}

		//check if report is removed from running version
		List<Dashboardversionreport> dashboardPublishedreportList  = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "published", <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);

		for(Dashboardversionreport dashboardeport : dashboardPublishedreportList)
		{
			Dashboardversionreport runningDashboardreport = _reportDashboardRepository.findById(new DashboardversionreportId(dashboardId,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>,"running", dashboardeport.getReportId())).orElse(null);
			if(runningDashboardreport == null) {

				runningDashboardreport = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dashboardeport,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "published");
				runningDashboardreport.getReport().removeDashboardversionreport(runningDashboardreport);
				runningDashboardreport.getDashboardversionEntity().removeDashboardversionreport(runningDashboardreport);
				
				_reportDashboardRepository.delete(runningDashboardreport);
				<#if IncludeSharing>
				Reportversion reportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>dashboardeport.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboardeport.getUser[=key?cap_first]()<#sep>,</#list></#if>, dashboardeport.getReportId(), "running")).orElseThrow(() -> new EntityNotFoundException("Reportversion not found"));
				
				if(reportversion.getIsAssignedByDashboard())
				{
					_reportAppService.delete(dashboardeport.getReportId(),<#if (AuthenticationType!="none" && !UserInput??)>dashboardeport.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboardeport.getUser[=key?cap_first]()<#sep>,</#list></#if>);
				}
				</#if>
			}
		}

		return mapper.dashboardEntitiesToFindDashboardByIdOutput(foundDashboard,foundDashboardversion<#if IncludeSharing>,null</#if>);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public FindDashboardByIdOutput refreshDashboard(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId) {
        <#if IncludeSharing>
		Dashboarduser foundDashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		</#if>
		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElseThrow(() -> new EntityNotFoundException("Dashboard not found"));

        <#if IncludeSharing>
		if(foundDashboarduser !=null && foundDashboarduser.getOwnerSharingStatus()) {

			Dashboardversion ownerPublishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>foundDashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>foundDashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>, dashboardId, "published")).orElse(null);
			<#if (AuthenticationType!="none" && !UserInput??)>
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(userId).orElse(null);
            
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		    [=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list>)).orElse(null);
		<#else>
		<#list PrimaryKeys as key,value>
		    [=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>user[=key?cap_first] <#sep>,</#list>).orElse(null);
		</#list>
		</#if>
		</#if>
			Dashboardversion publishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published")).orElse(null);
			Dashboardversion updatedVersion;
			if(publishedversion == null)
			{
				updatedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedversion,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "published"); 
			}
			else
			{
				updatedVersion = dashboardversionMapper.dashboardversionToDashboardversion(publishedversion, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "running"); 
			}

			updatedVersion.set[=AuthenticationTable](found[=AuthenticationTable]);
			_dashboardversionRepository.save(updatedVersion);
			foundDashboarduser.setIsRefreshed(true);
			foundDashboarduser.setIsResetted(false);
			foundDashboarduser = _dashboarduserRepository.save(foundDashboarduser);

			List<Dashboardversionreport> dvrList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "published",<#if (AuthenticationType!="none" && !UserInput??)>foundDashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>foundDashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>);
			for(Dashboardversionreport dvr : dvrList)
			{
				Dashboardversionreport updateDashboardreport = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "published");
				_reportDashboardRepository.save(updateDashboardreport);
				_reportAppService.refreshReport(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>,dvr.getReportId());

			}

			Dashboardversion runningversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElse(null);

			FindDashboardByIdOutput output = mapper.dashboardEntitiesToFindDashboardByIdOutput(foundDashboard,runningversion,foundDashboarduser);
			output.setSharedWithMe(true);
			return output;

		} 
		else
		</#if> 
		if(foundDashboard !=null && <#if (AuthenticationType!="none" && !UserInput??)>foundDashboard.getUser() !=null && foundDashboard.getUser().getId() == userId<#elseif AuthenticationType!="none" && UserInput??>foundDashboard.get[=AuthenticationTable?cap_first]() !=null && <#list PrimaryKeys as key,value>foundDashboard.get[=AuthenticationTable?cap_first]().get[=key?cap_first]() == user[=key?cap_first]<#sep> && </#list></#if>) {
			
			Dashboardversion ownerPublishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published")).orElse(null);
			Dashboardversion ownerRunningversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElseThrow(() -> new EntityNotFoundException("Dashboard version not found"));
			
			<#if (AuthenticationType!="none" && !UserInput??)>
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(userId).orElse(null);
            
			<#elseif AuthenticationType!="none" && UserInput??>
			<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		    [=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list>)).orElse(null);
			
			<#else>
			<#list PrimaryKeys as key,value>
		    [=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>user[=key?cap_first] <#sep>,</#list>).orElse(null);
			
			</#list>
			</#if>
			</#if>
			Dashboardversion updatedVersion = dashboardversionMapper.dashboardversionToDashboardversion(ownerPublishedversion,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, "running"); 
			updatedVersion.set[=AuthenticationTable](found[=AuthenticationTable]);
			updatedVersion.setVersiono(ownerRunningversion.getVersiono());
			updatedVersion.setIsRefreshed(true);
			_dashboardversionRepository.save(updatedVersion);
			
			List<Dashboardversionreport> dvrList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "published",<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);
			for(Dashboardversionreport dvr : dvrList)
			{
				Dashboardversionreport updateDashboardreport = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, "running");
				_reportDashboardRepository.save(updateDashboardreport);
				_reportAppService.refreshReport(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>,dvr.getReportId());

			}
			
			Dashboardversion runningversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, dashboardId, "running")).orElse(null);

			FindDashboardByIdOutput output = mapper.dashboardEntitiesToFindDashboardByIdOutput(foundDashboard,runningversion<#if IncludeSharing>,null</#if>);
			<#if IncludeSharing>
			output.setSharedWithMe(false);
			</#if>
			return output;
			
		}

		return null;
	}

	<#if IncludeSharing>
	@Transactional(propagation = Propagation.REQUIRED)
	public DashboardDetailsOutput changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>Long ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] owner[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>Long newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] newOwner[=key?cap_first]<#sep>,</#list></#if>) {

		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);
		<#if (AuthenticationType!="none" && !UserInput??)>
		[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(newOwnerId).orElse(null);
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		[=AuthenticationTable] found[=AuthenticationTable?cap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>, </#list>)).orElse(null);
		<#else>
		<#list PrimaryKeys as key,value>
		[=AuthenticationTable] found[=AuthenticationTable?cap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>newOwner[=key?cap_first] <#sep>,</#list>).orElse(null);
		</#list>
		</#if>
		</#if>
   
		Dashboardversion dashboardRunningversion;
		<#if IncludeSharing>
		Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		
		if(dashboarduser != null) {

			dashboardRunningversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElse(null);
			Dashboardversion dashboardPublishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published")).orElse(null);

			if(dashboardPublishedversion == null) {
				dashboardPublishedversion = dashboardversionMapper.dashboardversionToDashboardversion(dashboardRunningversion, <#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, "published");
				dashboardPublishedversion.set[=AuthenticationTable](found[=AuthenticationTable]);
				_dashboardversionRepository.save(dashboardPublishedversion);
			}

			_dashboarduserRepository.delete(dashboarduser);
		}
		else {
	    </#if>	
			Dashboardversion foundOwnerDashboardRunningversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running")).orElse(null);
			Dashboardversion foundOwnerDashboardPublishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published")).orElse(null);
			dashboardRunningversion = dashboardversionMapper.dashboardversionToDashboardversion(foundOwnerDashboardRunningversion, <#if (AuthenticationType!="none" && !UserInput??)>foundUser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>found[=AuthenticationTable].get[=key?cap_first]()<#sep>,</#list></#if>, "running");
			dashboardRunningversion.set[=AuthenticationTable](found[=AuthenticationTable]);
			_dashboardversionRepository.save(dashboardRunningversion);

			Dashboardversion dashboardPublishedversion = dashboardversionMapper.dashboardversionToDashboardversion(foundOwnerDashboardPublishedversion, <#if (AuthenticationType!="none" && !UserInput??)>foundUser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>found[=AuthenticationTable].get[=key?cap_first]()<#sep>,</#list></#if>, "published");

			dashboardPublishedversion.set[=AuthenticationTable](found[=AuthenticationTable]);
			_dashboardversionRepository.save(dashboardPublishedversion);
		<#if IncludeSharing>
		}
        </#if>

		List<Dashboardversionreport> dvrRunningList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId,"running", <#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>);
		List<Dashboardversionreport> dvrPublishedList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId,"published", <#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>);

		for(Dashboardversionreport dvr : dvrRunningList)
		{
			_reportAppService.changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, dvr.getReportId(), <#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>);	
			<#if IncludeSharing>
			Reportuser ru = _reportuserRepository.findById(new ReportuserId(dvr.getReportId(), <#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
			if(ru == null) {
				Dashboardversionreport updatedRunning = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr, <#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, "running");
				_reportDashboardRepository.save(updatedRunning);
			}
			</#if> 
			_reportDashboardRepository.delete(dvr);

			Dashboardversionreport ownerPublished = _reportDashboardRepository.findById(new DashboardversionreportId(dvr.getDashboardId(),<#if (AuthenticationType!="none" && !UserInput??)>dvr.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dvr.getUser[=key?cap_first]()<#sep>,</#list></#if>, "published", dvr.getReportId())).orElse(null);
			if(ownerPublished !=null) 
				_reportDashboardRepository.delete(ownerPublished);
		}

		for(Dashboardversionreport dvr : dvrPublishedList) {

			if(!dvrRunningList.stream().filter(o -> o.getReportId().equals(dvr.getReportId())).findFirst().isPresent()) {

				_reportAppService.changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, dvr.getReportId(),<#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>);	
				<#if IncludeSharing>
				Reportuser ru = _reportuserRepository.findById(new ReportuserId(dvr.getReportId(), <#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
				if(ru == null) {
					Dashboardversionreport updatedPublished = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr, <#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, "published");
					_reportDashboardRepository.save(updatedPublished);
				}
                </#if>
				_reportDashboardRepository.delete(dvr);
			}           
            <#if IncludeSharing>
			Reportuser ru = _reportuserRepository.findById(new ReportuserId(dvr.getReportId(), <#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
			if(ru == null) {
				Dashboardversionreport updatedPublished = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr, <#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, "published");
				_reportDashboardRepository.save(updatedPublished);
			}
			</#if>

		}

		_dashboardversionAppservice.delete(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "running"));
		_dashboardversionAppservice.delete(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published"));

		foundDashboard.set[=AuthenticationTable](found[=AuthenticationTable]);
		_dashboardRepository.save(foundDashboard);

		return mapper.dashboardEntitiesToDashboardDetailsOutput(foundDashboard,dashboardRunningversion<#if IncludeSharing>,null</#if>);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public FindDashboardByIdOutput resetDashboard(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId) {

		Dashboarduser foundDashboarduser = _dashboarduserRepository.findById(new DashboarduserId(dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		Dashboard foundDashboard = _dashboardRepository.findById(dashboardId).orElse(null);

		Dashboardversion publishedversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, dashboardId, "published")).orElse(null);
		if(publishedversion !=null)
		{
			Dashboardversion runningversion = dashboardversionMapper.dashboardversionToDashboardversion(publishedversion,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "running");
			runningversion = _dashboardversionRepository.save(runningversion);


			foundDashboarduser.setIsResetted(true);
			foundDashboarduser = _dashboarduserRepository.save(foundDashboarduser);

			List<Dashboardversionreport> dvrList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "published", <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);
			for(Dashboardversionreport dvr : dvrList)
			{
				Dashboardversionreport updateDashboardreport = dashboardversionMapper.dashboardversionreportToDashboardversionreport(dvr,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "running");
				_reportDashboardRepository.save(updateDashboardreport);
				_reportAppService.resetReport(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>,dvr.getReportId());

			}

			List<Dashboardversionreport> dvrRunningList = _reportDashboardRepository.findByDashboardIdAndVersionAnd[=AuthenticationTable]Id(dashboardId, "running",<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);
			for(Dashboardversionreport dvr : dvrRunningList)
			{
				if(!dvrList.stream().filter(o -> o.getReportId().equals(dvr.getReportId())).findFirst().isPresent()) {
					_reportDashboardRepository.delete(dvr);
				}

			}

			if(foundDashboarduser!=null && !foundDashboarduser.getEditable()) {
				_dashboardversionRepository.delete(publishedversion);
			}

			FindDashboardByIdOutput output = mapper.dashboardEntitiesToFindDashboardByIdOutput(foundDashboard,runningversion,foundDashboarduser);
			<#if IncludeSharing>
			output.setSharedWithMe(true);
			</#if>
			return output;
		}

		return null;
	}
	</#if>

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindDashboardByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Dashboard> foundDashboard = _dashboardRepository.findAll(search(search), pageable);
		List<Dashboard> dashboardList = foundDashboard.getContent();
		Iterator<Dashboard> dashboardIterator = dashboardList.iterator(); 
		List<FindDashboardByIdOutput> output = new ArrayList<>();

		while (dashboardIterator.hasNext()) {
			Dashboard dashboard = dashboardIterator.next();
			Dashboardversion dashboardVersion =_dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>dashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>,dashboard.getId(), "running")).orElseThrow(() -> new EntityNotFoundException("Dashboard version not found"));
			<#if IncludeSharing>
			Dashboarduser dashboarduser =  _dashboarduserRepository.findById(new DashboarduserId(dashboard.getId(), <#if (AuthenticationType!="none" && !UserInput??)>dashboardVersion.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboardVersion.getUser[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
            </#if>
			FindDashboardByIdOutput dashboardOutput  = mapper.dashboardEntitiesToFindDashboardByIdOutput(dashboard, dashboardVersion<#if IncludeSharing>, dashboarduser</#if>); 
			_dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>dashboard.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>dashboard.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>, dashboard.getId(), "published")).orElse(null);
			<#if IncludeSharing>
			if(publishedversion == null)
			{
				dashboardOutput.setIsResetable(false);
			}
			else 
				dashboardOutput.setIsResetable(true);
            </#if>
			output.add(dashboardOutput); 

		}
		return output;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public FindDashboardByIdOutput addNewReportsToNewDashboard(AddNewReportToNewDashboardInput input)
	{
		CreateDashboardInput dashboardInput = mapper.addNewReportToNewDashboardInputTocreatDashboardInput(input);
		<#if IncludeSharing>
		dashboardInput.setIsShareable(true);
		</#if>
		CreateDashboardOutput createdDashboard = create(dashboardInput);

		List<FindReportByIdOutput> reportsOutput =new ArrayList<>();
		List<CreateReportOutput> reportList = new ArrayList<>();

		for(CreateReportInput report : input.getReportDetails())
		{
			report.setIsPublished(true);
			<#if (AuthenticationType!="none" && !UserInput??)>
			report.setOwnerId(createdDashboard.getOwnerId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
			report.setOwner[=key?cap_first](createdDashboard.getOwner[=key?cap_first]());
		</#list></#if>
		<#if IncludeSharing>
			report.setIsAssignedByDashboard(false);
			</#if>
			CreateReportOutput createdReport = _reportAppService.create(report);
			if(report.getReportWidth() !=null) {
				createdReport.setReportWidth(report.getReportWidth());
			}
			else
				createdReport.setReportWidth("mediumchart");
			reportList.add(createdReport);
			FindReportByIdOutput output = reportMapper.createReportOutputToFindReportByIdOutput(createdReport<#if IncludeSharing>,null</#if>);
			output.setReportWidth(report.getReportWidth());
			reportsOutput.add(output);
		}

		_reportDashboardAppService.addReportsToDashboardRunningversion(createdDashboard, reportList);
		_reportDashboardAppService.addReportsToDashboardPublishedversion(createdDashboard, reportList);

		FindDashboardByIdOutput dashboardOuputDto = mapper.dashboardOutputToFindDashboardByIdOutput(createdDashboard);
		dashboardOuputDto.setReportDetails(reportsOutput);
		<#if IncludeSharing>
		dashboardOuputDto.setIsResetable(false);
		</#if>
		return dashboardOuputDto;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public FindDashboardByIdOutput addNewReportsToExistingDashboard(AddNewReportToExistingDashboardInput input)
	{
		Dashboardversion dashboardversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>, input.getId(),"running")).orElse(null);
		Dashboard dashboard = _dashboardRepository.findById(input.getId()).orElseThrow(() -> new EntityNotFoundException("Dashboard not found"));

		CreateDashboardOutput createdDashboard = mapper.dashboardAndDashboardversionToCreateDashboardOutput(dashboard, dashboardversion);

		List<FindReportByIdOutput> reportsOutput =new ArrayList<>();
		List<CreateReportOutput> reportList = new ArrayList<>();

		for(CreateReportInput report : input.getReportDetails())
		{
			report.setIsPublished(true);
			<#if (AuthenticationType!="none" && !UserInput??)>
			report.setOwnerId(createdDashboard.getOwnerId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
			report.setOwner[=key?cap_first](createdDashboard.getOwner[=key?cap_first]());
		</#list></#if>
		<#if IncludeSharing>
			report.setIsAssignedByDashboard(false);
			</#if>
			CreateReportOutput createdReport = _reportAppService.create(report);
			if(report.getReportWidth() !=null) {
				createdReport.setReportWidth(report.getReportWidth());
			}
			else
				createdReport.setReportWidth("mediumchart");

			reportList.add(createdReport);
			FindReportByIdOutput output = reportMapper.createReportOutputToFindReportByIdOutput(createdReport<#if IncludeSharing>,null</#if>);
			output.setReportWidth(report.getReportWidth());
			reportsOutput.add(output);
		}

		_reportDashboardAppService.addReportsToDashboardRunningversion(createdDashboard, reportList);
		
		FindDashboardByIdOutput dashboardOuputDto = mapper.dashboardOutputToFindDashboardByIdOutput(createdDashboard);
		dashboardOuputDto.setReportDetails(reportsOutput);
		<#if IncludeSharing>
		dashboardOuputDto.setIsResetable(true);
        
		Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(input.getId(),<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);

		if(dashboarduser !=null)
		{
			dashboarduser.setIsResetted(false);
			_dashboarduserRepository.save(dashboarduser);
		}
		</#if>
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(dashboard.getUser() !=null && dashboard.getUser().getId() == input.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>(dashboard.get[=AuthenticationTable]() !=null && dashboard.get[=AuthenticationTable]().get[=key?cap_first]() == input.getOwner[=key?cap_first]())<#sep> && </#list>) {
		</#if>
			dashboard.setIsPublished(false);
			<#if IncludeSharing>
			dashboard.setIsShareable(true);
			</#if>
			_dashboardRepository.save(dashboard);
		}
		
		return dashboardOuputDto;

	}

	@Transactional(propagation = Propagation.REQUIRED)
	public FindDashboardByIdOutput addExistingReportsToNewDashboard(AddExistingReportToNewDashboardInput input)
	{
		List<FindReportByIdOutput> reportsOutput =new ArrayList<>();
		List<CreateReportOutput> reportList = new ArrayList<>();
		
        <#if IncludeSharing>
		Boolean sharable = true;
		</#if>
		for(ExistingReportInput report : input.getReportDetails())
		{
			Report reportEntity = _reportRepository.findById(report.getId()).orElse(null);
			Reportversion reportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>,report.getId(),"published")).orElse(null);
			if(reportversion == null)
			{
				reportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>,report.getId(),"running")).orElse(null);
			}
            <#if IncludeSharing>
            
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(report.getId(), <#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);

			if(reportuser != null) {
				sharable=false;
			}
			</#if>
			
			CreateReportOutput reportOutput = reportMapper.reportAndReportversionToCreateReportOutput(reportEntity, reportversion);
			if(report.getReportWidth() !=null) {
				reportOutput.setReportWidth(report.getReportWidth());
			}
			else
				reportOutput.setReportWidth("mediumchart");
			reportList.add(reportOutput);

			FindReportByIdOutput output = reportMapper.createReportOutputToFindReportByIdOutput(reportOutput<#if IncludeSharing>, reportuser</#if>);
			output.setReportWidth(reportOutput.getReportWidth());
			reportsOutput.add(output);
		}

		CreateDashboardInput dashboardInput = mapper.addExistingReportToNewDashboardInputTocreatDashboardInput(input);
		<#if IncludeSharing>
		dashboardInput.setIsShareable(sharable);
		</#if>
		CreateDashboardOutput createdDashboard = create(dashboardInput);

		_reportDashboardAppService.addReportsToDashboardRunningversion(createdDashboard, reportList);
		_reportDashboardAppService.addReportsToDashboardPublishedversion(createdDashboard, reportList);

		FindDashboardByIdOutput dashboardOuputDto = mapper.dashboardOutputToFindDashboardByIdOutput(createdDashboard);
		dashboardOuputDto.setReportDetails(reportsOutput);
		<#if IncludeSharing>
		dashboardOuputDto.setIsResetable(false);
		</#if>
		
		return dashboardOuputDto;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public FindDashboardByIdOutput addExistingReportsToExistingDashboard(AddExistingReportToExistingDashboardInput input)
	{		
		Dashboard dashboard = _dashboardRepository.findById(input.getId()).orElse(null);
		Dashboardversion dashboardversion = _dashboardversionRepository.findById(new DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>, dashboard.getId(),"running")).orElse(null);

		CreateDashboardOutput createdDashboard = mapper.dashboardAndDashboardversionToCreateDashboardOutput(dashboard, dashboardversion);
		<#if IncludeSharing>
		Dashboarduser dashboarduser = _dashboarduserRepository.findById(new DashboarduserId(input.getId(), <#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
        Boolean sharable = true;
        </#if>
	
		List<FindReportByIdOutput> reportsOutput =new ArrayList<>();
		List<CreateReportOutput> reportList = new ArrayList<>();
		for(ExistingReportInput report : input.getReportDetails())
		{
			Report reportEntity = _reportRepository.findById(report.getId()).orElse(null);
			Reportversion reportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>,report.getId(),"published")).orElse(null);
			if(reportversion == null)
			{
				reportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>,report.getId(),"running")).orElse(null);
			}
			<#if IncludeSharing>
			
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(report.getId(), <#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getOwner[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);

			if(reportuser !=null ) {
				sharable =false;
			}
            </#if>
            
			CreateReportOutput reportOutput = reportMapper.reportAndReportversionToCreateReportOutput(reportEntity, reportversion);
			if(report.getReportWidth() !=null) {
				reportOutput.setReportWidth(report.getReportWidth());
			}
			else
				reportOutput.setReportWidth("mediumchart");
			reportList.add(reportOutput);

			FindReportByIdOutput output = reportMapper.createReportOutputToFindReportByIdOutput(reportOutput<#if IncludeSharing>, reportuser</#if>);
			output.setReportWidth(reportOutput.getReportWidth());
			reportsOutput.add(output);
		}

		_reportDashboardAppService.addReportsToDashboardRunningversion(createdDashboard, reportList);

		FindDashboardByIdOutput dashboardOuputDto = mapper.dashboardOutputToFindDashboardByIdOutput(createdDashboard);
		dashboardOuputDto.setReportDetails(reportsOutput);
		<#if IncludeSharing>
		dashboardOuputDto.setIsResetable(true);

		if(dashboarduser !=null)
		{
			dashboarduser.setIsResetted(false);
			_dashboarduserRepository.save(dashboarduser);
		}
		</#if>

        <#if (AuthenticationType!="none" && !UserInput??)>
        if(dashboard.getUser() !=null && dashboard.getUser().getId() == input.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>(dashboard.get[=AuthenticationTable]() !=null && dashboard.get[=AuthenticationTable]().get[=key?cap_first]() == input.getOwner[=key?cap_first]())<#sep> && </#list>) {
        </#if>
		
			dashboard.setIsPublished(false);
			<#if IncludeSharing>
			dashboard.setIsShareable(sharable);
			</#if>
			_dashboardRepository.save(dashboard);
			<#if IncludeSharing>
			
			List<Dashboarduser> dashboardusersList = _dashboarduserRepository.findByDashboardId(dashboard.getId());
			for(Dashboarduser du : dashboardusersList)
			{
				du.setOwnerSharingStatus(sharable);
				_dashboarduserRepository.save(du);
			}
			</#if>
		}
		
		return dashboardOuputDto;
	}


	protected BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QDashboard dashboard= QDashboard.dashboard;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(dashboard, map,search.getJoinColumns());
		}
		return null;
	}

	protected void checkProperties(List<String> list) throws MalformedURLException  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("userId") ||
					list.get(i).replace("%20","").trim().equals("description") ||
					list.get(i).replace("%20","").trim().equals("id") ||
					list.get(i).replace("%20","").trim().equals("reportdashboard") ||
					list.get(i).replace("%20","").trim().equals("title") ||
					list.get(i).replace("%20","").trim().equals("user")
					)) 
			{
				throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	protected BooleanBuilder searchKeyValuePair(QDashboard dashboard, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		Iterator<Map.Entry<String, SearchFields>> iterator = map.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, SearchFields> details = iterator.next();

			if(details.getKey().replace("%20","").trim().equals("isPublished")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false"))) {
					builder.and(dashboard.isPublished.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				}	
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false"))) {
					builder.and(dashboard.isPublished.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
				}	
			}
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
        for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("ownerId")) {
				builder.and(dashboard.user.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		<#elseif AuthenticationType!="none" && UserInput??>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#list PrimaryKeys as key,value>
		<#if value?lower_case == "long" || value?lower_case == "double" || value?lower_case == "float" || value?lower_case == "short" || value?lower_case == "boolean">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(dashboard.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parse[=value](joinCol.getValue())));
			}
			<#elseif value?lower_case == "biginteger" || value?lower_case == "bigdecimal">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(dashboard.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(new [=value](joinCol.getValue())));
			}
			<#elseif value?lower_case == "integer">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(dashboard.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parseInt(joinCol.getValue())));
			}
			<#elseif value?lower_case == "string">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(dashboard.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
			}
			<#elseif value?lower_case == "date">
			if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    	builder.and(dashboard.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
			}
			<#elseif value?lower_case == "java.sql.time">
			if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    	builder.and(dashboard.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
			}
			<#elseif value?lower_case == "localdate" || value?lower_case == "localtime" || value?lower_case == "localdatetime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">
			if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    	builder.and(dashboard.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringTo[=value](joinCol.getValue())));
			}
		</#if>
		</#list>
		}
		</#if>
		return builder;
	}


	public Map<String,String> parseReportdashboardJoinColumn(String keysString) {

		Map<String,String> joinColumnMap = new HashMap<String,String>();
		joinColumnMap.put("dashboardId", keysString);
		return joinColumnMap;
	}


}


