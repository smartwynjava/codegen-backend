package com.fastcode.restcontrollers;

import java.util.List;
import java.util.Map;
import java.util.Optional;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.coderworkspaceconfiguration.ICoderWorkspaceConfigurationAppService;
import com.fastcode.application.coderworkspaceconfiguration.dto.CreateCoderWorkspaceConfigurationInput;
import com.fastcode.application.coderworkspaceconfiguration.dto.CreateCoderWorkspaceConfigurationOutput;
import com.fastcode.application.coderworkspaceconfiguration.dto.FindCoderWorkspaceConfigurationByIdOutput;
import com.fastcode.application.coderworkspaceconfiguration.dto.UpdateCoderWorkspaceConfigurationInput;
import com.fastcode.application.coderworkspaceconfiguration.dto.UpdateCoderWorkspaceConfigurationOutput;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.UserEntity;

@RestController
@RequestMapping("/coderWorkspaceConfiguration")
@SuppressWarnings({"rawtypes", "unchecked"})
public class CoderWorkspaceConfigurationController {

	@Autowired
	private IUserAppService  _userService;
	
	@Autowired
	private ICoderWorkspaceConfigurationAppService coderWorkspaceConfigurationAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;

	public CoderWorkspaceConfigurationController(ICoderWorkspaceConfigurationAppService appService,LoggingHelper helper) {

		this.coderWorkspaceConfigurationAppService= appService;
		this.logHelper = helper;
	}

	// CRUD Operations
	// ------------ Create a coderWorkspaceConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERWORKSPACECONFIGURATIONENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateCoderWorkspaceConfigurationOutput> create(@RequestBody @Valid CreateCoderWorkspaceConfigurationInput coderWorkspaceConfig) {

		UserEntity loggedInUser = _userService.getUser();
		coderWorkspaceConfig.setTenantId(loggedInUser.getOrganization().getId());
		CreateCoderWorkspaceConfigurationOutput output = coderWorkspaceConfigurationAppService.create(coderWorkspaceConfig);

		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete coderWorkspaceConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERWORKSPACECONFIGURATIONENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderWorkspaceConfigurationByIdOutput output = coderWorkspaceConfigurationAppService.findById(Long.valueOf(id));
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a coderWorkspaceConfiguration with a id=%s", id)));
		
		coderWorkspaceConfigurationAppService.delete(Long.valueOf(id));
	}

	// ------------ Update coderWorkspaceConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERWORKSPACECONFIGURATIONENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateCoderWorkspaceConfigurationOutput> update(@PathVariable String id, @RequestBody @Valid UpdateCoderWorkspaceConfigurationInput coderWorkspaceConfig) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderWorkspaceConfigurationByIdOutput currentRole = coderWorkspaceConfigurationAppService.findById(Long.valueOf(id));
		Optional.ofNullable(currentRole).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. coderWorkspaceConfiguration with id=%s not found.", id)));
		
		coderWorkspaceConfig.setVersion(currentRole.getVersion());
		coderWorkspaceConfig.setTenantId(loggedInUser.getOrganization().getId());
		return new ResponseEntity(coderWorkspaceConfigurationAppService.update(Long.valueOf(id),coderWorkspaceConfig), HttpStatus.OK);
	}

	// ------------ Update coderWorkspaceConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERWORKSPACECONFIGURATIONENTITY_UPDATE')")
	@RequestMapping(method = RequestMethod.PUT)
	public ResponseEntity<UpdateCoderWorkspaceConfigurationOutput> update(@RequestBody @Valid UpdateCoderWorkspaceConfigurationInput coderWorkspaceConfig) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderWorkspaceConfigurationByIdOutput currentRole = coderWorkspaceConfigurationAppService.findById(loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentRole).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. coderWorkspaceConfiguration not found.")));
		
		coderWorkspaceConfig.setVersion(currentRole.getVersion());
		coderWorkspaceConfig.setTenantId(loggedInUser.getOrganization().getId());
		return new ResponseEntity(coderWorkspaceConfigurationAppService.update(loggedInUser.getOrganization().getId(),coderWorkspaceConfig), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('CODERWORKSPACECONFIGURATIONENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindCoderWorkspaceConfigurationByIdOutput> findById(@PathVariable String id) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderWorkspaceConfigurationByIdOutput output = coderWorkspaceConfigurationAppService.findById(Long.valueOf(id));
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a coderWorkspaceConfiguration with a id=%s", id)));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('CODERWORKSPACECONFIGURATIONENTITY_READ')")
	@RequestMapping(value = "/getCoderWorkspaceConfiguration", method = RequestMethod.GET)
	public ResponseEntity<FindCoderWorkspaceConfigurationByIdOutput> getCoderWorkspaceConfiguration() {
		
		UserEntity loggedInUser = _userService.getUser();
//		FindRoleByIdOutput output = coderWorkspaceConfigurationAppService.findById(Long.valueOf(id), loggedInUser.getOrganization().getId());
		FindCoderWorkspaceConfigurationByIdOutput output = coderWorkspaceConfigurationAppService.findById(loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a coderWorkspaceConfiguration")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

}
