package com.fastcode.restcontrollers;

import java.util.Optional;

import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;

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

import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.UserroleId;
import com.fastcode.security.JWTAppService;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.application.authorization.userrole.IUserroleAppService;
import com.fastcode.application.authorization.userrole.dto.*;
import com.fastcode.application.authorization.userrole.dto.GetRoleOutput;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.*;

@RestController
@RequestMapping("/userrole")
@SuppressWarnings({"rawtypes", "unchecked"})
public class UserroleController {

	@Autowired
	private IUserroleAppService _userroleAppService;
    
    @Autowired
	private IUserAppService  _userAppService;
	 
	@Autowired
 	private JWTAppService _jwtAppService;

	@Autowired
	private Environment env;
	
	 public UserroleController(IUserroleAppService userroleAppService, IUserAppService userAppService,
			 JWTAppService jwtAppService) {
		super();
		this._userroleAppService = userroleAppService;
		this._userAppService = userAppService;
		this._jwtAppService = jwtAppService;
	}

    @PreAuthorize("hasAnyAuthority('USERROLEENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateUserroleOutput> create(@RequestBody @Valid CreateUserroleInput userrole) {
    	UserEntity loggedInUser = _userAppService.getUser();
    	userrole.setTenantId(loggedInUser.getOrganization().getId());
    	CreateUserroleOutput output=_userroleAppService.create(userrole);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));

		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(output.getUserId(),loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(),loggedInUser.getOrganization().getId());  
	
		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete userrole ------------
	@PreAuthorize("hasAnyAuthority('USERROLEENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		
		UserroleId userroleid =_userroleAppService.parseUserroleKey(id);
		Optional.ofNullable(userroleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindUserroleByIdOutput output = _userroleAppService.findByIdAndTenantId(userroleid, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a userrole with a id=%s", id)));
		
		_userroleAppService.delete(userroleid, loggedInUser.getOrganization().getId());
		 
	  	FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(output.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(),loggedInUser.getOrganization().getId());  
    }
	
	// ------------ Update userrole ------------
	@PreAuthorize("hasAnyAuthority('USERROLEENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateUserroleOutput> update(@PathVariable String id, @RequestBody @Valid UpdateUserroleInput userrole) {
		
		UserroleId userroleid =_userroleAppService.parseUserroleKey(id);
		Optional.ofNullable(userroleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindUserroleByIdOutput currentUserrole = _userroleAppService.findByIdAndTenantId(userroleid, loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentUserrole).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Userrole with id=%s not found.", id)));
	
		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(currentUserrole.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(), loggedInUser.getOrganization().getId());  
		
		userrole.setVersion(currentUserrole.getVersion());
		userrole.setTenantId(loggedInUser.getOrganization().getId());
		return new ResponseEntity(_userroleAppService.update(userroleid,userrole), HttpStatus.OK);
	}

    @PreAuthorize("hasAnyAuthority('USERROLEENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindUserroleByIdOutput> findById(@PathVariable String id) {
		
    	UserroleId userroleid =_userroleAppService.parseUserroleKey(id);
		Optional.ofNullable(userroleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindUserroleByIdOutput output = _userroleAppService.findByIdAndTenantId(userroleid, loggedInUser.getOrganization().getId());
		Optional.ofNullable(userroleid).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}
    
    @PreAuthorize("hasAnyAuthority('USERROLEENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		
    	if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		
		return ResponseEntity.ok(_userroleAppService.find(searchCriteria,Pageable));
	}
	
	@PreAuthorize("hasAnyAuthority('USERROLEENTITY_READ')")
	@RequestMapping(value = "/{id}/user", method = RequestMethod.GET)
	public ResponseEntity<GetUserOutput> getUser(@PathVariable String id) {
		
		UserroleId userroleid =_userroleAppService.parseUserroleKey(id);
		Optional.ofNullable(userroleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		GetUserOutput output= _userroleAppService.getUser(userroleid, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Users not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('USERROLEENTITY_READ')")
	@RequestMapping(value = "/{id}/role", method = RequestMethod.GET)
	public ResponseEntity<GetRoleOutput> getRole(@PathVariable String id) {
		
		UserroleId userroleid =_userroleAppService.parseUserroleKey(id);
		Optional.ofNullable(userroleid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		GetRoleOutput output= _userroleAppService.getRole(userroleid, loggedInUser.getOrganization().getId());
		Optional.ofNullable(userroleid).orElseThrow(() -> new EntityNotFoundException(String.format("Role not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

}

