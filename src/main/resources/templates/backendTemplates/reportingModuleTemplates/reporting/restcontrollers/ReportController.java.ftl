package [=PackageName].restcontrollers;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchUtils;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=CommonModulePackage].search.OffsetBasedPageRequest;
import [=CommonModulePackage].domain.EmptyJsonResponse;
import [=PackageName].application.report.IReportAppService;
import [=PackageName].application.report.ReportAppService;
import [=PackageName].application.report.dto.*;
<#if IncludeSharing>
import [=PackageName].domain.reportuser.ReportuserId;
import [=PackageName].application.reportuser.IReportuserAppService;
import [=PackageName].application.reportuser.ReportuserAppService;
import [=PackageName].application.reportuser.dto.FindReportuserByIdOutput;
import [=EntityPackage].application.extended.authorization.role.IRoleAppServiceExtended;
</#if>
import [=EntityPackage].application.core.authorization.role.dto.FindRoleByIdOutput;
import [=EntityPackage].application.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppServiceExtended;
import [=EntityPackage].application.core.authorization.[=AuthenticationTable?lower_case].dto.Find[=AuthenticationTable]ByIdOutput;
import [=PackageName].application.dashboardversionreport.DashboardversionreportAppService;
import [=PackageName].application.dashboardversionreport.IDashboardversionreportAppService;
import [=PackageName].application.dashboardversionreport.dto.FindDashboardversionreportByIdOutput;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>

import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.Optional;
import java.net.MalformedURLException;

import [=CommonModulePackage].logging.LoggingHelper;

@RestController
@RequestMapping("/reporting/report")
@SuppressWarnings({"unchecked", "rawtypes"})
public class ReportController {

	@Autowired
	@Qualifier("reportAppService")
	private IReportAppService _reportAppService;
	
	<#if IncludeSharing>
	@Autowired
	private IReportuserAppService _reportuserAppService;

	@Autowired
	private IRoleAppServiceExtended _roleAppService;
	
	</#if>
	@Autowired
	@Qualifier("dashboardversionreportAppService")
	private IDashboardversionreportAppService  _reportdashboardAppService;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppServiceExtended")
	private I[=AuthenticationTable]AppServiceExtended  _[=AuthenticationTable?uncap_first]AppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;

