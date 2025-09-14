package com.fastcode.restcontrollers;

import com.fastcode.application.authorization.userpermission.IUserpermissionAppService;
import com.fastcode.application.authorization.userrole.IUserroleAppService;
import com.fastcode.application.authorization.userrole.dto.FindUserroleByIdOutput;
import com.fastcode.application.workspace.dto.FindWorkspaceByIdOutput;
import com.fastcode.application.authorization.userpermission.dto.FindUserpermissionByIdOutput;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.*;
import com.fastcode.security.JWTAppService;
import com.fastcode.security.SecurityUtils;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.commons.logging.LoggingHelper;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.servlet.http.HttpServletRequest;
import javax.validation.Valid;

@RestController
@RequestMapping("/user")
@SuppressWarnings({ "rawtypes", "unchecked" })
public class UserController {

	@Autowired
	private IUserAppService _userAppService;

	@Autowired
	private IUserpermissionAppService  _userpermissionAppService;

	@Autowired
	private IUserroleAppService  _userroleAppService;

	@Autowired
	private PasswordEncoder pEncoder;

	@Autowired
	private JWTAppService _jwtAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private SecurityUtils securityUtils;

	@Autowired
	private Environment env;

	public UserController(IUserAppService userAppService, IUserpermissionAppService userpermissionAppService,
			IUserroleAppService userroleAppService, PasswordEncoder pEncoder, JWTAppService jwtAppService, LoggingHelper logHelper) {
		super();
		this._userAppService = userAppService;
		this._userpermissionAppService = userpermissionAppService;
		this._userroleAppService = userroleAppService;
		this._jwtAppService = jwtAppService;
		this.pEncoder = pEncoder;
		this.logHelper = logHelper;
	}

	//	@PreAuthorize("hasAnyAuthority('USERENTITY_READ')")
	@RequestMapping(value = "/getProfile",method = RequestMethod.GET)
	public ResponseEntity<UserProfile> getProfile() {
		UserEntity user = _userAppService.getUser();
		FindUserByIdOutput currentuser = _userAppService.findByIdAndTenantId(user.getId(), user.getOrganization().getId());
		return new ResponseEntity(_userAppService.getProfile(currentuser), HttpStatus.OK);
	}

	// CRUD Operations
	// ------------ Create a user ------------
	@PreAuthorize("hasAnyAuthority('USERENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateUserOutput> create(@RequestBody @Valid CreateUserInput user, @RequestParam("clientUrl") String clientUrl) throws Exception {
		 
		UserEntity loggedInUser = _userAppService.getUser();
		FindUserByNameOutput foundUser = _userAppService.findByUserName(user.getUserName());

		if (foundUser != null) {
			logHelper.getLogger().error("There already exists a user with a name=%s", user.getUserName());
			throw new EntityExistsException(
					String.format("There already exists a user with a name=%s", user.getUserName()));
		}

		foundUser = _userAppService.findByEmailAddress(user.getEmailAddress());
		if (foundUser != null) {
			logHelper.getLogger().error("There already exists a user with a email=%s", user.getEmailAddress());
			throw new EntityExistsException(
					String.format("There already exists a user with a email=%s", user.getEmailAddress()));
		}

		if(_userAppService.checkGitAccountByGitUser(user.getGithubUsername(), user.getGitlabUsername()))
		{
			logHelper.getLogger().error("There already exists a git user with provided name");
			throw new EntityExistsException(
					String.format("There already exists a git user with provided name"));
		}

		user.setPassword(pEncoder.encode(user.getPassword()));
		user.setTenant(loggedInUser.getOrganization().getName());
		user.setIsEmailConfirmed(true);
		
		CreateUserOutput output=_userAppService.create(user, clientUrl);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete a user ------------
	@PreAuthorize("hasAnyAuthority('USERENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		UserEntity loggedInUser = _userAppService.getUser();
		FindUserByIdOutput existing = _userAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(existing).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a user with a id=%s", id)));

		_userAppService.delete(Long.valueOf(id), loggedInUser.getOrganization().getId());
	}

	// ------------ Update user ------------
	@PreAuthorize("hasAnyAuthority('USERENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateUserOutput> update(@PathVariable String id, @RequestBody @Valid UpdateUserInput user) {

		UserEntity loggedInUser = _userAppService.getUser();
		
		FindUserWithAllFieldsByIdOutput currentUser = _userAppService.findWithAllFieldsByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentUser).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. User with id=%s not found.", id)));

		FindUserByNameOutput foundUser = _userAppService.findByUserName(user.getUserName());

		if (foundUser != null && foundUser.getId() != user.getId()) {
			logHelper.getLogger().error("There already exists a user with a name=%s", user.getUserName());
			throw new EntityExistsException(
					String.format("There already exists a user with a name=%s", user.getUserName()));
		}

		foundUser = _userAppService.findByEmailAddress(user.getEmailAddress());
		if (foundUser != null && foundUser.getId() != user.getId()) {
			logHelper.getLogger().error("There already exists a user with a email=%s", user.getEmailAddress());
			throw new EntityExistsException(
					String.format("There already exists a user with a email=%s", user.getEmailAddress()));
		}

		if(_userAppService.checkGitAccountByUserId(user.getGithubUsername(), user.getGitlabUsername(), Long.valueOf(id)))
		{
			logHelper.getLogger().error("There already exists a git user with provided name");
			throw new EntityExistsException(
					String.format("There already exists a git user with provided name"));
		}

		user.setPassword(currentUser.getPassword());
		user.setVersion(currentUser.getVersion());
		user.setIsEmailConfirmed(currentUser.getIsEmailConfirmed());
		user.setTenantId(loggedInUser.getOrganization().getId());
		user.setCreatedAt(currentUser.getCreatedAt());
		
		if(currentUser.getIsActive() && !user.getIsActive()) { 
			_jwtAppService.deleteAllUserTokens(currentUser.getUserName(),loggedInUser.getOrganization().getId()); 
		} 

		return new ResponseEntity(_userAppService.update(Long.valueOf(id),user), HttpStatus.OK);
	}

