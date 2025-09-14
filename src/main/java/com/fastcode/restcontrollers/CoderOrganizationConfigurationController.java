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
import com.fastcode.application.coderorganizationconfiguration.ICoderOrganizationConfigurationAppService;
import com.fastcode.application.coderorganizationconfiguration.dto.CreateCoderOrganizationConfigurationInput;
import com.fastcode.application.coderorganizationconfiguration.dto.CreateCoderOrganizationConfigurationOutput;
import com.fastcode.application.coderorganizationconfiguration.dto.FindCoderOrganizationConfigurationByIdOutput;
import com.fastcode.application.coderorganizationconfiguration.dto.UpdateCoderOrganizationConfigurationInput;
import com.fastcode.application.coderorganizationconfiguration.dto.UpdateCoderOrganizationConfigurationOutput;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.UserEntity;

@RestController
@RequestMapping("/coderOrganizationConfiguration")
@SuppressWarnings({"rawtypes", "unchecked"})
public class CoderOrganizationConfigurationController {

	@Autowired
	private IUserAppService  _userService;
	
	@Autowired
	private ICoderOrganizationConfigurationAppService coderOrganizationConfigurationAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;

	public CoderOrganizationConfigurationController(ICoderOrganizationConfigurationAppService appService,LoggingHelper helper) {

		this.coderOrganizationConfigurationAppService= appService;
		this.logHelper = helper;
	}

	// CRUD Operations
	// ------------ Create a coderOrganizationConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERORGANIZATIONCONFIGURATIONENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateCoderOrganizationConfigurationOutput> create(@RequestBody @Valid CreateCoderOrganizationConfigurationInput coderOrganizationConfig) {

		UserEntity loggedInUser = _userService.getUser();
		coderOrganizationConfig.setTenantId(loggedInUser.getOrganization().getId());
		CreateCoderOrganizationConfigurationOutput output = coderOrganizationConfigurationAppService.create(coderOrganizationConfig);

		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete coderOrganizationConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERORGANIZATIONCONFIGURATIONENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderOrganizationConfigurationByIdOutput output = coderOrganizationConfigurationAppService.findById(Long.valueOf(id));
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a coderOrganizationConfiguration with a id=%s", id)));
		
		coderOrganizationConfigurationAppService.delete(Long.valueOf(id));
	}

	// ------------ Update coderOrganizationConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERORGANIZATIONCONFIGURATIONENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateCoderOrganizationConfigurationOutput> update(@PathVariable String id, @RequestBody @Valid UpdateCoderOrganizationConfigurationInput coderOrganizationConfig) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderOrganizationConfigurationByIdOutput currentRole = coderOrganizationConfigurationAppService.findById(Long.valueOf(id));
		Optional.ofNullable(currentRole).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. coderOrganizationConfiguration with id=%s not found.", id)));
		
		coderOrganizationConfig.setVersion(currentRole.getVersion());
		coderOrganizationConfig.setTenantId(loggedInUser.getOrganization().getId());
		return new ResponseEntity(coderOrganizationConfigurationAppService.update(Long.valueOf(id),coderOrganizationConfig), HttpStatus.OK);
	}

	// ------------ Update coderOrganizationConfig ------------
	@PreAuthorize("hasAnyAuthority('CODERORGANIZATIONCONFIGURATIONENTITY_UPDATE')")
	@RequestMapping(method = RequestMethod.PUT)
	public ResponseEntity<UpdateCoderOrganizationConfigurationOutput> update(@RequestBody @Valid UpdateCoderOrganizationConfigurationInput coderOrganizationConfig) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderOrganizationConfigurationByIdOutput currentRole = coderOrganizationConfigurationAppService.findById(loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentRole).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. coderOrganizationConfiguration not found.")));
		
		coderOrganizationConfig.setVersion(currentRole.getVersion());
		coderOrganizationConfig.setTenantId(loggedInUser.getOrganization().getId());
		return new ResponseEntity(coderOrganizationConfigurationAppService.update(loggedInUser.getOrganization().getId(),coderOrganizationConfig), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('CODERORGANIZATIONCONFIGURATIONENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindCoderOrganizationConfigurationByIdOutput> findById(@PathVariable String id) {
		
		UserEntity loggedInUser = _userService.getUser();
		FindCoderOrganizationConfigurationByIdOutput output = coderOrganizationConfigurationAppService.findById(Long.valueOf(id));
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a coderOrganizationConfiguration with a id=%s", id)));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('CODERORGANIZATIONCONFIGURATIONENTITY_READ')")
	@RequestMapping(value = "/getCoderOrganizationConfiguration", method = RequestMethod.GET)
	public ResponseEntity<FindCoderOrganizationConfigurationByIdOutput> getCoderOrganizationConfiguration() {
		
		UserEntity loggedInUser = _userService.getUser();
//		FindRoleByIdOutput output = coderOrganizationConfigurationAppService.findById(Long.valueOf(id), loggedInUser.getOrganization().getId());
		FindCoderOrganizationConfigurationByIdOutput output = coderOrganizationConfigurationAppService.findById(loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a coderOrganizationConfiguration")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

}
