package [=PackageName].restcontrollers;

import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;
import java.util.Optional;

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
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.model.[=AuthenticationTable]Id;
</#if>
import [=PackageName].domain.model.[=AuthenticationTable]roleId;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchUtils;
import [=CommonModulePackage].application.OffsetBasedPageRequest;
import [=CommonModulePackage].domain.EmptyJsonResponse;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleAppService;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.dto.*;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.dto.GetRoleOutput;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppService;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case].dto.*;
import [=CommonModulePackage].logging.LoggingHelper;

@RestController
@RequestMapping("/[=AuthenticationTable?uncap_first]role")
public class [=AuthenticationTable]roleController {

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]roleAppService")
	private I[=AuthenticationTable]roleAppService _[=AuthenticationTable?uncap_first]roleAppService;
    
    @Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppService")
	private I[=AuthenticationTable]AppService  _[=AuthenticationTable?uncap_first]AppService;

	@Autowired
	private LoggingHelper logHelper;
	<#if AuthenticationType != "oidc">
	 
	@Autowired
 	private JWTAppService _jwtAppService;
 	</#if>

	@Autowired
	private Environment env;
	
	 public [=AuthenticationTable]roleController(I[=AuthenticationTable]roleAppService [=AuthenticationTable?uncap_first]roleAppService, I[=AuthenticationTable]AppService [=AuthenticationTable?uncap_first]AppService,
			 <#if AuthenticationType != "oidc">JWTAppService jwtAppService,</#if> LoggingHelper helper) {
		super();
		this._[=AuthenticationTable?uncap_first]roleAppService = [=AuthenticationTable?uncap_first]roleAppService;
		this._[=AuthenticationTable?uncap_first]AppService = [=AuthenticationTable?uncap_first]AppService;
		<#if AuthenticationType != "oidc">
		this._jwtAppService = jwtAppService;
		</#if>
		this.logHelper = helper;
	}

    @PreAuthorize("hasAnyAuthority('[=AuthenticationTable?upper_case]ROLEENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<Create[=AuthenticationTable]roleOutput> create(@RequestBody @Valid Create[=AuthenticationTable]roleInput [=AuthenticationTable?uncap_first]role) {
		
		Create[=AuthenticationTable]roleOutput output=_[=AuthenticationTable?uncap_first]roleAppService.create([=AuthenticationTable?uncap_first]role);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));
	
		<#if AuthenticationType != "oidc">
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] =_[=AuthenticationTable?uncap_first]AppService.findById(<#if (AuthenticationType!="none" && !UserInput??)>output.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>output.get[=AuthenticationTable][=key?cap_first](),<#else>output.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		_jwtAppService.deleteAllUserTokens(found[=AuthenticationTable].get<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>UserName</#if></#if>());  
		</#if>
	
		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete [=AuthenticationTable?uncap_first]role ------------
	@PreAuthorize("hasAnyAuthority('[=AuthenticationTable?upper_case]ROLEENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		
		[=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleid =_[=AuthenticationTable?uncap_first]roleAppService.parse[=AuthenticationTable]roleKey(id);
		Optional.ofNullable([=AuthenticationTable?uncap_first]roleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
	
		Find[=AuthenticationTable]roleByIdOutput output = _[=AuthenticationTable?uncap_first]roleAppService.findById([=AuthenticationTable?uncap_first]roleid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a [=AuthenticationTable?uncap_first]role with a id=%s", id)));
	
		 _[=AuthenticationTable?uncap_first]roleAppService.delete([=AuthenticationTable?uncap_first]roleid);
	     <#if AuthenticationType != "oidc">
	     
	  	Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] =_[=AuthenticationTable?uncap_first]AppService.findById(<#if (AuthenticationType!="none" && !UserInput??)>output.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>output.get[=AuthenticationTable][=key?cap_first](),<#else>output.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		 _jwtAppService.deleteAllUserTokens(found[=AuthenticationTable].get<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>UserName</#if></#if>());  
		</#if>
    }
	
	// ------------ Update [=AuthenticationTable?uncap_first]role ------------
	@PreAuthorize("hasAnyAuthority('[=AuthenticationTable?upper_case]ROLEENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<Update[=AuthenticationTable]roleOutput> update(@PathVariable String id, @RequestBody @Valid Update[=AuthenticationTable]roleInput [=AuthenticationTable?uncap_first]role) {
		
		[=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleid =_[=AuthenticationTable?uncap_first]roleAppService.parse[=AuthenticationTable]roleKey(id);
		Optional.ofNullable([=AuthenticationTable?uncap_first]roleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
	
		Find[=AuthenticationTable]roleByIdOutput current[=AuthenticationTable]role = _[=AuthenticationTable?uncap_first]roleAppService.findById([=AuthenticationTable?uncap_first]roleid);
		Optional.ofNullable(current[=AuthenticationTable]role).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. [=AuthenticationTable]role with id=%s not found.", id)));
	
	    <#if AuthenticationType != "oidc">
		Find[=AuthenticationTable]ByIdOutput found[=AuthenticationTable] =_[=AuthenticationTable?uncap_first]AppService.findById(<#if (AuthenticationType!="none" && !UserInput??)>current[=AuthenticationTable]role.get[=AuthenticationTable]Id()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>current[=AuthenticationTable]role.get[=AuthenticationTable][=key?cap_first](),<#else>current[=AuthenticationTable]role.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		_jwtAppService.deleteAllUserTokens(found[=AuthenticationTable].get<#if AuthenticationType!= "none"><#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>UserName</#if></#if>());  
		
		</#if>
		
		[=AuthenticationTable?uncap_first]role.setVersiono(current[=AuthenticationTable]role.getVersiono());
    	
		return new ResponseEntity(_[=AuthenticationTable?uncap_first]roleAppService.update([=AuthenticationTable?uncap_first]roleid,[=AuthenticationTable?uncap_first]role), HttpStatus.OK);
	}

    @PreAuthorize("hasAnyAuthority('[=AuthenticationTable?upper_case]ROLEENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<Find[=AuthenticationTable]roleByIdOutput> findById(@PathVariable String id) {
		[=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleid =_[=AuthenticationTable?uncap_first]roleAppService.parse[=AuthenticationTable]roleKey(id);
		Optional.ofNullable([=AuthenticationTable?uncap_first]roleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
	
		Find[=AuthenticationTable]roleByIdOutput output = _[=AuthenticationTable?uncap_first]roleAppService.findById([=AuthenticationTable?uncap_first]roleid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}
    
    @PreAuthorize("hasAnyAuthority('[=AuthenticationTable?upper_case]ROLEENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		
		return ResponseEntity.ok(_[=AuthenticationTable?uncap_first]roleAppService.find(searchCriteria,Pageable));
	}
	
	@PreAuthorize("hasAnyAuthority('[=AuthenticationTable?upper_case]ROLEENTITY_READ')")
	@RequestMapping(value = "/{id}/[=AuthenticationTable?uncap_first]", method = RequestMethod.GET)
	public ResponseEntity<Get[=AuthenticationTable]Output> get[=AuthenticationTable](@PathVariable String id) {
		
		[=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleid =_[=AuthenticationTable?uncap_first]roleAppService.parse[=AuthenticationTable]roleKey(id);
		Optional.ofNullable([=AuthenticationTable?uncap_first]roleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		Get[=AuthenticationTable]Output output= _[=AuthenticationTable?uncap_first]roleAppService.get[=AuthenticationTable]([=AuthenticationTable?uncap_first]roleid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('[=AuthenticationTable?upper_case]ROLEENTITY_READ')")
	@RequestMapping(value = "/{id}/role", method = RequestMethod.GET)
	public ResponseEntity<GetRoleOutput> getRole(@PathVariable String id) {
		
		[=AuthenticationTable]roleId [=AuthenticationTable?uncap_first]roleid =_[=AuthenticationTable?uncap_first]roleAppService.parse[=AuthenticationTable]roleKey(id);
	    Optional.ofNullable([=AuthenticationTable?uncap_first]roleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		GetRoleOutput output= _[=AuthenticationTable?uncap_first]roleAppService.getRole([=AuthenticationTable?uncap_first]roleid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

}

