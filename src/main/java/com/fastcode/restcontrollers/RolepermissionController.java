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
import com.fastcode.domain.model.RolepermissionId;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.application.authorization.rolepermission.IRolepermissionAppService;
import com.fastcode.application.authorization.rolepermission.dto.*;
import com.fastcode.application.authorization.user.IUserAppService;

@RestController
@RequestMapping("/rolepermission")
@SuppressWarnings({"rawtypes", "unchecked"})
public class RolepermissionController {

	@Autowired
	private IRolepermissionAppService _rolepermissionAppService;

	@Autowired
	private IUserAppService _userAppService;
	
	@Autowired
	private Environment env;

	public RolepermissionController(IRolepermissionAppService rolepermissionAppService) {
		super();
		this._rolepermissionAppService = rolepermissionAppService;
	}

	@PreAuthorize("hasAnyAuthority('ROLEPERMISSIONENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateRolepermissionOutput> create(@RequestBody @Valid CreateRolepermissionInput rolepermission) {
		UserEntity loggedInUser = _userAppService.getUser();
		rolepermission.setTenantId(loggedInUser.getOrganization().getId());
		CreateRolepermissionOutput output=_rolepermissionAppService.create(rolepermission);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete rolepermission ------------
	@PreAuthorize("hasAnyAuthority('ROLEPERMISSIONENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		RolepermissionId rolepermissionId =_rolepermissionAppService.parseRolepermissionKey(id);
		Optional.ofNullable(rolepermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindRolepermissionByIdOutput output = _rolepermissionAppService.findByIdAndTenantId(rolepermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a rolepermission with a id=%s", id)));

		_rolepermissionAppService.delete(rolepermissionId, loggedInUser.getOrganization().getId());
	}

	// ------------ Update rolepermission ------------
	@PreAuthorize("hasAnyAuthority('ROLEPERMISSIONENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateRolepermissionOutput> update(@PathVariable String id, @RequestBody @Valid UpdateRolepermissionInput rolepermission) {
		RolepermissionId rolepermissionId =_rolepermissionAppService.parseRolepermissionKey(id);
		Optional.ofNullable(rolepermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindRolepermissionByIdOutput currentRolepermission = _rolepermissionAppService.findByIdAndTenantId(rolepermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentRolepermission).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Rolepermission with id=%s not found.", id)));

        rolepermission.setVersion(currentRolepermission.getVersion());
        rolepermission.setTenantId(loggedInUser.getOrganization().getId());
		return new ResponseEntity(_rolepermissionAppService.update(rolepermissionId,rolepermission), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('ROLEPERMISSIONENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindRolepermissionByIdOutput> findById(@PathVariable String id) {
		RolepermissionId rolepermissionId =_rolepermissionAppService.parseRolepermissionKey(id);
		Optional.ofNullable(rolepermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		FindRolepermissionByIdOutput output = _rolepermissionAppService.findByIdAndTenantId(rolepermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('ROLEPERMISSIONENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }
		
		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return ResponseEntity.ok(_rolepermissionAppService.find(searchCriteria,Pageable));
	}

	@PreAuthorize("hasAnyAuthority('ROLEPERMISSIONENTITY_READ')")
	@RequestMapping(value = "/{id}/permission", method = RequestMethod.GET)
	public ResponseEntity<GetPermissionOutput> getPermission(@PathVariable String id) {
		
		RolepermissionId rolepermissionId =_rolepermissionAppService.parseRolepermissionKey(id);
		Optional.ofNullable(rolepermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));
		
		UserEntity loggedInUser = _userAppService.getUser();
		GetPermissionOutput output= _rolepermissionAppService.getPermission(rolepermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('ROLEPERMISSIONENTITY_READ')")
	@RequestMapping(value = "/{id}/role", method = RequestMethod.GET)
	public ResponseEntity<GetRoleOutput> getRole(@PathVariable String id) {
		
		RolepermissionId rolepermissionId =_rolepermissionAppService.parseRolepermissionKey(id);
		Optional.ofNullable(rolepermissionId).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s", id)));

		UserEntity loggedInUser = _userAppService.getUser();
		GetRoleOutput output= _rolepermissionAppService.getRole(rolepermissionId, loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}


}

