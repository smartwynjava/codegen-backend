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
import com.fastcode.domain.model.UserpermissionId;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.security.JWTAppService;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.userpermission.IUserpermissionAppService;
import com.fastcode.application.authorization.userpermission.dto.*;
import com.fastcode.application.authorization.user.dto.*;

@RestController
@RequestMapping("/userpermission")
@SuppressWarnings({"rawtypes", "unchecked"})
public class UserpermissionController {

	@Autowired
	private IUserpermissionAppService _userpermissionAppService;

	@Autowired
	private IUserAppService _userAppService;

	@Autowired
	private JWTAppService _jwtAppService;

	@Autowired
	private Environment env;

	public UserpermissionController(IUserpermissionAppService userpermissionAppService, IUserAppService userAppService,
			JWTAppService jwtAppService) {

		this._userpermissionAppService = userpermissionAppService;
		this._userAppService = userAppService;
		this._jwtAppService = jwtAppService;
	}

	@PreAuthorize("hasAnyAuthority('USERPERMISSIONENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateUserpermissionOutput> create(@RequestBody @Valid CreateUserpermissionInput userpermission) {
		UserEntity loggedInUser = _userAppService.getUser();
		userpermission.setTenantId(loggedInUser.getOrganization().getId());
		CreateUserpermissionOutput output =_userpermissionAppService.create(userpermission);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));

		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(output.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(),loggedInUser.getOrganization().getId());  

		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete userrpermission ------------
	@PreAuthorize("hasAnyAuthority('USERPERMISSIONENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		
		UserpermissionId userpermissionId =_userpermissionAppService.parseUserpermissionKey(id);
		Optional.ofNullable(userpermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindUserpermissionByIdOutput output = _userpermissionAppService.findByIdAndTenantId(userpermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a userpermission with a id=%s", id)));

		_userpermissionAppService.delete(userpermissionId,loggedInUser.getOrganization().getId());

		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(output.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(),loggedInUser.getOrganization().getId());  
	}

	// ------------ Update userpermission ------------
	@PreAuthorize("hasAnyAuthority('USERPERMISSIONENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateUserpermissionOutput> update(@PathVariable String id, @RequestBody @Valid UpdateUserpermissionInput userpermission) {
		
		UserpermissionId userpermissionId =_userpermissionAppService.parseUserpermissionKey(id);
		Optional.ofNullable(userpermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindUserpermissionByIdOutput currentUserpermission = _userpermissionAppService.findByIdAndTenantId(userpermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentUserpermission).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Userpermission with id=%s not found.", id)));

		FindUserByIdOutput foundUser =_userAppService.findByIdAndTenantId(currentUserpermission.getUserId(), loggedInUser.getOrganization().getId());
		_jwtAppService.deleteAllUserTokens(foundUser.getUserName(),loggedInUser.getOrganization().getId());  

		userpermission.setVersion(currentUserpermission.getVersion());
		userpermission.setTenantId(loggedInUser.getOrganization().getId());
		return new ResponseEntity(_userpermissionAppService.update(userpermissionId,userpermission), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('USERPERMISSIONENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindUserpermissionByIdOutput> findById(@PathVariable String id) {
		
		UserpermissionId userpermissionId =_userpermissionAppService.parseUserpermissionKey(id);
		Optional.ofNullable(userpermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindUserpermissionByIdOutput output = _userpermissionAppService.findByIdAndTenantId(userpermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a userpermission with a id=%s", id)));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('USERPERMISSIONENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return ResponseEntity.ok(_userpermissionAppService.find(searchCriteria,Pageable));
	}

	@PreAuthorize("hasAnyAuthority('USERPERMISSIONENTITY_READ')")
	@RequestMapping(value = "/{id}/user", method = RequestMethod.GET)
	public ResponseEntity<GetUserOutput> getUser(@PathVariable String id) {
		
		UserpermissionId userpermissionId =_userpermissionAppService.parseUserpermissionKey(id);
		Optional.ofNullable(userpermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		GetUserOutput output= _userpermissionAppService.getUser(userpermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Users not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('USERPERMISSIONENTITY_READ')")
	@RequestMapping(value = "/{id}/permission", method = RequestMethod.GET)
	public ResponseEntity<GetPermissionOutput> GetPermission(@PathVariable String id) {
		
		UserpermissionId userpermissionId =_userpermissionAppService.parseUserpermissionKey(id);
		Optional.ofNullable(userpermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		GetPermissionOutput output= _userpermissionAppService.getPermission(userpermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Permissions not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

}

