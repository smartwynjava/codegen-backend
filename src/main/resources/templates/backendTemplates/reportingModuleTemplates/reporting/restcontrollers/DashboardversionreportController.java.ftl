package [=PackageName].restcontrollers;

import java.time.*;
import java.util.List;
import java.util.Optional;
import java.math.BigInteger;
import java.math.BigDecimal;
import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.security.access.prepost.PreAuthorize;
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

import [=PackageName].domain.dashboardversionreport.DashboardversionreportId;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchUtils;
import [=CommonModulePackage].search.OffsetBasedPageRequest;
import [=PackageName].application.dashboardversionreport.IDashboardversionreportAppService;
import [=PackageName].application.dashboardversionreport.dto.*;
import java.net.MalformedURLException;

@RestController
@RequestMapping("/reporting/reportdashboard")
public class DashboardversionreportController {

	@Autowired
	@Qualifier("dashboardversionreportAppService")
	private IDashboardversionreportAppService _reportdashboardAppService;

	@Autowired
	private Environment env;

	public DashboardversionreportController(IDashboardversionreportAppService reportdashboardAppService) {
		super();
		this._reportdashboardAppService = reportdashboardAppService;
		
	}

	@PreAuthorize("hasAnyAuthority('REPORTDASHBOARDENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<CreateDashboardversionreportOutput> create(@RequestBody @Valid CreateDashboardversionreportInput reportdashboard) {
		CreateDashboardversionreportOutput output=_reportdashboardAppService.create(reportdashboard);
		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	// ------------ Delete reportdashboard ------------
	@PreAuthorize("hasAnyAuthority('REPORTDASHBOARDENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE, consumes = {"application/json"})
	public void delete(@PathVariable String id) {
		
		DashboardversionreportId reportdashboardid =_reportdashboardAppService.parseReportdashboardKey(id);
		if(reportdashboardid == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}

		FindDashboardversionreportByIdOutput output = _reportdashboardAppService.findById(reportdashboardid);
		if(output == null) {
			throw new EntityNotFoundException(String.format("There does not exist a reportdashboard with a id=%s", id));
		}
		
		_reportdashboardAppService.delete(reportdashboardid);
	}

	// ------------ Update reportdashboard ------------
	@PreAuthorize("hasAnyAuthority('REPORTDASHBOARDENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<UpdateDashboardversionreportOutput> update(@PathVariable String id, @RequestBody @Valid UpdateDashboardversionreportInput reportdashboard) {
		
		DashboardversionreportId reportdashboardid =_reportdashboardAppService.parseReportdashboardKey(id);
		if(reportdashboardid == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}
		
		FindDashboardversionreportByIdOutput currentReportdashboard = _reportdashboardAppService.findById(reportdashboardid);
		if(currentReportdashboard == null) {
			throw new EntityNotFoundException(String.format("Unable to update. Reportdashboard with id=%s not found.", id));
		}
		
		reportdashboard.setVersiono(currentReportdashboard.getVersiono());
		return new ResponseEntity<>(_reportdashboardAppService.update(reportdashboardid,reportdashboard), HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('REPORTDASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<FindDashboardversionreportByIdOutput> findById(@PathVariable String id) {
		
		DashboardversionreportId reportdashboardid =_reportdashboardAppService.parseReportdashboardKey(id);
		if(reportdashboardid == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}
		
		FindDashboardversionreportByIdOutput output = _reportdashboardAppService.findById(reportdashboardid);
		if(output == null) {
			throw new EntityNotFoundException("Not found");
		}

		return new ResponseEntity<>(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REPORTDASHBOARDENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<List<FindDashboardversionreportByIdOutput>>  find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws EntityNotFoundException, MalformedURLException {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return new ResponseEntity<>(_reportdashboardAppService.find(searchCriteria,Pageable), HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('REPORTDASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/dashboard", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<GetDashboardversionOutput> getDashboard(@PathVariable String id) {
		
		DashboardversionreportId reportdashboardid =_reportdashboardAppService.parseReportdashboardKey(id);
		if(reportdashboardid == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}
		
		GetDashboardversionOutput output= _reportdashboardAppService.getDashboard(reportdashboardid);
		if(output == null) {
			throw new EntityNotFoundException("Not found");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('REPORTDASHBOARDENTITY_READ')")
	@RequestMapping(value = "/{id}/report", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<GetReportOutput> getReport(@PathVariable String id) {
		
		DashboardversionreportId reportdashboardid =_reportdashboardAppService.parseReportdashboardKey(id);
		if(reportdashboardid == null) {
			throw new EntityNotFoundException(String.format("Invalid id=%s", id));
		}
		
		GetReportOutput output= _reportdashboardAppService.getReport(reportdashboardid);
		if(output == null) {
			throw new EntityNotFoundException("Not found");
		}
		
		return new ResponseEntity<>(output, HttpStatus.OK);
	}
	
}

