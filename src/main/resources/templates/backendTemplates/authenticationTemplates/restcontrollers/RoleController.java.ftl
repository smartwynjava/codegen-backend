package [=PackageName].restcontrollers;

import [=PackageName].application.authorization.rolepermission.IRolepermissionAppService;
import [=PackageName].application.authorization.rolepermission.dto.FindRolepermissionByIdOutput;
<#if (AuthenticationType == "database" || UserOnly)>
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.dto.Find[=AuthenticationTable]roleByIdOutput;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleAppService;
</#if>
import [=PackageName].application.authorization.role.IRoleAppService;
import [=PackageName].application.authorization.role.dto.*;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchUtils;
import [=CommonModulePackage].application.OffsetBasedPageRequest;
import [=CommonModulePackage].domain.EmptyJsonResponse;
import [=CommonModulePackage].logging.LoggingHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/role")
public class RoleController {
    <#if (AuthenticationType == "database" || UserOnly)>
    
    @Autowired
    @Qualifier("[=AuthenticationTable?uncap_first]roleAppService")
	private I[=AuthenticationTable]roleAppService  _[=AuthenticationTable?uncap_first]roleAppService;
	</#if>
	
	@Autowired
	@Qualifier("roleAppService")
	private IRoleAppService _roleAppService;
    
    @Autowired
    @Qualifier("rolepermissionAppService")
	private IRolepermissionAppService  _rolepermissionAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;
	
	public RoleController(@Qualifier("roleAppService")IRoleAppService appService, LoggingHelper helper,<#if (AuthenticationType == "database" || UserOnly)>I[=AuthenticationTable]roleAppService [=AuthenticationTable?uncap_first]roleAppService,</#if>IRolepermissionAppService rolepermissionAppService) {
		
		this._roleAppService= appService;
		this.logHelper = helper;
		<#if (AuthenticationType == "database" || UserOnly)>
		this._[=AuthenticationTable?uncap_first]roleAppService = [=AuthenticationTable?uncap_first]roleAppService;
		</#if>
		this._rolepermissionAppService = rolepermissionAppService;
	}

   <#if AuthenticationType == "database" || UserOnly>
    // CRUD Operations
    // ------------ Create a role ------------
    @PreAuthorize("hasAnyAuthority('ROLEENTITY_CREATE')")
    @RequestMapping(method = RequestMethod.POST)
    public ResponseEntity<CreateRoleOutput> create(@RequestBody @Valid CreateRoleInput role) {

        FindRoleByNameOutput foundRole = _roleAppService.findByRoleName(role.getName());

        if (foundRole != null) {
            logHelper.getLogger().error("There already exists a role with name=%s", role.getName());
            throw new EntityExistsException(
                    String.format("There already exists a role with name=%s", role.getName()));
        }

        CreateRoleOutput output=_roleAppService.create(role);
		
		return new ResponseEntity(output, HttpStatus.OK);
    }

    // ------------ Delete role ------------
    @PreAuthorize("hasAnyAuthority('ROLEENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
	
    	FindRoleByIdOutput output = _roleAppService.findById(Long.valueOf(id));
    	Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a role with a id=%s", id)));
		
   	 	_roleAppService.delete(Long.valueOf(id));
    }
    
    // ------------ Update role ------------
    @PreAuthorize("hasAnyAuthority('ROLEENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateRoleOutput> update(@PathVariable String id, @RequestBody @Valid UpdateRoleInput role) {
    	
    	FindRoleByIdOutput currentRole = _roleAppService.findById(Long.valueOf(id));
		Optional.ofNullable(currentRole).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Role with id=%s not found.", id)));
		
		FindRoleByNameOutput foundRole = _roleAppService.findByRoleName(role.getName());

		if (foundRole != null && foundRole.getId() != role.getId()) {
			logHelper.getLogger().error("There already exists a role with a name=%s", role.getName());
			throw new EntityExistsException(
					String.format("There already exists a role with a name=%s", role.getName()));
		}
		
		role.setVersiono(currentRole.getVersiono());
		
    	return new ResponseEntity(_roleAppService.update(Long.valueOf(id),role), HttpStatus.OK);
	}
	</#if>

    @PreAuthorize("hasAnyAuthority('ROLEENTITY_READ')")
    @RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindRoleByIdOutput> findById(@PathVariable String id) {
	
    	FindRoleByIdOutput output = _roleAppService.findById(Long.valueOf(id));
    	Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

    @PreAuthorize("hasAnyAuthority('ROLEENTITY_READ')")
    @RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		
		List<FindRoleByIdOutput> roles = _roleAppService.find(searchCriteria, Pageable);
 		return ResponseEntity.ok(roles);
	}
	
	<#if (AuthenticationType == "database" || UserOnly)>
	@PreAuthorize("hasAnyAuthority('ROLEENTITY_READ')")
	@RequestMapping(value = "/{roleid}/[=AuthenticationTable?uncap_first]roles", method = RequestMethod.GET)
	public ResponseEntity get[=AuthenticationTable]roles(@PathVariable String roleid, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort)throws Exception {
   		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		Map<String,String> joinColDetails=_roleAppService.parse[=AuthenticationTable]rolesJoinColumn(roleid);
		Optional.ofNullable(joinColDetails).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid Join Column")));
		
		searchCriteria.setJoinColumns(joinColDetails);
		
    	List<Find[=AuthenticationTable]roleByIdOutput> output = _[=AuthenticationTable?uncap_first]roleAppService.find(searchCriteria,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	} 
	</#if>
	
	@PreAuthorize("hasAnyAuthority('ROLEENTITY_READ')")
    @RequestMapping(value = "/{roleid}/rolepermissions", method = RequestMethod.GET)
	public ResponseEntity getRolepermissions(@PathVariable String roleid, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort)throws Exception {
   		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }
	
		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		Map<String,String> joinColDetails=_roleAppService.parseRolepermissionsJoinColumn(roleid);
		Optional.ofNullable(joinColDetails).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid Join Column")));
		
		searchCriteria.setJoinColumns(joinColDetails);
		
    	List<FindRolepermissionByIdOutput> output = _rolepermissionAppService.find(searchCriteria,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}   

}