	// ----- Update User profile -----------
	//@PreAuthorize("hasAnyAuthority('USERENTITY_UPDATE')")
	@RequestMapping(value = "/updateProfile", method = RequestMethod.PUT)
	public ResponseEntity<UserProfile> updateProfile(@RequestBody @Valid UserProfile userProfile) {
		UserEntity user = _userAppService.getUser();

		FindUserByNameOutput userOutput = _userAppService.findByEmailAddress(userProfile.getEmailAddress());
		
		if(userOutput != null && userOutput.getId() !=user.getId())
		{
			logHelper.getLogger().error("There already exists a user with a email=%s", user.getEmailAddress());
			throw new EntityExistsException(
					String.format("There already exists a user with a email=%s", user.getEmailAddress()));
		}

		userOutput = _userAppService.findByUserName(userProfile.getUserName());
		if(userOutput != null && userOutput.getId() !=user.getId())
		{
			logHelper.getLogger().error("There already exists a user with userName =%s", user.getUserName());
			throw new EntityExistsException(
					String.format("There already exists a user with userName =%s", user.getUserName()));
		}

		if(_userAppService.checkGitAccountByUserId(userProfile.getGithubUsername(), userProfile.getGitlabUsername(), user.getId()))
		{
			logHelper.getLogger().error("There already exists a git user with provided name");
			throw new EntityExistsException(
					String.format("There already exists a git user with provided name"));
		}

		FindUserWithAllFieldsByIdOutput currentUser = _userAppService.findWithAllFieldsByIdAndTenantId(user.getId(), user.getOrganization().getId());
		return new ResponseEntity(_userAppService.updateUserProfile(currentUser,userProfile), HttpStatus.OK);
	}

	// ------------ Retrieve a user ------------
	@PreAuthorize("hasAnyAuthority('USERENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindUserByIdOutput> findById(@PathVariable String id) {
		UserEntity loggedInUser = _userAppService.getUser();
		FindUserByIdOutput output = _userAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a user with a id=%s", id)));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('USERENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		if(sort == null || sort.isEmpty()) {
			sort = Sort.by(Sort.Direction.ASC, "userName");
			}
		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return ResponseEntity.ok(_userAppService.find(searchCriteria,Pageable));
	}

	//	@PreAuthorize("hasAnyAuthority('USERENTITY_READ')")
	@RequestMapping(value = "/{id}/workspace", method = RequestMethod.GET)
	public ResponseEntity<List<FindWorkspaceByIdOutput>> findWorkspaceByUserId(@PathVariable String id,HttpServletRequest request) throws Exception {
		
		String token = securityUtils.getTokenFromCookies(request.getCookies());
		Boolean isListAllAccess = securityUtils.parseTokenAndCheckIfPermissionExists(token, "LIST_ALL_WORKSPACES");
		UserEntity loggedInUser = _userAppService.getUser();
		
		FindUserByIdOutput output = _userAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a user with a id=%s", id)));

		return new ResponseEntity(_userAppService.getWorkspaces(Long.valueOf(id),loggedInUser.getOrganization().getId(),isListAllAccess), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('USERENTITY_READ')")
	@RequestMapping(value = "/{userid}/userpermission", method = RequestMethod.GET)
	public ResponseEntity getUserpermission(@PathVariable String userid, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort)throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		Map<String,String> joinColDetails=_userAppService.parseUserpermissionJoinColumn(userid);
		Optional.ofNullable(joinColDetails).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid join column")));

		searchCriteria.setJoinColumns(joinColDetails);

		List<FindUserpermissionByIdOutput> output = _userpermissionAppService.find(searchCriteria,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Users not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}   

	@PreAuthorize("hasAnyAuthority('USERENTITY_READ')")
	@RequestMapping(value = "/{id}/userrole", method = RequestMethod.GET)
	public ResponseEntity getUserrole(@PathVariable String id, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort)throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit),sort);

		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		Map<String,String> joinColDetails=_userAppService.parseUserroleJoinColumn(id);
		Optional.ofNullable(joinColDetails).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid join column")));

		searchCriteria.setJoinColumns(joinColDetails);

		List<FindUserroleByIdOutput> output = _userroleAppService.find(searchCriteria,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Users not found")));

		return new ResponseEntity(output, HttpStatus.OK);
	}   


}