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
import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.security.JWTAppService;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.applicationuser.IApplicationuserAppService;
import com.fastcode.application.applicationuser.dto.*;
import com.fastcode.application.authorization.user.dto.*;
import com.fastcode.commons.logging.LoggingHelper;

@RestController
@RequestMapping("/applicationuser")
@SuppressWarnings({"rawtypes", "unchecked"})
public class ApplicationuserController {

	@Autowired
	private IApplicationuserAppService _applicationuserAppService;

	@Autowired
	private IUserAppService _userAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private JWTAppService _jwtAppService;

	@Autowired
	private Environment env;

	public ApplicationuserController(IApplicationuserAppService applicationuserAppService, IUserAppService userAppService,
			JWTAppService jwtAppService, LoggingHelper helper) {

		this._applicationuserAppService = applicationuserAppService;
		this._userAppService = userAppService;
		this._jwtAppService = jwtAppService;
		this.logHelper = helper;
	}

	@PreAuthorize("hasAnyAuthority('APPLICATIONUSERENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateApplicationuserOutput> create(@RequestBody @Valid CreateApplicationuserInput applicationuser) {
		
		CreateApplicationuserOutput output=_applicationuserAppService.create(applicationuser);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));
	
		UserEntity loggedInUser = _userAppService.getUser();
		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(output.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(),loggedInUser.getOrganization().getId());  

		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete userrapplication ------------
	@PreAuthorize("hasAnyAuthority('APPLICATIONUSERENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		
		ApplicationuserId applicationuserId =_applicationuserAppService.parseApplicationuserKey(id);
		Optional.ofNullable(applicationuserId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		FindApplicationuserByIdOutput output = _applicationuserAppService.findById(applicationuserId);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a applicationuser with a id=%s", id)));
		
		_applicationuserAppService.delete(applicationuserId);

		UserEntity loggedInUser = _userAppService.getUser();
		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(output.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(),loggedInUser.getOrganization().getId());  
	}

	// ------------ Update applicationuser ------------
	@PreAuthorize("hasAnyAuthority('APPLICATIONUSERENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateApplicationuserOutput> update(@PathVariable String id, @RequestBody @Valid UpdateApplicationuserInput applicationuser) {
		
		ApplicationuserId applicationuserId =_applicationuserAppService.parseApplicationuserKey(id);
		Optional.ofNullable(applicationuserId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		FindApplicationuserByIdOutput currentApplicationuser = _applicationuserAppService.findById(applicationuserId);
		Optional.ofNullable(currentApplicationuser).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Applicationuser with id=%s not found.", id)));
		
		UserEntity loggedInUser = _userAppService.getUser();
		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(currentApplicationuser.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(), loggedInUser.getOrganization().getId());  

		applicationuser.setVersion(currentApplicationuser.getVersion());
		return new ResponseEntity(_applicationuserAppService.update(applicationuserId,applicationuser), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('APPLICATIONUSERENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindApplicationuserByIdOutput> findById(@PathVariable String id) {
		
		ApplicationuserId applicationuserId =_applicationuserAppService.parseApplicationuserKey(id);
		Optional.ofNullable(applicationuserId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		FindApplicationuserByIdOutput output = _applicationuserAppService.findById(applicationuserId);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('APPLICATIONUSERENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return ResponseEntity.ok(_applicationuserAppService.find(searchCriteria,Pageable));
	}

	@PreAuthorize("hasAnyAuthority('APPLICATIONUSERENTITY_READ')")
	@RequestMapping(value = "/{id}/user", method = RequestMethod.GET)
	public ResponseEntity<GetUserOutput> getUser(@PathVariable String id) {
		
		ApplicationuserId applicationuserId =_applicationuserAppService.parseApplicationuserKey(id);
		Optional.ofNullable(applicationuserId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		GetUserOutput output= _applicationuserAppService.getUser(applicationuserId);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('APPLICATIONUSERENTITY_READ')")
	@RequestMapping(value = "/{id}/application", method = RequestMethod.GET)
	public ResponseEntity<GetApplicationOutput> getApplication(@PathVariable String id) {
		
		ApplicationuserId applicationuserId =_applicationuserAppService.parseApplicationuserKey(id);
		Optional.ofNullable(applicationuserId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		GetApplicationOutput output= _applicationuserAppService.getApplication(applicationuserId);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}


}

