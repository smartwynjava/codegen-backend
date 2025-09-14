package [=PackageName].restcontrollers;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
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
import [=PackageName].application.dashboard.IDashboardAppService;
import [=PackageName].application.dashboard.dto.*;
<#if IncludeSharing>
import [=PackageName].domain.dashboarduser.DashboarduserId;
import [=PackageName].application.dashboarduser.IDashboarduserAppService;
import [=PackageName].application.dashboarduser.dto.FindDashboarduserByIdOutput;
import [=PackageName].application.report.dto.ShareReportInputByUser;
import [=PackageName].application.report.dto.ShareReportInputByRole;
import [=PackageName].application.report.dto.ShareReportInput;
import [=EntityPackage].application.extended.authorization.role.IRoleAppServiceExtended;
import [=EntityPackage].application.core.authorization.role.dto.FindRoleByIdOutput;
</#if>
import [=PackageName].application.dashboardversionreport.IDashboardversionreportAppService;
import [=PackageName].application.dashboardversionreport.dto.FindDashboardversionreportByIdOutput;
import [=PackageName].application.report.IReportAppService;
import [=PackageName].application.report.dto.FindReportByIdOutput;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import [=EntityPackage].application.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppServiceExtended;
import [=EntityPackage].application.core.authorization.[=AuthenticationTable?lower_case].dto.Find[=AuthenticationTable]ByIdOutput;

import java.util.List;
import java.util.ArrayList;
import java.util.Map;
import java.util.Optional;
import java.net.MalformedURLException;

import [=CommonModulePackage].logging.LoggingHelper;

@RestController
@SuppressWarnings({"unchecked", "rawtypes"})
@RequestMapping("/reporting/dashboard")
public class DashboardController {

	@Autowired
	@Qualifier("dashboardAppService")
	private IDashboardAppService _dashboardAppService;
	
	<#if IncludeSharing>
	@Autowired
	private IDashboarduserAppService _dashboarduserAppService;
	
	@Autowired
	private IRoleAppServiceExtended  _roleAppService;
	
	</#if>
	@Autowired
	@Qualifier("dashboardversionreportAppService")
	private IDashboardversionreportAppService  _reportdashboardAppService;
	
	@Autowired
	@Qualifier("reportAppService")
	private IReportAppService _reportAppService;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppServiceExtended")
	private I[=AuthenticationTable]AppServiceExtended _[=AuthenticationTable?uncap_first]AppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;

	public DashboardController(IDashboardAppService dashboardAppService, IDashboardversionreportAppService reportdashboardAppService, I[=AuthenticationTable]AppServiceExtended [=AuthenticationTable?uncap_first]AppService,
			LoggingHelper helper) {
		super();
		this._dashboardAppService = dashboardAppService;
		this._reportdashboardAppService = reportdashboardAppService;
		this._[=AuthenticationTable?uncap_first]AppService = [=AuthenticationTable?uncap_first]AppService;
		this.logHelper = helper;
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<CreateDashboardOutput> create(@RequestBody @Valid CreateDashboardInput dashboard) {
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		dashboard.setOwnerId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		dashboard.setOwner[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]()); 
		</#list>
		</#if>
		dashboard.setIsPublished(true);
		<#if IncludeSharing>
		dashboard.setIsShareable(true);
		</#if>
		CreateDashboardOutput output=_dashboardAppService.create(dashboard);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	// ------------ Delete dashboard ------------
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE, consumes = {"application/json"})
	public void delete(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		FindDashboardByIdOutput output = _dashboardAppService.findById(Long.valueOf(id));
		if(output == null) {
			throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}
		<#if IncludeSharing>
		
		FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
 		</#if>
 		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(output.getOwnerId() != user.getId() <#if IncludeSharing>&&  dashboarduser == null</#if>) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>output.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep> && </#list><#if IncludeSharing> && dashboarduser == null</#if>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("You do not have access to update a dashboard with a id=%s", id));
		}

        _dashboardAppService.delete(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}/report/{reportId}", method = RequestMethod.DELETE, consumes = {"application/json"})
	public void deleteReportFromDashboard(@PathVariable String id,@PathVariable String reportId) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();

		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
			throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}
		