	public ReportController(IReportAppService reportAppService, IDashboardversionreportAppService reportdashboardAppService, I[=AuthenticationTable]AppServiceExtended [=AuthenticationTable?uncap_first]AppService,
			LoggingHelper helper) {
		super();
		this._reportAppService = reportAppService;
		this._reportdashboardAppService = reportdashboardAppService;
		this._[=AuthenticationTable?uncap_first]AppService = [=AuthenticationTable?uncap_first]AppService;
		this.logHelper = helper;
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<CreateReportOutput> create(@RequestBody @Valid CreateReportInput report) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		report.setOwnerId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		report.setOwner[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]()); 
		</#list>
		</#if>
		report.setIsPublished(true);
		<#if IncludeSharing>
		report.setIsAssignedByDashboard(false);
		</#if>
		CreateReportOutput output=_reportAppService.create(report);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	// ------------ Delete report ------------  
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE, consumes = {"application/json"})
	public void delete(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		FindReportByIdOutput output = _reportAppService.findById(Long.valueOf(id));
		if(output == null) {
			throw new EntityNotFoundException(String.format("There does not exist a report with a id=%s", id));
		}
		
		<#if IncludeSharing>
		FindReportuserByIdOutput reportuser = _reportuserAppService.findById(new ReportuserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		</#if>
		
		<#if (AuthenticationType!="none" && !UserInput??)>
	    if(output.getOwnerId() != user.getId()<#if IncludeSharing> && reportuser == null</#if>) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>output.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]() <#sep> && </#list><#if IncludeSharing> && reportuser == null</#if>) {
		</#if>
			logHelper.getLogger().error(String.format("You do not have access to update a report with a id='{}'", id));
			throw new EntityNotFoundException(
					String.format("You do not have access to update a report with a id=%s", id));
		}

		_reportAppService.delete(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>);
	}

	// ------------ Update report ------------
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<UpdateReportOutput> update(@PathVariable String id, @RequestBody @Valid UpdateReportInput report) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		FindReportByIdOutput currentReport = _reportAppService.findById(report.getId());
	    if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Report with id=%s not found.", id));
		}
		
		<#if IncludeSharing>
		FindReportuserByIdOutput reportuser = _reportuserAppService.findById(new ReportuserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		</#if>
		
        <#if (AuthenticationType!="none" && !UserInput??)>
	    if(currentReport.getOwnerId() != user.getId()<#if IncludeSharing> &&  reportuser == null</#if>) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentReport.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]() <#sep> && </#list><#if IncludeSharing> && reportuser == null</#if>) {
		</#if>
			logHelper.getLogger().error(String.format("You do not have access to update a report with a id='{}'", id));
			throw new EntityNotFoundException(
					String.format("You do not have access to update a report with a id=%s", id));
		}

        <#if (AuthenticationType!="none" && !UserInput??)>
		report.setUserId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		report.setUser[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]()); 
		</#list>
		</#if>
        report.setVersiono(currentReport.getVersiono());
        
		return new ResponseEntity<>(_reportAppService.update(Long.valueOf(id),report), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindReportByIdOutput> findById(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput output = _reportAppService.findByReportIdAnd[=AuthenticationTable]Id(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running");
		if(output == null) {
			throw new EntityNotFoundException("Not found");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/{id}/getPublishedVersion", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindReportByIdOutput> getPublishedVersion(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput output = _reportAppService.findByReportIdAnd[=AuthenticationTable]Id(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published");
		if(output == null) {
			throw new EntityNotFoundException("Not found");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/{id}/reportdashboard", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity getReportdashboard(@PathVariable String id, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		Map<String,String> joinColDetails=_reportAppService.parseReportdashboardJoinColumn(id);
		if(joinColDetails == null) {
			throw new EntityNotFoundException("Invalid Join Column");
		}	

		searchCriteria.setJoinColumns(joinColDetails);

		List<FindDashboardversionreportByIdOutput> output = _reportdashboardAppService.find(searchCriteria,pageable);
		if(output == null) {
			throw new EntityNotFoundException("Not found");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}   

<#if IncludeSharing>
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/{id}/user", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<Get[=AuthenticationTable]Output>> get[=AuthenticationTable](@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Report with id=%s not found.", id));
		}
		
        <#if (AuthenticationType!="none" && !UserInput??)>
	    if (currentReport.getOwnerId() == null || user.getId() != currentReport.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if (<#list PrimaryKeys as key,value>(currentReport.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentReport.getOwner[=key?cap_first]()) <#sep> && </#list>) {
		</#if>
			logHelper.getLogger().error("Unable to get users for report with id '{}'.", id);
			throw new EntityNotFoundException(
					String.format("Unable to get users for report with id %s.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset),Integer.parseInt(limit), sort);
		List<Get[=AuthenticationTable]Output> output = _reportAppService.get[=AuthenticationTable]sAssociatedWithReport(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/{id}/availableUser", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<Get[=AuthenticationTable]Output>> getAvailableUser(@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Report with id=%s not found.", id));
		}

		<#if (AuthenticationType!="none" && !UserInput??)>
	    if (currentReport.getOwnerId() == null || user.getId() != currentReport.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if (<#list PrimaryKeys as key,value>(currentReport.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentReport.getOwner[=key?cap_first]()) <#sep> && </#list>) {
		</#if>
			logHelper.getLogger().error("Unable to get users for report with id {}.", id);
			throw new EntityNotFoundException(
					String.format("Unable to users for report with id %s.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<Get[=AuthenticationTable]Output> output = _reportAppService.getAvailable[=AuthenticationTable]s(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/{id}/role", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<GetRoleOutput>> getRole(@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Report with id=%s not found.", id));
		}

		<#if (AuthenticationType!="none" && !UserInput??)>
	    if (currentReport.getOwnerId() == null || user.getId() != currentReport.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if (<#list PrimaryKeys as key,value>(currentReport.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentReport.getOwner[=key?cap_first]()) <#sep> && </#list>) {
		</#if>
			logHelper.getLogger().error("Unable to get users for report with id {}.", id);
			throw new EntityNotFoundException(
					String.format("Unable to users for report with id %s.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<GetRoleOutput> output = _reportAppService.getRolesAssociatedWithReport(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/{id}/availableRole", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<GetRoleOutput>> getAvailableRole(@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Report with id=%s not found.", id));
		}

        <#if (AuthenticationType!="none" && !UserInput??)>
	    if (currentReport.getOwnerId() == null || user.getId() != currentReport.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if (<#list PrimaryKeys as key,value>(currentReport.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentReport.getOwner[=key?cap_first]()) <#sep> && </#list>) {
		</#if>
			logHelper.getLogger().error("Unable to get users for report with id {}.", id);
			throw new EntityNotFoundException(
					String.format("Unable to get users for report with id %s.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<GetRoleOutput> output = _reportAppService.getAvailableRoles(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
</#if>
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<ReportDetailsOutput>> getReport(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<ReportDetailsOutput> output = _reportAppService.getReports(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, search,pageable);

		return new ResponseEntity<>(output, HttpStatus.OK);
	}

<#if IncludeSharing>
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_READ')")
	@RequestMapping(value = "/shared", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<ReportDetailsOutput>> getSharedReport(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<ReportDetailsOutput> output = _reportAppService.getSharedReports(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, search,pageable);

		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/editAccess", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<ReportDetailsOutput> editReportAccess(@PathVariable String id, @RequestBody @Valid ShareReportInput input) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Report with id=%s not found.", id));
		}

        <#if (AuthenticationType!="none" && !UserInput??)>
	    if (currentReport.getOwnerId() == null || user.getId() != currentReport.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if (<#list PrimaryKeys as key,value>(currentReport.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentReport.getOwner[=key?cap_first]()) <#sep> && </#list>) {
		</#if>
			logHelper.getLogger().error("Unable to share report with id '{}'.", id);
			throw new EntityNotFoundException(
					String.format("Unable to share report with id %s.", id));
		}
		
		List<ShareReportInputByRole> rolesList;
		if(input.getRolesList() != null)
		{
			rolesList= input.getRolesList();
		}
		else {
			rolesList = new ArrayList<>();
		}
		List<ShareReportInputByUser> usersList;
	
		if(input.getUsersList() != null)
		{
			usersList= input.getUsersList();
		}
		else {
			usersList = new ArrayList<>();
		}

		for(ShareReportInputByRole roleInput : rolesList)
		{
			FindRoleByIdOutput foundRole = _roleAppService.findById(roleInput.getId());
			if(foundRole == null) {
				throw new EntityNotFoundException(String.format("Role not found with id=%s", roleInput.getId()));
			}
		}

		for(ShareReportInputByUser userInput : usersList)
		{
			<#if (AuthenticationType!="none" && !UserInput??)>
			FindUserByIdOutput foundUser = _userAppService.findById(userInput.getId());
			if(foundUser == null) {
				throw new EntityNotFoundException(String.format("User not found with id=%s", userInput.getId()));
			}
			
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?seq_contains(ClassName)>
			[=IdClass] [=IdClass?lower_case] = new [=IdClass](<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>,</#list>);
			Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]AppService.findById([=IdClass?lower_case]);
			if(found[=AuthenticationTable] == null) {
				throw new EntityNotFoundException([=AuthenticationTable] not found.));
			}
			
		<#else>
			Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]AppService.findById(<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>,</#list>);
			if(found[=AuthenticationTable] == null) {
				throw new EntityNotFoundException([=AuthenticationTable] not found.));
			}
		</#if>
    	</#if>
		}
		
		ReportDetailsOutput output = _reportAppService.editReportAccess(Long.valueOf(id),usersList, rolesList);
		if(output == null) {
			throw new EntityNotFoundException(String.format("Unable to found user published version with id=%s", id));
		}
			
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/share", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<ReportDetailsOutput> shareReport(@PathVariable String id, @RequestBody @Valid ShareReportInput input) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Report with id=%s not found.", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
	    if (currentReport.getOwnerId() == null || user.getId() != currentReport.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if (<#list PrimaryKeys as key,value>(currentReport.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentReport.getOwner[=key?cap_first]()) <#sep> && </#list>) {
		</#if>
			logHelper.getLogger().error("Unable to share report with id '{}'.", id);
			throw new EntityNotFoundException(
					String.format("Unable to share report with id {}.", id));
		}

        List<ShareReportInputByRole> rolesList;
		if(input.getRolesList() != null)
		{
			rolesList= input.getRolesList();
		}
		else {
			rolesList = new ArrayList<>();
		}
		List<ShareReportInputByUser> usersList;
	
		if(input.getUsersList() != null)
		{
			usersList= input.getUsersList();
		}
		else {
			usersList = new ArrayList<>();
		}
		
		for(ShareReportInputByRole roleInput : rolesList)
		{
			FindRoleByIdOutput foundRole = _roleAppService.findById(roleInput.getId());
			if(foundRole == null) {
				throw new EntityNotFoundException(String.format("Role not found with id=%s", roleInput.getId()));
			}
		}

		for(ShareReportInputByUser userInput : usersList)
		{
		<#if (AuthenticationType!="none" && !UserInput??)>
		FindUserByIdOutput foundUser = _userAppService.findById(userInput.getId());
		if(foundUser == null) {
			throw new EntityNotFoundException(String.format("User not found with id=%s", userInput.getId()));
		}
		
		<#elseif AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] = new [=IdClass](<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>,</#list>);
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]AppService.findById([=IdClass?lower_case]);
		if(found[=AuthenticationTable] == null) {
			throw new EntityNotFoundException("[=AuthenticationTable] not found.");
		}
		
		<#else>
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]AppService.findById(<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>,</#list>);
		if(found[=AuthenticationTable] == null) {
			throw new EntityNotFoundException("[=AuthenticationTable] not found.");
		}
		</#if>
    	</#if>
		}

		ReportDetailsOutput output = _reportAppService.shareReport(Long.valueOf(id),false, usersList, rolesList);
		if(output == null) {
			throw new EntityNotFoundException(String.format("Unable to found user published version with id=%s", id));
		}
			
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/updateRecipientSharingStatus", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<ReportDetailsOutput> updateRecipientSharingStatus(@PathVariable String id, @RequestBody Boolean status) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Report with id=%s not found.", id));
		}

		ReportDetailsOutput output = _reportAppService.updateRecipientSharingStatus(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id), status);
		if(output == null) {
			throw new EntityNotFoundException("Report user doesn't exists");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

</#if>
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/publish", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<ReportDetailsOutput> publishReport(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Report with id=%s not found.", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
	    if(!user.getId().equals(currentReport.getOwnerId())) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>![=AuthenticationTable?uncap_first].get[=key?cap_first]().equals(currentReport.getOwner[=key?cap_first]()) <#sep> &&</#list>) {
		</#if>
			logHelper.getLogger().error("You do not have access to publish a report with a id='{}'", id);
			throw new EntityNotFoundException(
					String.format("You do not have access to publish a report with a id=%s", id));
		}

		if(currentReport.getIsPublished())
		{
			logHelper.getLogger().error("Report is already published with a id='{}'", id);
			throw new EntityExistsException(
					String.format("Report is already published with a id=%s", id));

		}

		ReportDetailsOutput output = _reportAppService.publishReport(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id));
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/refresh", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<ReportDetailsOutput> refreshReport(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportByIdOutput report = _reportAppService.findById(Long.valueOf(id));
		if(report == null) {
			throw new EntityNotFoundException(String.format("Report not found with id=%s not found.", id));
		}
		
		<#if IncludeSharing>
		FindReportuserByIdOutput reportuser = _reportuserAppService.findById(new ReportuserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		</#if>
		
		if(<#if IncludeSharing>reportuser == null && </#if><#if (AuthenticationType!="none" && !UserInput??)>!user.getId().equals(report.getOwnerId())<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>![=AuthenticationTable?uncap_first].get[=key?cap_first]().equals(report.getOwner[=key?cap_first]())<#sep> && </#list></#if>) {
			logHelper.getLogger().error("You do not have access to refresh report with a id='{}'", id);
			throw new EntityNotFoundException(
					String.format("You do not have access to refresh report with a id=%s", id));
		}
		
		ReportDetailsOutput output = _reportAppService.refreshReport(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id));
		if(output == null) {
			throw new EntityNotFoundException("No updates available. Report can not be refreshed");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

<#if IncludeSharing>
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/changeOwner/{userId}", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<ReportDetailsOutput> changeOwner(@PathVariable String id,@PathVariable String userId) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		<#if AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] =_[=AuthenticationTable?uncap_first]AppService.parse[=ClassName]Key(userId);
		if([=IdClass?lower_case] == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}
		
		Find[=AuthenticationTable]ByIdOutput output = _[=AuthenticationTable?uncap_first]AppService.findById([=IdClass?lower_case]);
		<#else>
    	<#list PrimaryKeys as key,value>
    	<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double">
    	Find[=AuthenticationTable]ByIdOutput output = _[=AuthenticationTable?uncap_first]AppService.findById([=value?cap_first].valueOf(userId));
    	<#elseif value?lower_case == "string">
  		Find[=AuthenticationTable]ByIdOutput output = _[=AuthenticationTable?uncap_first]AppService.findById(userId);
    	</#if> 
    	</#list>
    	</#if>
    	</#if>
		
		FindReportByIdOutput currentReport = _reportAppService.findById(Long.valueOf(id));
		if(currentReport == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Report with id=%s not found.", id));
		}

        <#if (AuthenticationType!="none" && !UserInput??)>
		if(_userAppService.findById(Long.valueOf(userId)) == null)
		<#elseif AuthenticationType!="none" && UserInput??>
		if(output == null)
    	</#if>
    	{
    	logHelper.getLogger().error("User does not exist with id='{}'", id);
			throw new EntityNotFoundException(
					String.format("User does not exist with id=%s", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(!user.getId().equals(currentReport.getOwnerId())) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>![=AuthenticationTable?uncap_first].get[=key?cap_first]().equals(currentReport.getOwner[=key?cap_first]())<#sep> && </#list>) {
    	</#if>
			logHelper.getLogger().error("You do not have access to update owner of a report with a id='{}'", id);
			throw new EntityNotFoundException(
					String.format("You do not have access to update owner of a report with a id=%s", id));
		}

		 <#if (AuthenticationType!="none" && !UserInput??)>
		if(currentReport.getOwnerId() == Long.valueOf(userId))
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentReport.getOwner[=key?cap_first]() == output.get[=key?cap_first]() <#sep> && </#list>)
    	</#if>
        {
			logHelper.getLogger().error("Report is already owned by user with id= '{}'", id);
			throw new EntityExistsException(
					String.format("Report is already owned by userwith a id=%s", id));
		}	
		
		return new ResponseEntity<>(_reportAppService.changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>currentReport.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>currentReport.getOwner[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>Long.valueOf(userId)<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>output.get[=key?cap_first]() <#sep> ,</#list></#if>), HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('REPORTENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/reset", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<ReportDetailsOutput> resetReport(@PathVariable String id) {
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindReportuserByIdOutput reportuser = _reportuserAppService.findById(new ReportuserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		if(reportuser == null) {
			throw new EntityNotFoundException(String.format("No Report is shared with id=%s", id));
		}
		
		ReportDetailsOutput output = _reportAppService.resetReport(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id));
		if(output == null) {
			throw new EntityNotFoundException("Report can not be resetted");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
</#if>
}

