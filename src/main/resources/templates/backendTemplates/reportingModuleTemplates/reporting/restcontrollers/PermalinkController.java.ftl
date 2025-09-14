package [=PackageName].restcontrollers;

import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.beans.factory.annotation.Qualifier;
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
import [=PackageName].domain.dashboarduser.DashboarduserId;
import [=PackageName].domain.reportuser.ReportuserId;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=CommonModulePackage].search.OffsetBasedPageRequest;
import [=EntityPackage].application.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppServiceExtended;
import [=PackageName].application.dashboard.IDashboardAppService;
import [=PackageName].application.dashboard.dto.FindDashboardByIdOutput;
import [=PackageName].application.dashboarduser.IDashboarduserAppService;
import [=PackageName].application.dashboarduser.dto.FindDashboarduserByIdOutput;
import [=PackageName].application.permalink.IPermalinkAppService;
import [=PackageName].application.permalink.dto.*;
import [=PackageName].application.report.IReportAppService;
import [=PackageName].application.report.dto.FindReportByIdOutput;
import [=PackageName].application.reportuser.IReportuserAppService;
import [=PackageName].application.reportuser.dto.FindReportuserByIdOutput;

import java.util.Optional;
import java.util.UUID;
import [=CommonModulePackage].logging.LoggingHelper;
import java.net.MalformedURLException;

@RestController
@RequestMapping("/reporting/permalink")
public class PermalinkController {

	@Autowired
	private IPermalinkAppService _permalinkAppService;

	@Autowired
	private IReportuserAppService _reportuserAppService;

	@Autowired
	private IReportAppService _reportAppService;
	
	@Autowired
	private IDashboarduserAppService _dashboarduserAppService;
	
	@Autowired
	private IDashboardAppService _dashboardAppService;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppServiceExtended")
	private I[=AuthenticationTable]AppServiceExtended _[=AuthenticationTable?uncap_first]AppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;


	public PermalinkController(IPermalinkAppService permalinkAppService, IReportuserAppService reportuserAppService,IReportAppService reportAppService,
			LoggingHelper helper) {
		super();
		this._permalinkAppService = permalinkAppService;
		this.logHelper = helper;
	}

	@RequestMapping(method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<CreatePermalinkOutput> create(@RequestBody @Valid CreatePermalinkInput permalink) {

		[=AuthenticationTable] [=AuthenticationTable?uncap_first] = _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		
		if(permalink.getResource() == "report") {
			FindReportByIdOutput report = _reportAppService.findById(Long.valueOf(permalink.getResourceId()));
			if(report == null) {
				throw new EntityNotFoundException(String.format("There does not exist a report with a id=%s", permalink.getResourceId()));
			}
			
			FindReportuserByIdOutput reportuser = _reportuserAppService.findById(new ReportuserId(Long.valueOf(permalink.getResourceId()), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));

            <#if (AuthenticationType!="none" && !UserInput??)>
            if(report.getOwnerId() != user.getId() &&  reportuser == null) {
            <#elseif AuthenticationType!="none" && UserInput??>
            if(<#list PrimaryKeys as key,value>report.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]() <#sep>&& </#list>&&  reportuser == null) {
            </#if>
				logHelper.getLogger().error(String.format("You do not have access to the report with a id=%s", permalink.getResourceId()));
				throw new EntityNotFoundException(
						String.format("You do not have access to the report with a id=%s", permalink.getResourceId()));
			}
		}
		
		if(permalink.getResource() == "dashboard") {
			FindDashboardByIdOutput dashboard = _dashboardAppService.findById(Long.valueOf(permalink.getResourceId()));
			if(dashboard == null) {
				throw new EntityNotFoundException(String.format("There does not exist a dashboard with a id=%s", permalink.getResourceId()));
			}
			
			FindDashboarduserByIdOutput dashboarduser = _dashboarduserAppService.findById(new DashboarduserId(Long.valueOf(permalink.getResourceId()), <#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=AuthenticationTable?uncap_first].get[=key?cap_first]()<#sep>,</#list></#if>));
			
			<#if (AuthenticationType!="none" && !UserInput??)>
            if(dashboard.getOwnerId() != user.getId() &&  dashboarduser == null) {
            <#elseif AuthenticationType!="none" && UserInput??>
            if(<#list PrimaryKeys as key,value>dashboard.getOwner[=key?cap_first]() != [=AuthenticationTable?uncap_first].get[=key?cap_first]() <#sep> && </#list> &&  dashboarduser == null) {
            </#if>
				logHelper.getLogger().error(String.format("You do not have access to the dashboard with a id=%s", permalink.getResourceId()));
				throw new EntityNotFoundException(
						String.format("You do not have access to the dashboard with a id=%s", permalink.getResourceId()));
			}
		}
		CreatePermalinkOutput output=_permalinkAppService.create(permalink);
		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete permalink ------------
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE, consumes = {"application/json"})
	public void delete(@PathVariable UUID id) {
		
		FindPermalinkByIdOutput output = _permalinkAppService.findById(id);
		if(output == null) {
				throw new EntityNotFoundException(String.format("There does not exist a permalink with a id=%s", id));
		}
		
		_permalinkAppService.delete(id);
	}

	// ------------ Update permalink ------------
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<UpdatePermalinkOutput> update(@PathVariable UUID id, @RequestBody @Valid UpdatePermalinkInput permalink) {
		
		FindPermalinkByIdOutput currentPermalink = _permalinkAppService.findById(id);
		if(currentPermalink == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Permalink with id=%snot found.", id));
		}
		
		permalink.setVersiono(currentPermalink.getVersiono());
		return new ResponseEntity(_permalinkAppService.update(id,permalink), HttpStatus.OK);
	}
	
	@RequestMapping(value = "/{id}", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindPermalinkByIdOutput> findById(@PathVariable UUID id) {
		
		FindPermalinkByIdOutput output = _permalinkAppService.findById(id);
		if(output == null) {
			throw new EntityNotFoundException(String.format("There does not exist a permalink with a id=%s", id));
		}
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

	@RequestMapping(method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return ResponseEntity.ok(_permalinkAppService.find(searchCriteria,Pageable));
	}


}