		<#if IncludeSharing>
		FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		</#if>
		
        <#if (AuthenticationType!="none" && !UserInput??)>
		if(currentDashboard.getOwnerId() != user.getId()<#if IncludeSharing> &&  dashboarduser == null</#if>) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep> && </#list><#if IncludeSharing> && dashboarduser == null</#if>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("You do not have access to update a dashboard with a id=%s", id));
		}
		
		_dashboardAppService.deleteReportFromDashboard(Long.valueOf(id), Long.valueOf(reportId), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>);
	}

	// ------------ Update dashboard ------------
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<UpdateDashboardOutput> update(@PathVariable String id,@RequestBody @Valid UpdateDashboardInput dashboard) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Dashboard with id=%s not found.", id));
		}
		
		<#if IncludeSharing>
		FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
        </#if>
        
        <#if (AuthenticationType!="none" && !UserInput??)>
		if(currentDashboard.getOwnerId() != user.getId()<#if IncludeSharing> &&  dashboarduser == null</#if>) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep> && </#list><#if IncludeSharing> && dashboarduser == null</#if>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("You do not have access to update a dashboard with a id=%s", id));
		}
	
		<#if (AuthenticationType!="none" && !UserInput??)>
		dashboard.setUserId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		dashboard.setUser[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]());
		</#list>
		</#if>
		
		UpdateDashboardOutput output =_dashboardAppService.update(Long.valueOf(id),dashboard);
		output.setReportDetails(_dashboardAppService.setReportsList(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"));
		return new ResponseEntity<>(output, HttpStatus.OK);
		
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> findById(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		FindDashboardByIdOutput output = _dashboardAppService.findByDashboardIdAnd[=AuthenticationTable]Id(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running");
		if(output == null) {
			throw new EntityNotFoundException(String.format("Dashboard with id=%s not found.", id));
		}
		output.setReportDetails(_dashboardAppService.setReportsList(Long.valueOf(id),<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"));
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/getPublishedVersion", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> getPublishedVersion(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		FindDashboardByIdOutput output = _dashboardAppService.findByDashboardIdAnd[=AuthenticationTable]Id(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published");
		
		if(output == null) {
			throw new EntityNotFoundException(String.format("Dashboard with id=%s not found.", id));
		}
		
		output.setReportDetails(_dashboardAppService.setReportsList(Long.valueOf(id),<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "published"));
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_CREATE')")
	@RequestMapping(value = "/addNewReportToNewDashboard", method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> addNewReportsToNewDashboard(@RequestBody AddNewReportToNewDashboardInput input) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();

		<#if (AuthenticationType!="none" && !UserInput??)>
		input.setOwnerId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		input.setOwner[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]());
		</#list>
		</#if>
		input.setIsPublished(true);
		
		FindDashboardByIdOutput output  = _dashboardAppService.addNewReportsToNewDashboard(input);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/addNewReportToExistingDashboard", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> addNewReportsToExistingDashboard(@RequestBody AddNewReportToExistingDashboardInput input) {
		
		FindDashboardByIdOutput dashboard = _dashboardAppService.findById(input.getId());
    	if(dashboard == null) {
			throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", input.getId()));
		}
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		<#if IncludeSharing>
		FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(input.getId()),<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		</#if>
		
        <#if (AuthenticationType!="none" && !UserInput??)>
		if(dashboard.getOwnerId() != user.getId()<#if IncludeSharing> &&  (dashboarduser == null || !dashboarduser.getEditable())</#if>) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>dashboard.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep> && </#list><#if IncludeSharing> &&  (dashboarduser == null || !dashboarduser.getEditable())</#if>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("You do not have access to add report to dashboard dashboard with id=%s", input.getId()));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		input.setOwnerId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		input.setOwner[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]());
		</#list>
		</#if>
    	FindDashboardByIdOutput output = _dashboardAppService.addNewReportsToExistingDashboard(input);
    
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_CREATE')")
	@RequestMapping(value = "/addExistingReportToNewDashboard", method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> addExistingReportsToNewDashboard(@RequestBody AddExistingReportToNewDashboardInput input) {
		
		for(ExistingReportInput reportInput : input.getReportDetails())
		{
			FindReportByIdOutput report = _reportAppService.findById(reportInput.getId());
			if(report == null) {
				throw new EntityNotFoundException(String.format("There does not exist a report with a id=%s", reportInput.getId()));
			}
		}
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		input.setOwnerId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		input.setOwner[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]());
		</#list>
		</#if>
		input.setIsPublished(true);
		FindDashboardByIdOutput output  = _dashboardAppService.addExistingReportsToNewDashboard(input);
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/addExistingReportToExistingDashboard", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> addExistingReportsToExistingDashboard(@RequestBody AddExistingReportToExistingDashboardInput input) {
		
		FindDashboardByIdOutput dashboard = _dashboardAppService.findById(input.getId());
		if(dashboard == null) {
				throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", input.getId()));
		}
    	
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		<#if IncludeSharing>
		FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(input.getId()), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		</#if>
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(dashboard.getOwnerId() != user.getId()<#if IncludeSharing> &&  (dashboarduser == null || !dashboarduser.getEditable())</#if>) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>dashboard.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep> && </#list><#if IncludeSharing> &&  (dashboarduser == null || !dashboarduser.getEditable())</#if>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("You do not have access to add report to dashboard dashboard with id=%s", input.getId()));
		}
		
		dashboard.setReportDetails(_dashboardAppService.setReportsList(input.getId(), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"));
		
        for(FindReportByIdOutput reportInput :dashboard.getReportDetails())
        {
        	 if(input.getReportDetails().stream().filter(o -> o.getId().equals(reportInput.getId())).findFirst().isPresent()) {
            	throw new EntityExistsException(
    					String.format("Report already exist in dashboard with a id=%s", input.getId()));
            }
        
        }
        
        for(ExistingReportInput reportInput : input.getReportDetails())
		{
			FindReportByIdOutput report = _reportAppService.findById(reportInput.getId());
			if(report == null) {
				throw new EntityNotFoundException(
						String.format("There does not exist a report with a id=%s", reportInput.getId()));
			}
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		input.setOwnerId(user.getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		input.setOwner[=key?cap_first]([=AuthenticationTable?uncap_first].get[=key?cap_first]());
		</#list>
		</#if>
		FindDashboardByIdOutput output  = _dashboardAppService.addExistingReportsToExistingDashboard(input);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/reportdashboard", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity getReportdashboard(@PathVariable String id, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		
		Map<String,String> joinColDetails=_dashboardAppService.parseReportdashboardJoinColumn(id);
		if(joinColDetails == null) {
				throw new EntityNotFoundException("Invalid join column");
		}
		searchCriteria.setJoinColumns(joinColDetails);

		List<FindDashboardversionreportByIdOutput> output = _reportdashboardAppService.find(searchCriteria,pageable);
		if(output == null) {
				throw new EntityNotFoundException("Not found");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}   
	<#if IncludeSharing>
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/user", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<Get[=AuthenticationTable]Output>> get[=AuthenticationTable](@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {

		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
				throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}

        <#if (AuthenticationType!="none" && !UserInput??)>
		if (currentDashboard.getOwnerId() == null || user.getId() != currentDashboard.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentDashboard.getOwner[=key?cap_first]()<#sep> && </#list>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("Unable to get users for dashboard with id '{}'.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset),Integer.parseInt(limit), sort);

		List<Get[=AuthenticationTable]Output> output = _dashboardAppService.get[=AuthenticationTable]sAssociatedWithDashboard(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/availableUser", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<Get[=AuthenticationTable]Output>> getAvailable[=AuthenticationTable](@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
				throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if (currentDashboard.getOwnerId() == null || user.getId() != currentDashboard.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentDashboard.getOwner[=key?cap_first]()<#sep> && </#list>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("Unable to users for dashboard with id=%s.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		List<Get[=AuthenticationTable]Output> output = _dashboardAppService.getAvailable[=AuthenticationTable]s(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/role", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<GetRoleOutput>> getRole(@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
				throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if (currentDashboard.getOwnerId() == null || user.getId() != currentDashboard.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentDashboard.getOwner[=key?cap_first]()<#sep> && </#list>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("Unable to users for dashboard with id=%s.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		List<GetRoleOutput> output = _dashboardAppService.getRolesAssociatedWithDashboard(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/availableRole", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<GetRoleOutput>> getAvailableRole(@PathVariable String id,@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
				throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if (currentDashboard.getOwnerId() == null || user.getId() != currentDashboard.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentDashboard.getOwner[=key?cap_first]()<#sep> && </#list>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("Unable to get users for dashboard with id=%s.", id));
		}

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		List<GetRoleOutput> output = _dashboardAppService.getAvailableRoles(Long.valueOf(id),search,pageable);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
    </#if>
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<DashboardDetailsOutput>> getDashboard(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<DashboardDetailsOutput> output = _dashboardAppService.getDashboards(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, search,pageable);

		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/available/{reportId}" ,method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<DashboardDetailsOutput>> getAvailableDashboard(@PathVariable String reportId, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<DashboardDetailsOutput> output = _dashboardAppService.getAvailableDashboards(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>,Long.valueOf(reportId), search,pageable);

		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	<#if IncludeSharing>
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_READ')")
	@RequestMapping(value = "/shared" ,method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<DashboardDetailsOutput>> getSharedDashboard(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<DashboardDetailsOutput> output = _dashboardAppService.getSharedDashboards(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, search,pageable);

		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/editAccess", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<DashboardDetailsOutput> editDashboardAccess(@PathVariable String id,  @RequestBody @Valid ShareReportInput input) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
			throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if (currentDashboard.getOwnerId() == null || user.getId() != currentDashboard.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentDashboard.getOwner[=key?cap_first]()<#sep> && </#list>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("Unable to change access of dashboard with id=%s.", id));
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
				throw new EntityNotFoundException(String.format("[=AuthenticationTable] not found."));
		}
		<#else>
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]AppService.findById(<#list PrimaryKeys as key,value>userInput.get[=key?cap_first]()<#sep>,</#list>);
		if(found[=AuthenticationTable] == null) {
			throw new EntityNotFoundException(String.format("[=AuthenticationTable] not found."));
		}
		
		</#if>
    	</#if>
		}

		DashboardDetailsOutput output = _dashboardAppService.editDashboardAccess(Long.valueOf(id), usersList, rolesList);
		if(output == null) {
			throw new EntityNotFoundException(String.format("Unable to found user published version with id=%s", id));
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/share", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<DashboardDetailsOutput> shareDashboard(@PathVariable String id,  @RequestBody @Valid ShareReportInput input) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
			throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if (currentDashboard.getOwnerId() == null || user.getId() != currentDashboard.getOwnerId()) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() == null || [=AuthenticationTable?uncap_first].get[=key?cap_first]() != currentDashboard.getOwner[=key?cap_first]()<#sep> && </#list>) {
		</#if>
			throw new EntityNotFoundException(String.format("Unable to share dashboard with id=%s.", id));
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

		DashboardDetailsOutput output = _dashboardAppService.shareDashboard(Long.valueOf(id), usersList, rolesList);
		if(output == null) {
			throw new EntityNotFoundException(String.format("Unable to found user published version with id=%s", id));
		}	
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/updateRecipientSharingStatus", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<DashboardDetailsOutput> updateRecipientSharingStatus(@PathVariable String id, @RequestBody Boolean status) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Dashboard with id=%s not found.", id));
		}
		
		DashboardDetailsOutput output = _dashboardAppService.updateRecipientSharingStatus(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id), status);
		if(output == null) {
			throw new EntityNotFoundException("Dashboard user does't exists");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
</#if>
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/publish", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> publishDashboard(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
			throw new EntityNotFoundException(String.format("Unable to publish. Dashboard with id=%s not found.", id));
		}
		
		<#if IncludeSharing>
		if (!currentDashboard.getIsShareable()) {
			logHelper.getLogger().error("Unable to publish. Dashboard have shared reports.");
			return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
		}
		
		</#if>
        <#if (AuthenticationType!="none" && !UserInput??)>
        if(![=AuthenticationTable?uncap_first].getId().equals(currentDashboard.getOwnerId())) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>![=AuthenticationTable?uncap_first].get[=key?cap_first]().equals(currentDashboard.getOwner[=key?cap_first]())<#sep> && </#list>) {
		</#if>
			throw new EntityNotFoundException(
					String.format("You do not have access to publish a dashboard with a id=%s", id));
		}

		if(currentDashboard.getIsPublished())
		{
			throw new EntityExistsException(
					String.format("Dashboard is already published with a id=%s", id));
		}

		FindDashboardByIdOutput output = _dashboardAppService.publishDashboard(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id));
		output.setReportDetails(_dashboardAppService.setReportsList(output.getId(),<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"));

		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/refresh", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> refreshDashboard(@PathVariable String id) {
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
	
		FindDashboardByIdOutput dashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(dashboard == null) {
			throw new EntityNotFoundException(String.format("Dashboard not found with id=%s", id));
		}
		
		<#if IncludeSharing>
		FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		</#if>
		
		if(<#if IncludeSharing>dashboarduser == null && </#if><#if (AuthenticationType!="none" && !UserInput??)>!user.getId().equals(dashboard.getOwnerId())<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>![=AuthenticationTable?uncap_first].get[=key?cap_first]().equals(dashboard.getOwner[=key?cap_first]())<#sep> && </#list></#if>) {
			throw new EntityNotFoundException(String.format("You do not have access to refresh dashboard with a id=%s", id));
		}
		
		FindDashboardByIdOutput output = _dashboardAppService.refreshDashboard(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id));
		if(output == null) {
			throw new EntityNotFoundException("No updates available. Dashboard can not be refreshed");
		}
		
		output.setReportDetails(_dashboardAppService.setReportsList(output.getId(),<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"));
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

<#if IncludeSharing>
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/changeOwner/{userId}", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<DashboardDetailsOutput> changeOwner(@PathVariable String id,@PathVariable String userId) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		<#if AuthenticationType!="none" && UserInput??>
		<#if CompositeKeyClasses?seq_contains(ClassName)>
		[=IdClass] [=IdClass?lower_case] =_[=AuthenticationTable?uncap_first]AppService.parse[=AuthenticationTable]Key(userId);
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
		
		FindDashboardByIdOutput currentDashboard = _dashboardAppService.findById(Long.valueOf(id));
		if(currentDashboard == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Dashboard with id=%s not found.", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(_userAppService.findById(Long.valueOf(userId)) == null)
		<#elseif AuthenticationType!="none" && UserInput??>
		if(output == null)
    	</#if>
		{
			throw new EntityNotFoundException(String.format("User does not exist with id=%s", id));
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		if(!user.getId().equals(currentDashboard.getOwnerId())) {
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>![=AuthenticationTable?uncap_first].get[=key?cap_first]().equals(currentDashboard.getOwner[=key?cap_first]())<#sep> && </#list>) {
    	</#if>
			throw new EntityNotFoundException(String.format("You do not have access to update owner of a dashboard with a id=%s", id));
		}

        <#if (AuthenticationType!="none" && !UserInput??)>
		if(currentDashboard.getOwnerId() == Long.valueOf(userId))
		<#elseif AuthenticationType!="none" && UserInput??>
		if(<#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]() == output.get[=key?cap_first]() <#sep> && </#list>)
    	</#if>
        {
			throw new EntityExistsException(
					String.format("Dashboard is already owned by user with a id=%s", id));
		}
		
		return new ResponseEntity<>(_dashboardAppService.changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>currentDashboard.getOwnerId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>currentDashboard.getOwner[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>Long.valueOf(userId)<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>output.get[=key?cap_first]()<#sep> ,</#list></#if>), HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('DASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}/reset", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardByIdOutput> resetDashboard(@PathVariable String id) {
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(id), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
		if(dashboarduser == null) {
			throw new EntityNotFoundException(String.format("No Dashboard is shared with id=%s", id));
		}
		
		FindDashboardByIdOutput output = _dashboardAppService.resetDashboard(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, Long.valueOf(id));
        if(output == null) {
			throw new EntityNotFoundException("Dashboard can not be resetted");
		}
        
		output.setReportDetails(_dashboardAppService.setReportsList(output.getId(),<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>, "running"));
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
</#if>
}

