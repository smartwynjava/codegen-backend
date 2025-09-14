package [=PackageName].application.report;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
<#if IncludeSharing>
import [=PackageName].application.reportuser.IReportuserAppService;
import [=PackageName].application.reportuser.dto.CreateReportuserInput;
import [=PackageName].application.reportrole.IReportroleAppService;
import [=PackageName].application.reportrole.dto.CreateReportroleInput;
import [=PackageName].domain.dashboarduser.Dashboarduser;
import [=PackageName].domain.dashboarduser.DashboarduserId;
import [=PackageName].domain.reportuser.IReportuserRepository;
import [=PackageName].domain.reportuser.Reportuser;
import [=PackageName].domain.reportuser.ReportuserId;
import [=PackageName].domain.dashboarduser.IDashboarduserRepository;
import [=PackageName].domain.reportrole.IReportroleRepository;
import [=PackageName].domain.reportrole.Reportrole;
import [=PackageName].domain.reportrole.ReportroleId;
import [=EntityPackage].domain.core.authorization.role.Role;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]role;
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepositoryExtended;
</#if>
import [=PackageName].application.reportversion.IReportversionAppService;
import [=PackageName].application.reportversion.IReportversionMapper;
import [=PackageName].application.reportversion.dto.CreateReportversionInput;
import [=PackageName].application.reportversion.dto.CreateReportversionOutput;
import [=PackageName].application.reportversion.dto.UpdateReportversionInput;
import [=PackageName].application.reportversion.dto.UpdateReportversionOutput;
import [=PackageName].application.report.dto.*;
import [=PackageName].domain.report.IReportRepository;
import [=PackageName].domain.reportversion.IReportversionRepository;
import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;
import [=PackageName].domain.dashboardversionreport.DashboardversionreportId;
import [=PackageName].domain.report.QReport;
import [=PackageName].domain.report.Report;
import [=PackageName].domain.reportversion.Reportversion;
import [=PackageName].domain.reportversion.ReportversionId;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]RepositoryExtended;
import [=PackageName].domain.dashboardversionreport.IDashboardversionreportRepository;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=CommonModulePackage].search.*;
import [=CommonModulePackage].logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import java.net.MalformedURLException;
import javax.persistence.EntityNotFoundException;
import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service("reportAppService")
public class ReportAppService implements IReportAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	@Qualifier("reportRepository")
	protected IReportRepository _reportRepository;

	<#if IncludeSharing>
	@Autowired
	@Qualifier("reportuserRepository")
	protected IReportuserRepository _reportuserRepository;

	@Autowired
	@Qualifier("dashboarduserRepository")
	protected IDashboarduserRepository _dashboarduserRepository;
	
	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]roleRepositoryExtended")
	protected I[=AuthenticationTable]roleRepositoryExtended _[=AuthenticationTable?uncap_first]roleRepository;

	@Autowired
	@Qualifier("reportuserAppService")
	protected IReportuserAppService _reportuserAppservice;

	@Autowired
	@Qualifier("reportroleAppService")
	protected IReportroleAppService _reportroleAppservice;

	@Autowired
	@Qualifier("reportroleRepository")
	protected IReportroleRepository _reportroleRepository;
	
	</#if>
	@Autowired
	@Qualifier("reportversionRepository")
	protected IReportversionRepository _reportversionRepository;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]RepositoryExtended")
	protected I[=AuthenticationTable]RepositoryExtended _[=AuthenticationTable?uncap_first]Repository;

	@Autowired
	@Qualifier("dashboardversionreportRepository")
	protected IDashboardversionreportRepository _reportDashboardRepository;

	@Autowired
	@Qualifier("reportversionAppService")
	protected IReportversionAppService _reportversionAppservice;

	@Autowired
	@Qualifier("IReportMapperImpl")
	protected IReportMapper mapper;

	@Autowired
	@Qualifier("IReportversionMapperImpl")
	protected IReportversionMapper reportversionMapper;

	@Autowired
	protected LoggingHelper logHelper;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateReportOutput create(CreateReportInput input) {

		Report report = mapper.createReportInputToReport(input);
		if(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getOwner[=key?cap_first]()!=null && <#else>input.getOwner[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getOwner[=key?cap_first](),<#else>input.getOwner[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElse(null);
	        
			if(found[=AuthenticationTable]!=null) {
				found[=AuthenticationTable].addReports(report);
				<#--report.set[=AuthenticationTable](found[=AuthenticationTable]);-->
			}
		}

		Report createdReport = _reportRepository.save(report);
		CreateReportversionInput reportversion = mapper.createReportInputToCreateReportversionInput(input);
		reportversion.setReportId(createdReport.getId());

		CreateReportversionOutput reportversionOutput = _reportversionAppservice.create(reportversion);
		return mapper.reportAndCreateReportversionOutputToCreateReportOutput(createdReport, reportversionOutput);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateReportOutput update(Long reportId, UpdateReportInput input) {

		ReportversionId reportversionId = new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getUser[=key?cap_first]()<#sep>,</#list></#if>, reportId, "running");

		Reportversion rv = _reportversionRepository.findById(reportversionId).orElseThrow(() -> new EntityNotFoundException("Report version not found"));
		UpdateReportversionInput reportversion = mapper.updateReportInputToUpdateReportversionInput(input);
		reportversion.setReportId(rv.getReport().getId());
		reportversion.setReportVersion(rv.getReportVersion());
        reportversion.setVersiono(rv.getVersiono());
        reportversion.setIsRefreshed(false);
        
		UpdateReportversionOutput reportversionOutput =  _reportversionAppservice.update(reportversionId, reportversion);
		
		<#if IncludeSharing>
		Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>input.getUser[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
		if(reportuser !=null)
		{
			reportuser.setIsResetted(false);
			_reportuserRepository.save(reportuser);
		}
		
		</#if>
		Report foundReport = _reportRepository.findById(reportId).orElseThrow(() -> new EntityNotFoundException("Reportnot found"));
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(foundReport.getUser() !=null && foundReport.getUser().getId() == input.getUserId())
		<#elseif AuthenticationType!="none" && UserInput??>
		if(foundReport.get[=AuthenticationTable]() !=null && <#list PrimaryKeys as key,value>foundReport.get[=AuthenticationTable]().get[=key?cap_first]() == input.getUser[=key?cap_first]() <#sep>&& </#list>)
		</#if>
		{
			foundReport.setIsPublished(false);
			foundReport = _reportRepository.save(foundReport);
		}

		return mapper.reportAndUpdateReportversionOutputToUpdateReportOutput(foundReport,reportversionOutput);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>) {

		Report existing = _reportRepository.findById(reportId).orElseThrow(() -> new EntityNotFoundException("Report not found"));
		<#if IncludeSharing>
		_reportversionAppservice.delete(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running"));
		_reportversionAppservice.delete(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published"));
        
		List<Reportuser> reportUserList = _reportuserRepository.findByReportId(existing.getId());
		for(Reportuser reportuser : reportUserList)
		{
			reportuser.setOwnerSharingStatus(false);
			_reportuserRepository.save(reportuser);
		}
		
		existing.set[=AuthenticationTable](null);
		existing.setIsPublished(true);
		_reportRepository.save(existing);
		
		<#else>
		
		List<Dashboardversionreport> dvrList = _reportDashboardRepository.findByReportId(reportId);
	     
		for(Dashboardversionreport dvr : dvrList) {
			dvr.getDashboardversionEntity().removeDashboardversionreport(dvr);
			dvr.getReport().removeDashboardversionreport(dvr);
			_reportDashboardRepository.delete(dvr);
		}
		
		existing.removeReportversion(_reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).get());
		existing.removeReportversion(_reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).get());
		
		_reportversionAppservice.delete(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running"));
		_reportversionAppservice.delete(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published"));
        
		_reportRepository.delete(existing);
		</#if>
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindReportByIdOutput findById(Long reportId) {

		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		if (foundReport == null)  
			return null ; 

		Reportversion reportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>foundReport.get[=AuthenticationTable]().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>foundReport.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>, foundReport.getId(), "running")).orElse(null);

		FindReportByIdOutput output=mapper.reportToFindReportByIdOutput(foundReport,reportversion); 
		return output;
	}
	
	<#if IncludeSharing>
	//User
	// ReST API Call - GET /report/1/user
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Get[=AuthenticationTable]Output get[=AuthenticationTable](Long reportId) {

		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		if (foundReport == null) {
			logHelper.getLogger().error("There does not exist a report with a id=%s", reportId);
			return null;
		}
		
		[=AuthenticationTable] re = foundReport.get[=AuthenticationTable?cap_first]();
		return mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output(re, foundReport);
	}

	// ReST API Call - GET /report/1/user
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<Get[=AuthenticationTable]Output> get[=AuthenticationTable]sAssociatedWithReport(Long reportId, String search, Pageable pageable) {

		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		Page<[=AuthenticationTable]> found[=AuthenticationTable] = _reportuserRepository.getReportusersList(reportId,search,pageable);
		List<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]List = found[=AuthenticationTable].getContent();
		Iterator<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]Iterator = [=AuthenticationTable?uncap_first]List.iterator();
		List<Get[=AuthenticationTable]Output> [=AuthenticationTable?uncap_first]sList = new ArrayList<>();

		while([=AuthenticationTable?uncap_first]Iterator.hasNext()) {
			[=AuthenticationTable] [=AuthenticationTable?uncap_first] = [=AuthenticationTable?uncap_first]Iterator.next();
			Get[=AuthenticationTable]Output output = mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable?uncap_first], foundReport);
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
			if(reportuser != null)
			{
				output.setEditable(reportuser.getEditable());
			}
			[=AuthenticationTable?uncap_first]sList.add(output);
		}

		return [=AuthenticationTable?uncap_first]sList;
	}

	// ReST API Call - GET /report/1/user
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<Get[=AuthenticationTable]Output> getAvailable[=AuthenticationTable]s(Long reportId, String search, Pageable pageable) {

		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		Page<[=AuthenticationTable]> found[=AuthenticationTable] = _reportuserRepository.getAvailableReportusersList(reportId,search,pageable);
		List<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]List = found[=AuthenticationTable].getContent();
		Iterator<[=AuthenticationTable]> [=AuthenticationTable?uncap_first]Iterator = [=AuthenticationTable?uncap_first]List.iterator();
		List<Get[=AuthenticationTable]Output> [=AuthenticationTable?uncap_first]sList = new ArrayList<>();

		while ([=AuthenticationTable?uncap_first]Iterator.hasNext()) {
			[=AuthenticationTable] [=AuthenticationTable?uncap_first] = [=AuthenticationTable?uncap_first]Iterator.next();
			Get[=AuthenticationTable]Output output = mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output([=AuthenticationTable?uncap_first], foundReport);
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
			if(reportuser != null)
			{
				output.setEditable(reportuser.getEditable());
			}
			[=AuthenticationTable?uncap_first]sList.add(output);
		}

		return [=AuthenticationTable?uncap_first]sList;
	}

	//Role
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<GetRoleOutput> getRolesAssociatedWithReport(Long reportId, String search, Pageable pageable) {

		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		Page<Role> foundRole = _reportroleRepository.getReportrolesList(reportId,search,pageable);
		List<Role> roleList = foundRole.getContent();
		Iterator<Role> roleIterator = roleList.iterator();
		List<GetRoleOutput> rolesList = new ArrayList<>();

		while (roleIterator.hasNext()) {
			Role role = roleIterator.next();
			Reportrole reportrole = _reportroleRepository.findById(new ReportroleId(reportId, role.getId())).orElse(null);
			GetRoleOutput output = mapper.roleToGetRoleOutput(role, foundReport);
			if(reportrole != null)
			{
				output.setEditable(reportrole.getEditable());
			}
			rolesList.add(output);
		}

		return rolesList;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<GetRoleOutput> getAvailableRoles(Long reportId, String search, Pageable pageable) {

		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		Page<Role> foundRole = _reportroleRepository.getAvailableReportrolesList(reportId,search,pageable);
		List<Role> roleList = foundRole.getContent();
		Iterator<Role> roleIterator = roleList.iterator();
		List<GetRoleOutput> rolesList = new ArrayList<>();

		while (roleIterator.hasNext()) {
			Role role = roleIterator.next();
			GetRoleOutput output = mapper.roleToGetRoleOutput(role, foundReport);
			rolesList.add(output);
		}

		return rolesList;
	}
	
    </#if>
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindReportByIdOutput findByReportIdAnd[=AuthenticationTable]Id(Long reportId,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, String version) {

		Report foundReport = _reportRepository.findByReportIdAnd[=AuthenticationTable]Id(reportId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);
		<#if IncludeSharing>
		Reportuser reportuser =  _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		</#if>
		if (foundReport == null<#if IncludeSharing> && reportuser == null</#if>)  {
			return null;
		}

		Reportversion reportVersion, publishedversion;
		publishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).orElse(null);
    
		if(StringUtils.isNotBlank(version) && version.equalsIgnoreCase("published")) {
			reportVersion = publishedversion;
		} else {
			reportVersion =_reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).orElse(null);
		}
		FindReportByIdOutput output  = mapper.reportEntitiesToFindReportByIdOutput(foundReport, reportVersion<#if IncludeSharing>, reportuser</#if>); 
		
		<#if IncludeSharing>
		if(reportuser != null){
			output.setSharedWithMe(true);
		}

		List<Reportuser> reportuserList = _reportuserRepository.findByReportId(reportId);
		if(reportuserList !=null && !reportuserList.isEmpty()) {
			output.setSharedWithOthers(true);
		}
		if(publishedversion == null)
		{
			output.setIsResetable(false);
		}
		else{
			output.setIsResetable(true);
		}	
		</#if>
		return output;
	}

	<#if IncludeSharing>
	@Transactional(propagation = Propagation.REQUIRED)
	public ReportDetailsOutput updateRecipientSharingStatus (<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId, Boolean status) {

		Reportuser foundReportuser = _reportuserRepository.findById(new ReportuserId(reportId,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		if(foundReportuser ==null)
			return null;
		foundReportuser.setRecipientSharingStatus(status);
		foundReportuser = _reportuserRepository.save(foundReportuser);

		Reportversion foundReportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).orElse(null);
		Report foundReport = _reportRepository.findById(reportId).orElse(null);

		return mapper.reportEntitiesToReportDetailsOutput(foundReport,foundReportversion,foundReportuser);

	}
	</#if>
	@Transactional(propagation = Propagation.REQUIRED)
	public ReportDetailsOutput publishReport(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId) {

		Report foundReport = _reportRepository.findById(reportId).orElseThrow(() -> new EntityNotFoundException("Report not found"));
		<#if IncludeSharing>
		List<Reportuser> reportuserList = _reportuserRepository.findByReportId(reportId);
		for(Reportuser reportuser: reportuserList)
		{
			reportuser.setIsRefreshed(false);
			_reportuserRepository.save(reportuser);
		}
		</#if>
		
		foundReport.setIsPublished(true);
		foundReport = _reportRepository.save(foundReport);
		Reportversion foundReportversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).orElseThrow(() -> new EntityNotFoundException("Report version not found"));
		Reportversion foundPublishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).orElse(null);
		Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(foundReportversion,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "published");
		
		publishedVersion.setVersiono(foundPublishedversion != null ? foundPublishedversion.getVersiono() : 0L);
			
		_reportversionRepository.save(publishedVersion);
		<#if !IncludeSharing>
        foundReportversion.setIsRefreshed(true);
		_reportversionRepository.save(foundReportversion);
		</#if>
		
		return mapper.reportEntitiesToReportDetailsOutput(foundReport,foundReportversion<#if IncludeSharing>,null</#if>);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public ReportDetailsOutput refreshReport(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId) {
		<#if IncludeSharing>
		Reportuser foundReportuser = _reportuserRepository.findById(new ReportuserId(reportId,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		</#if>
		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		
		<#if IncludeSharing>
		if(foundReportuser !=null && foundReportuser.getOwnerSharingStatus()) {

			Reportversion ownerPublishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>foundReport.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>foundReport.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>, reportId, "published")).orElse(null);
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
		
			Reportversion publishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).orElse(null);
			Reportversion updatedVersion;
			if(publishedversion == null ) {
				updatedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedversion, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "published"); 

			}
			else
			{
				updatedVersion = reportversionMapper.reportversionToReportversion(publishedversion,<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "running"); 
			}

			updatedVersion.set[=AuthenticationTable](found[=AuthenticationTable]);
			_reportversionRepository.save(updatedVersion);
			foundReportuser.setIsRefreshed(true);
			foundReportuser.setIsResetted(false);
			foundReportuser = _reportuserRepository.save(foundReportuser);

			Reportversion runningversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).orElse(null);
			ReportDetailsOutput output = mapper.reportEntitiesToReportDetailsOutput(foundReport,runningversion,foundReportuser);
			output.setSharedWithMe(true);
			
			return output;
		}
		
		else
		</#if> 
		if(foundReport !=null && <#if (AuthenticationType!="none" && !UserInput??)> foundReport.getUser() !=null && foundReport.getUser().getId() == userId<#elseif AuthenticationType!="none" && UserInput??>foundReport.get[=AuthenticationTable?cap_first]() !=null && <#list PrimaryKeys as key,value>foundReport.get[=AuthenticationTable?cap_first]().get[=key?cap_first]() == user[=key?cap_first]<#sep> && </#list></#if>) {
			
			Reportversion ownerPublishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).orElse(null);
			Reportversion ownerRunningversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).orElseThrow(() -> new EntityNotFoundException("Report version not found"));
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
			Reportversion updatedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedversion, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, "running"); 
			updatedVersion.set[=AuthenticationTable](found[=AuthenticationTable]);
			updatedVersion.setVersiono(ownerRunningversion.getVersiono());
			updatedVersion.setIsRefreshed(true);
			_reportversionRepository.save(updatedVersion);
			
			Reportversion runningversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list></#if>, reportId, "running")).orElse(null);
			ReportDetailsOutput output = mapper.reportEntitiesToReportDetailsOutput(foundReport,runningversion<#if IncludeSharing>,foundReportuser</#if>);
			<#if IncludeSharing>
			output.setSharedWithMe(false);
			</#if>
			return output;
			
		}
		
		return null;
	}
	
	<#if IncludeSharing>
	@Transactional(propagation = Propagation.REQUIRED)
	public ReportDetailsOutput changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>Long ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] owner[=key?cap_first]<#sep>,</#list></#if>, Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] newOwner[=key?cap_first]<#sep>,</#list></#if>) {

		Report foundReport = _reportRepository.findById(reportId).orElse(null);
		<#if (AuthenticationType!="none" && !UserInput??)>
	    [=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(newOwnerId).orElse(null);
            
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		    [=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>, </#list>)).orElse(null);
		<#else>
		<#list PrimaryKeys as key,value>
		    [=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>newOwner[=key?cap_first] <#sep>,</#list>).orElse(null);
		</#list>
		</#if>
		</#if>
		
		Reportversion reportRunningversion;
		<#if IncludeSharing>
		Reportuser ru = _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> newOwner[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		if(ru != null) {

			reportRunningversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).orElse(null);
			Reportversion reportPublishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).orElse(null);
			if(reportPublishedversion == null) {
				reportPublishedversion = reportversionMapper.reportversionToReportversion(reportRunningversion,<#if (AuthenticationType!="none" && !UserInput??)>newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>newOwner[=key?cap_first]<#sep>,</#list></#if>, "published");
				reportPublishedversion.set[=AuthenticationTable](found[=AuthenticationTable]);
				_reportversionRepository.save(reportPublishedversion);
			}

			_reportuserRepository.delete(ru);
		}
		else
		{
		</#if>
			Reportversion foundOwnerReportRunningversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, reportId, "running")).orElse(null);
			Reportversion foundOwnerReportPublishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).orElse(null);
			reportRunningversion = reportversionMapper.reportversionToReportversion(foundOwnerReportRunningversion, <#if (AuthenticationType!="none" && !UserInput??)>foundUser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> found[=AuthenticationTable].get[=key?cap_first]()<#sep>,</#list></#if>, "running");
			reportRunningversion.set[=AuthenticationTable](found[=AuthenticationTable]);
			_reportversionRepository.save(reportRunningversion);

			Reportversion reportPublishedversion = reportversionMapper.reportversionToReportversion(foundOwnerReportPublishedversion, <#if (AuthenticationType!="none" && !UserInput??)>foundUser.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>found[=AuthenticationTable].get[=key?cap_first]()<#sep>,</#list></#if>, "published");

			reportPublishedversion.set[=AuthenticationTable](found[=AuthenticationTable]);
			_reportversionRepository.save(reportPublishedversion);			
		<#if IncludeSharing>
		}
		</#if>
		
		_reportversionAppservice.delete(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, reportId, "running"));
		_reportversionAppservice.delete(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> owner[=key?cap_first]<#sep>,</#list></#if>, reportId, "published"));

		List<Dashboardversionreport> dvrRunningversionsList = _reportDashboardRepository.findByReportIdAnd[=AuthenticationTable]IdAndVersion(reportId,<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> owner[=key?cap_first]<#sep>,</#list></#if>, "running");

		for(Dashboardversionreport dvr : dvrRunningversionsList)
		{
			<#if IncludeSharing>
			List<Dashboardversionreport> sharedDashboardReportList = _reportDashboardRepository.findByIdIf[=AuthenticationTable]IdNotSame(dvr.getDashboardId(), reportId,<#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> owner[=key?cap_first]<#sep>,</#list></#if>, "running");
			for(Dashboardversionreport shared : sharedDashboardReportList)
			{
				Dashboarduser du = _dashboarduserRepository.findById(new DashboarduserId(shared.getDashboardId(), <#if (AuthenticationType!="none" && !UserInput??)>shared.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>shared.getUser[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
				if(du !=null) {
					du.setIsRefreshed(false);
					_dashboarduserRepository.save(du);
				}
			}
			</#if>
			Dashboardversionreport ownerPublishedDashboardReport = _reportDashboardRepository.findById(new DashboardversionreportId(dvr.getDashboardId(), <#if (AuthenticationType!="none" && !UserInput??)>ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>owner[=key?cap_first]<#sep>,</#list></#if>, "published", reportId)).orElse(null);

			_reportDashboardRepository.delete(dvr);
			if(ownerPublishedDashboardReport !=null)
				_reportDashboardRepository.delete(ownerPublishedDashboardReport);
		}

		foundReport.set[=AuthenticationTable](found[=AuthenticationTable]);
		_reportRepository.save(foundReport);

		return mapper.reportEntitiesToReportDetailsOutput(foundReport,reportRunningversion<#if IncludeSharing>,null</#if>);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public ReportDetailsOutput resetReport(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId) {

		Reportuser foundReportuser = _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>)).orElse(null);
		Report foundReport = _reportRepository.findById(reportId).orElse(null);


		Reportversion publishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, reportId, "published")).orElse(null);
		if(publishedversion !=null)
		{
			Reportversion runningversion = reportversionMapper.reportversionToReportversion(publishedversion, <#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, "running");
			
			runningversion=_reportversionRepository.save(runningversion);
			if(foundReportuser !=null && !foundReportuser.getEditable()) {
				_reportversionRepository.delete(publishedversion);
			}

			foundReportuser.setIsResetted(true);
			foundReportuser = _reportuserRepository.save(foundReportuser);

			ReportDetailsOutput output = mapper.reportEntitiesToReportDetailsOutput(foundReport,runningversion,foundReportuser);
			output.setSharedWithMe(true);
			
			return output;
		}

		return null;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public ReportDetailsOutput editReportAccess(Long reportId, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList) {

		Report report = _reportRepository.findById(reportId).orElse(null);
		Reportversion ownerPublishedVersion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>report.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> report.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>, report.getId(), "published")).orElse(null);
		if(ownerPublishedVersion==null)
		{
			return null;
		}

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
			Reportrole reportRole= _reportroleRepository.findById(new ReportroleId(reportId, roleInput.getId())).orElse(null);
			if(reportRole !=null && roleInput.getEditable() != null)
			{
				reportRole.setEditable(roleInput.getEditable());
				reportRole.setOwnerSharingStatus(true);
				_reportroleRepository.save(reportRole);
			}
			else if(reportRole !=null && roleInput.getEditable() == null)
			{
				reportRole.setOwnerSharingStatus(false);
				_reportroleRepository.save(reportRole);
			}

			List<[=AuthenticationTable]role> userroleList = _[=AuthenticationTable?uncap_first]roleRepository.findByRoleId(roleInput.getId());
			for([=AuthenticationTable]role userrole : userroleList)
			{
			    <#if (AuthenticationType!="none" && !UserInput??)>
			    if(!userrole.getUserId().equals(report.getUser().getId())) {
			    <#elseif AuthenticationType!="none" && UserInput??>
			    if(<#list PrimaryKeys as key,value>!userrole.get[=AuthenticationTable][=key?cap_first]().equals(report.get[=AuthenticationTable]().get[=key?cap_first]())<#sep> && </#list> ) {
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
				Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>userrole.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>userrole.get[=AuthenticationTable][=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);

					if(reportuser !=null && reportuser.getIsAssignedByRole())
					{
						if(reportuser !=null && roleInput.getEditable() !=null) {
							shareReportWithUser(reportuser,ownerPublishedVersion, roleInput.getEditable());
							reportuser.setEditable(roleInput.getEditable());
							reportuser.setIsAssignedByRole(true);
							 _reportuserRepository.save(reportuser);

						}
						else if (roleInput.getEditable() == null && reportuser !=null) {

							reportuser.setOwnerSharingStatus(false);
							 _reportuserRepository.save(reportuser);

						}
					}
				}
			}


		}

		for(ShareReportInputByUser userInput : usersList)
		{
			<#if (AuthenticationType!="none" && !UserInput??)>
			if(!userInput.getId().equals(report.getUser().getId()) && !usersWithSharedReportsByRole.contains(userInput.getId())) {
			<#elseif AuthenticationType!="none" && UserInput??>
			<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
			if(<#list PrimaryKeys as key,value>!userInput.get[=key?cap_first]().equals(report.get[=AuthenticationTable?cap_first]().get[=key?cap_first]())<#sep> && </#list> && !usersWithSharedReportsByRole.contains(new [=IdClass](<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>, </#list>))) {
			<#else>
			<#list PrimaryKeys as key,value>
			if(!userInput.get[=key?cap_first]().equals(report.get[=AuthenticationTable?cap_first]().get[=key?cap_first]()) && !usersWithSharedReportsByRole.contains(userInput.get[=key?cap_first]())) {
			</#list>
			</#if>
			</#if>
			
			<#if (AuthenticationType!="none" && !UserInput??)>
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId, userInput.getId())).orElse(null);
			<#elseif AuthenticationType!="none" && UserInput??>
			Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId, <#list PrimaryKeys as key,value>userInput.get[=key?cap_first]() <#sep>, </#list>)).orElse(null);
			</#if>
			if(reportuser !=null && !reportuser.getIsAssignedByRole())
				{
					if(reportuser !=null && userInput.getEditable() !=null) {
						shareReportWithUser(reportuser,ownerPublishedVersion, userInput.getEditable());
						reportuser.setEditable(userInput.getEditable());
						reportuser.setIsAssignedByRole(false);
						 _reportuserRepository.save(reportuser);

					}
					else if(userInput.getEditable() == null && reportuser !=null) {

						reportuser.setOwnerSharingStatus(false);
						 _reportuserRepository.save(reportuser);
					}
				}
			}

		}

		ReportDetailsOutput reportDetails = mapper.reportEntitiesToReportDetailsOutput(report, ownerPublishedVersion, null);
		return reportDetails;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public ReportDetailsOutput shareReport(Long reportId, Boolean isAssignedByDashboard, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList) {
		Report report = _reportRepository.findById(reportId).orElse(null);
		Reportversion ownerPublishedVersion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>report.get[=AuthenticationTable]().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>report.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>, report.getId(), "published")).orElse(null);

		if(ownerPublishedVersion==null)
		{
			return null;
		}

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
			Reportrole reportrole = _reportroleRepository.findById(new ReportroleId(reportId, roleInput.getId())).orElse(null);
			if(reportrole == null) {
			CreateReportroleInput reportRoleInput = new CreateReportroleInput();
			reportRoleInput.setRoleId(roleInput.getId());
			reportRoleInput.setReportId(reportId);
			reportRoleInput.setEditable(roleInput.getEditable());
			reportRoleInput.setOwnerSharingStatus(true);
			_reportroleAppservice.create(reportRoleInput);
			}
			else if (reportrole !=null && !reportrole.getOwnerSharingStatus())
			{
				reportrole.setOwnerSharingStatus(true);
				reportrole.setEditable(roleInput.getEditable());
				_reportroleRepository.save(reportrole);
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
				Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId,<#if (AuthenticationType!="none" && !UserInput??)> userrole.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> userrole.get[=AuthenticationTable][=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
				
				if(reportuser !=null ) {
				<#if (AuthenticationType!="none" && !UserInput??)>
				if(!report.getUser().getId().equals( reportuser.getUser().getId()) ) {
				<#elseif AuthenticationType!="none" && UserInput??>
				if(<#list PrimaryKeys as key,value>!report.get[=AuthenticationTable]().get[=key?cap_first]().equals(reportuser.get[=AuthenticationTable]().get[=key?cap_first]()) <#sep> && </#list>) {
				</#if>
					shareReportWithUser(reportuser,ownerPublishedVersion, roleInput.getEditable());
					reportuser.setEditable(roleInput.getEditable());
					reportuser.setIsAssignedByRole(true);
					reportuser = _reportuserRepository.save(reportuser);
					}

				}
				else {
					createReportuserAndReportVersion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>userrole.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> userrole.get[=AuthenticationTable][=key?cap_first]()<#sep>,</#list></#if>, roleInput.getEditable(),true, isAssignedByDashboard);
				}
			}

		}

		for(ShareReportInputByUser userInput : usersList)
		{
		        <#if (AuthenticationType!="none" && !UserInput??)>
				if(!usersWithSharedReportsByRole.contains(userInput.getId())) {
				<#elseif AuthenticationType!="none" && UserInput??>
				if(<#list PrimaryKeys as key,value>!usersWithSharedReportsByRole.contains(userInput.get[=key?cap_first]())<#sep> &&</#list>) {
				</#if>

				Reportuser reportuser = _reportuserRepository.findById(new ReportuserId(reportId, <#if (AuthenticationType!="none" && !UserInput??)>userInput.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> userInput.get[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);

				if(reportuser !=null ) {
				<#if (AuthenticationType!="none" && !UserInput??)>
				if(!report.getUser().getId().equals(userInput.getId())) {
				<#elseif AuthenticationType!="none" && UserInput??>
				if(<#list PrimaryKeys as key,value>!report.get[=AuthenticationTable]().get[=key?cap_first]().equals(userInput.get[=key?cap_first]())<#sep> &&</#list>) {
				</#if>
					
					shareReportWithUser(reportuser,ownerPublishedVersion, userInput.getEditable());
					reportuser.setEditable(userInput.getEditable());
					reportuser.setIsAssignedByRole(false);
					reportuser = _reportuserRepository.save(reportuser);
					}
				}

				else {
					createReportuserAndReportVersion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>userInput.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> userInput.get[=key?cap_first]()<#sep>,</#list></#if>,userInput.getEditable(),false,isAssignedByDashboard);
				}
			}
		}

		ReportDetailsOutput reportDetails = mapper.reportEntitiesToReportDetailsOutput(report, ownerPublishedVersion, null);
		reportDetails.setSharedWithOthers(true);
		return reportDetails;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void createReportuserAndReportVersion(Reportversion ownerReportversion,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>,</#list></#if>, Boolean editable, Boolean isAssigByRole, Boolean isAssignedByDashboard)
	{
		CreateReportuserInput createReportuserInput = new CreateReportuserInput();
		createReportuserInput.setReportId(ownerReportversion.getReportId());
		<#if (AuthenticationType!="none" && !UserInput??)>
		createReportuserInput.setUserId(userId);
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		createReportuserInput.setUser[=key?cap_first](user[=key?cap_first]);
		</#list>
		</#if>
		createReportuserInput.setEditable(editable);
		createReportuserInput.setIsAssignedByRole(isAssigByRole);
		createReportuserInput.setIsResetted(true);
		createReportuserInput.setIsRefreshed(true);
		createReportuserInput.setOwnerSharingStatus(true);
		createReportuserInput.setRecipientSharingStatus(true);
		_reportuserAppservice.create(createReportuserInput);

		<#if (AuthenticationType!="none" && !UserInput??)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(userId).orElse(null);
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>, </#list>)).orElse(null);
		<#else>
		<#list PrimaryKeys as key,value>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>user[=key?cap_first] <#sep>,</#list>).orElse(null);
		</#list>
		</#if>
		</#if>
		
		if(editable) {
			Reportversion publishedreportversion = reportversionMapper.reportversionToReportversion(ownerReportversion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
			publishedreportversion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
			publishedreportversion.setIsAssignedByDashboard(isAssignedByDashboard);
			_reportversionRepository.save(publishedreportversion);
			Reportversion runningreportversion = reportversionMapper.reportversionToReportversion(ownerReportversion,<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 
			runningreportversion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
			runningreportversion.setIsAssignedByDashboard(isAssignedByDashboard);
			_reportversionRepository.save(runningreportversion);
		}
		else {
			Reportversion runningreportversion = reportversionMapper.reportversionToReportversion(ownerReportversion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 
			runningreportversion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
			runningreportversion.setIsAssignedByDashboard(isAssignedByDashboard);
			_reportversionRepository.save(runningreportversion);
		}
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void shareReportWithUser(Reportuser reportuser, Reportversion ownerPublishedVersion, Boolean editable)
	{

<#if (AuthenticationType!="none" && !UserInput??)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(reportuser.getUserId()).orElse(null);
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(new [=IdClass](<#list PrimaryKeys as key,value>reportuser.getUser[=key?cap_first]()<#sep>, </#list>)).orElse(null);
		<#else>
		<#list PrimaryKeys as key,value>
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]Repository.findById(<#list PrimaryKeys as key,value>reportuser.getUser[=key?cap_first]()<#sep>,</#list>).orElse(null);
		</#list>
		</#if>
		</#if>
		Reportversion reportPublishedVersion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>,reportuser.getReportId(),"published")).orElse(null);
        Reportversion reportRunningVersion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>,reportuser.getReportId(),"running")).orElse(null);
		
        if(reportuser.getEditable() && !editable) {
			
            if(reportuser.getOwnerSharingStatus()) {
			if(reportuser.getIsResetted()) {
				if (reportPublishedVersion != null) {
					_reportversionRepository.delete(reportPublishedVersion);	
				}

				Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 
				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_reportversionRepository.save(publishedVersion);
			}
			else if(!reportuser.getIsResetted()) {
				Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_reportversionRepository.save(publishedVersion);
			}
            }
            else
            {
            	if(reportuser.getIsResetted()) {
    				if (reportPublishedVersion != null) {
    					_reportversionRepository.delete(reportPublishedVersion);	
    				}
            	}
            }

		} else if(!reportuser.getEditable() && !editable) {
			if(reportuser.getOwnerSharingStatus()) {
			if(reportPublishedVersion !=null && !reportuser.getIsResetted()) {
				Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_reportversionRepository.save(publishedVersion);
			}
			else if(reportuser.getIsResetted()) {
				if (reportPublishedVersion != null) {
					_reportversionRepository.delete(reportPublishedVersion);	
				}
				Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"); 

				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_reportversionRepository.save(publishedVersion);
			}
			}


		} else if(reportuser.getEditable() && editable) {
			if(reportuser.getOwnerSharingStatus()) {
			Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedVersion, <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 

			publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
			_reportversionRepository.save(publishedVersion);
			}

		} else if(!reportuser.getEditable() && editable) {

			if(reportuser.getOwnerSharingStatus()) {
			if(reportPublishedVersion !=null && !reportuser.getIsResetted()) {
				Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 

				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_reportversionRepository.save(publishedVersion);
			}
			else if(reportuser.getIsResetted()) {
				if (reportPublishedVersion != null) {
					_reportversionRepository.delete(reportPublishedVersion);	
				}
				
				Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(ownerPublishedVersion,<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_reportversionRepository.save(publishedVersion);
			}
			}
			else
			{
				Reportversion publishedVersion = reportversionMapper.reportversionToReportversion(reportRunningVersion,<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"); 
				publishedVersion.set[=AuthenticationTable]([=AuthenticationTable?uncap_first]);
				_reportversionRepository.save(publishedVersion);
			}

		}
        
        if(!reportuser.getOwnerSharingStatus()) {
        	reportuser.setOwnerSharingStatus(true);
        	reportuser.setIsRefreshed(false);
        	_reportuserRepository.save(reportuser);	
        }
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<ReportDetailsOutput> getSharedReports(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable)
	{ 
		Page<ReportDetailsOutput> foundReport = _reportRepository.getSharedReportsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, search, pageable) ;
		List<ReportDetailsOutput> reportList = foundReport.getContent();

		return reportList ;
	}
	
    </#if>
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<ReportDetailsOutput> getReports(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable)
	{ 
		Page<ReportDetailsOutput> foundReport = _reportRepository.getAllReportsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>, search, pageable) ;
		List<ReportDetailsOutput> reportList = foundReport.getContent();

		return reportList ;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindReportByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Report> foundReport = _reportRepository.findAll(search(search), pageable);
		List<Report> reportList = foundReport.getContent();
		Iterator<Report> reportIterator = reportList.iterator(); 
		List<FindReportByIdOutput> output = new ArrayList<>();

		while (reportIterator.hasNext()) {
			Report report = reportIterator.next();
			Reportversion reportVersion =_reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>report.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>report.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>,report.getId(), "running")).orElse(null);
			<#if IncludeSharing>
			Reportuser reportuser =  _reportuserRepository.findById(new ReportuserId(report.getId(),<#if (AuthenticationType!="none" && !UserInput??)>reportVersion.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>reportVersion.getUser[=key?cap_first]()<#sep>,</#list></#if>)).orElse(null);
			</#if>
			FindReportByIdOutput reportOutput  = mapper.reportEntitiesToFindReportByIdOutput(report, reportVersion<#if IncludeSharing>, reportuser</#if>); 
			<#if IncludeSharing>
			Reportversion publishedversion = _reportversionRepository.findById(new ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>report.getUser().getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>report.get[=AuthenticationTable]().get[=key?cap_first]()<#sep>,</#list></#if>, report.getId(), "published")).orElse(null);
			reportOutput.setIsResetable(publishedversion == null ? false : true);
			</#if>
			output.add(reportOutput); 

		}
		return output;
	}

	protected BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QReport report= QReport.report;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(report, map,search.getJoinColumns());
		}
		return null;
	}

	protected void checkProperties(List<String> list) throws MalformedURLException  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("userId") ||
					list.get(i).replace("%20","").trim().equals("ctype") ||
					list.get(i).replace("%20","").trim().equals("description") ||
					list.get(i).replace("%20","").trim().equals("id") ||
					list.get(i).replace("%20","").trim().equals("query") ||
					list.get(i).replace("%20","").trim().equals("reportType") ||
					list.get(i).replace("%20","").trim().equals("reportdashboard") ||
					list.get(i).replace("%20","").trim().equals("title") ||
					list.get(i).replace("%20","").trim().equals("user")
					)) 
			{
				throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	protected BooleanBuilder searchKeyValuePair(QReport report, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		Iterator<Map.Entry<String, SearchFields>> iterator = map.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, SearchFields> details = iterator.next();

			if(details.getKey().replace("%20","").trim().equals("isPublished")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(report.isPublished.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(report.isPublished.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
		}
		<#if (AuthenticationType!="none" && !UserInput??)>
        for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("ownerId")) {
				builder.and(report.user.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		<#elseif AuthenticationType!="none" && UserInput??>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#list PrimaryKeys as key,value>
		<#if value?lower_case == "long" || value?lower_case == "double" || value?lower_case == "float" || value?lower_case == "short" || value?lower_case == "boolean">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(report.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parse[=value](joinCol.getValue())));
			}
			<#elseif value?lower_case == "biginteger" || value?lower_case == "bigdecimal">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(report.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(new [=value](joinCol.getValue())));
			}
			<#elseif value?lower_case == "integer">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(report.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parseInt(joinCol.getValue())));
			}
			<#elseif value?lower_case == "string">
			if(joinCol != null && joinCol.getKey().equals("owner[=key?cap_first]")) {
				builder.and(report.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
			}
			<#elseif value?lower_case == "date">
			if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    	builder.and(report.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
			}
			<#elseif value?lower_case == "java.sql.time">
			if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    	builder.and(report.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
			}
			<#elseif value?lower_case == "localdate" || value?lower_case == "localtime" || value?lower_case == "localdatetime" || value?lower_case == "offsetdatetime" || value?lower_case == "offsettime">
			if(joinCol != null && joinCol.getKey().equals("[=key?uncap_first]")) {
		    	builder.and(report.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringTo[=value](joinCol.getValue())));
			}
		</#if>
		</#list>
		}
		</#if>
		return builder;
	}

	public Map<String,String> parseReportdashboardJoinColumn(String keysString) {

		Map<String,String> joinColumnMap = new HashMap<String,String>();
		joinColumnMap.put("reportId", keysString);
		return joinColumnMap;
	}

}


