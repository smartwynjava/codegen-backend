package com.fastcode.restcontrollers;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.servlet.http.HttpServletRequest;
import javax.validation.Valid;

import org.apache.commons.io.IOUtils;
import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.commons.domain.EmptyJsonResponse;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.entitycodegen.AuthenticationInfo;
import com.fastcode.entitycodegen.EntityGeneratorUtils;
import com.fastcode.entitycodegen.FieldDetails;
import com.fastcode.entitycodegen.RelationInfo;
import com.fastcode.git.service.GeneratorService;
import com.fastcode.git.service.GithubService;
import com.fastcode.git.service.GitlabService;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.security.SecurityConstants;
import com.fastcode.security.SecurityUtils;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fastcode.application.applicationuser.IApplicationuserAppService;
import com.fastcode.application.applicationuser.dto.CreateApplicationuserInput;
import com.fastcode.application.applicationuser.dto.FindApplicationuserByIdOutput;
import com.fastcode.application.apps.IAppsAppService;
import com.fastcode.application.apps.dto.*;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.task.dto.CreateTaskOutput;
import com.fastcode.application.workspace.IWorkspaceAppService;
import com.fastcode.application.workspace.dto.FindWorkspaceByIdOutput;
import com.fastcode.application.workspaceuser.IWorkspaceuserAppService;
import com.fastcode.application.workspaceuser.dto.FindWorkspaceuserByIdOutput;
import com.fastcode.codegen.CommandUtils;
import com.fastcode.codegen.FrontendBaseTemplateGenerator;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/apps")
@SuppressWarnings({"rawtypes", "unchecked"})
public class AppsController {

	@Lazy
	@Autowired
	private IAppsAppService _appsAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private Environment env;

	@Autowired
	private IUserAppService userService;

	@Autowired
	private GeneratorService generatorService;

	@Autowired
	private EntityGeneratorUtils entityGeneratorUtils;

	@Autowired
	private IWorkspaceuserAppService workspaceuser;

	@Autowired
	private IApplicationuserAppService applicationuser;

	@Autowired
	private IWorkspaceAppService workspaceAppService;

	@Autowired
	private FrontendBaseTemplateGenerator fg;

	@Autowired
	private SecurityUtils securityUtils;

	@Autowired
	private CommandUtils commandUtils;

	@Autowired
	private GithubService githubservice;

	@Autowired
	private GitlabService gitlabservice;

	public AppsController(IAppsAppService appsAppService, LoggingHelper helper) {
		super();
		this._appsAppService = appsAppService;
		this.logHelper = helper;
	}

	@RequestMapping(value="/checkDbValidity",method = RequestMethod.POST)
	public ResponseEntity<HashMap<String,Object>> isValidDatabaseInfo(@RequestBody GenerationInfo info) throws InvalidInputException, Exception {

		HashMap<String, Object> resp = new HashMap<String, Object>();
		UserEntity loggedInUser = userService.getUser();
		CreateTaskOutput task = _appsAppService.createDbValidationTask(loggedInUser.getOrganization().getId());
		_appsAppService.validateDatabaseInfo(task.getId(), info, loggedInUser.getOrganization().getId());

		resp.put("message", "Your request recieved and is being processed.");
		resp.put("pollingUrl", "/task/" + task.getId());
		return new ResponseEntity(resp, HttpStatus.ACCEPTED);

	}

	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<HashMap<String,String>> create(@RequestBody @Valid CreateAppsInput apps, HttpServletRequest request) throws Exception {
		UserEntity user = userService.getUser();
		String token = securityUtils.getTokenFromCookies(request.getCookies());
		try {
			Boolean isOnline = Boolean.parseBoolean(env.getProperty("fastCode.isOnline"));
			if(!apps.getUpgrade()) {
				apps.setDestinationPath(_appsAppService.validateDestinationPath(apps.getDestinationPath(), isOnline) + "/" + user.getUserName());
			}

		} catch (InvalidInputException e) {
			e.printStackTrace();
			return new ResponseEntity(String.format("Destination path is not valid."), HttpStatus.NOT_FOUND);
		}

		FindWorkspaceuserByIdOutput output = workspaceuser.findById(new WorkspaceuserId(apps.getWorkspaceId(), user.getId()));

		if(output == null && !securityUtils.parseTokenAndCheckIfPermissionExists(token, "CREATE_APP"))
		{
			throw new EntityNotFoundException("User is not allowed to create new application");
		}

		else if (output !=null && apps.getUpgrade()) {

			FindAppsByIdOutput currentApp = _appsAppService.findByIdAndTenantId(Long.valueOf(apps.getAppId()), user.getOrganization().getId());
			Optional.ofNullable(currentApp).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", apps.getAppId())));

			Boolean updateCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_CREATED_APP");
			Boolean updateAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_ASSIGNED_APP");
			Boolean updateNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_NON_CREATED_NON_ASSIGNED_APP");

			if(!updateNonCreatedNonAssignedApp) {
				if(!(user.getId() == currentApp.getCreatorId() && updateCreatedApp) &&
						!(user.getId() != currentApp.getCreatorId() && updateAssignedApp)) {
					logHelper.getLogger().error("You don't have access to update application with a id=%s", apps.getAppId());
					throw new Exception(String.format("You don't have access to update application with a id=%s", apps.getAppId()));
				}
				else if(user.getId() != currentApp.getCreatorId() && updateAssignedApp) {
					FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(apps.getAppId(), user.getId()));
					if(appUser == null) {
						logHelper.getLogger().error("You don't have access to update application with a id=%s", apps.getAppId());
						throw new Exception(String.format("You don't have access to update application with a id=%s", apps.getAppId()));
					}
				}
			}
		}

		if(output == null && !securityUtils.parseTokenAndCheckIfPermissionExists(token, "CREATE_APP_IN_ANY_WORKSPACE"))
		{
			throw new EntityNotFoundException("User is not allowed to create application in this workspace");
		}
		else if(output != null && !securityUtils.parseTokenAndCheckIfPermissionExists(token, "CREATE_APP_IN_ASSIGNED_WORKSPACE")) {
			throw new EntityNotFoundException("User is not allowed to create application in this workspace");
		}

		if(!apps.getUpgrade()) {
			Boolean isAppExists =_appsAppService.checkAppExistsByAppNameInWorkspace(apps.getWorkspaceId(),apps.getName());
			if(!isAppExists)
			{
				throw new EntityExistsException("Application already exists in this workspace");
			}
		}

		apps.setTenantId(user.getOrganization().getId());
		CreateTaskOutput task = _appsAppService.createReverseMappingTask(apps.getTenantId());
		_appsAppService.generateBaseAppAndRunReverseMapping(apps, task.getId());
		HashMap<String, String> resp = new HashMap<String, String>();
		resp.put("message", "Your request recieved and is being processed.");
		resp.put("pollingUrl", "/task/" + task.getId());
		return new ResponseEntity(resp, HttpStatus.ACCEPTED);		
	}

	// ------------ Delete apps ------------
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id,@RequestBody DeleteAppsInput inputFlags, HttpServletRequest request) throws Exception {

		UserEntity loggedInUser = userService.getUser();
		FindAppsByIdOutput output = _appsAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", id)));

		String token = securityUtils.getTokenFromCookies(request.getCookies());

		Boolean deleteCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "DELETE_CREATED_APP");
		Boolean deleteAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "DELETE_ASSIGNED_APP");
		Boolean deleteNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "DELETE_NON_CREATED_NON_ASSIGNED_APP");

		if(deleteNonCreatedNonAssignedApp)
		{
			_appsAppService.delete(Long.valueOf(id), loggedInUser.getOrganization().getId(), inputFlags.getDeleteLocal());
		}
		else if(loggedInUser.getId() == output.getCreatorId() && deleteCreatedApp)
		{
			_appsAppService.delete(Long.valueOf(id),loggedInUser.getOrganization().getId(), inputFlags.getDeleteLocal());
		}
		else if(loggedInUser.getId() != output.getCreatorId() && deleteAssignedApp) {
			FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(Long.valueOf(id), loggedInUser.getId()));
			if(appUser !=null) {
				_appsAppService.delete(Long.valueOf(id),loggedInUser.getOrganization().getId(), inputFlags.getDeleteLocal());
			}
			else {
				logHelper.getLogger().error("You don't have access to delete application with a id=%s", id);
				throw new Exception(String.format("You don't have access to delete application with a id=%s", id));
			}
		}
		else
		{
			logHelper.getLogger().error("You don't have access to delete application with a id=%s", id);
			throw new Exception(String.format("You don't have access to delete application with a id=%s", id));
		}

		if(inputFlags.getDeleteGit() && output.getRepositoryName() !=null && output.getGitCompany() !=null)  {
			if(output.getGitProvider().equalsIgnoreCase(GitProvider.GITHUB.getValue())) {
				githubservice.deleteGitRepository(output.getRepositoryName(),output.getGitCompany(), GitProvider.GITHUB.getValue());
			}
			else if (output.getGitProvider().equalsIgnoreCase(GitProvider.GITLAB.getValue())) {
				gitlabservice.deleteGitRepository(output.getRepositoryName(),output.getGitCompany(), GitProvider.GITLAB.getValue());
			}
		}
		else if(inputFlags.getDeleteGit() && (output.getRepositoryName() == null || output.getGitCompany() == null)){
			throw new Exception("Not able to delete git repository");
		}

	}

	//	@PreAuthorize("hasAnyAuthority('WORKSPACEENTITY_CREATE')")
	//	@RequestMapping(value = "/{appsId}/users", method = RequestMethod.POST)
	//	public ResponseEntity<String> createApplicationusers(@PathVariable String appsId, @RequestBody List<Long> userIds) {
	//		FindAppsByIdOutput output = _appsAppService.findById(Long.valueOf(appsId));
	//		if (output == null) {
	//			logHelper.getLogger().error("There does not exist a workspace with a id=%s", appsId);
	//			throw new EntityNotFoundException(
	//					String.format("There does not exist a workspace with a id=%s", appsId));
	//		}
	//		
	//		List<CreateApplicationuserInput> inputList = new ArrayList<>();
	//		for(Long id : userIds)
	//		{
	//			CreateApplicationuserInput obj = new CreateApplicationuserInput();
	//			obj.setUserId(id);
	//			obj.setApplicationId(Long.valueOf(appsId));
	//			inputList.add(obj);
	//		}
	//	
	//		String msg = applicationuser.createApplicationusers(inputList);
	//		return new ResponseEntity(msg, HttpStatus.OK);
	//	}

	@PreAuthorize("hasAnyAuthority('GRANT_APPLICATIONUSER_ACCESS')")
	@RequestMapping(value = "/{appsId}/grantAccess", method = RequestMethod.POST)
	public ResponseEntity<String> grantApplicationAccessToUsers(@PathVariable String appsId, @RequestBody List<Long> userIds) throws Exception {

		UserEntity loggedInUser = userService.getUser();
		FindAppsByIdOutput output = _appsAppService.findByIdAndTenantId(Long.valueOf(appsId), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", appsId)));

		List<CreateApplicationuserInput> inputList = new ArrayList<>();
		for(Long id : userIds)
		{
			CreateApplicationuserInput obj = new CreateApplicationuserInput();
			obj.setUserId(id);
			obj.setApplicationId(Long.valueOf(appsId));
			inputList.add(obj);
		}

		String msg = applicationuser.grantApplicationAccessToUsers(inputList);
		return new ResponseEntity(msg, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REVOKE_APPLICATIONUSER_ACCESS')")
	@RequestMapping(value = "/{appsId}/revokeAccess", method = RequestMethod.POST)
	public ResponseEntity<String> revokeApplicationAccessToUsers(@PathVariable String appsId, @RequestBody List<Long> userIds) throws Exception {

		UserEntity loggedInUser = userService.getUser();
		FindAppsByIdOutput output = _appsAppService.findByIdAndTenantId(Long.valueOf(appsId), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", appsId)));

		List<CreateApplicationuserInput> inputList = new ArrayList<>();
		for(Long id : userIds)
		{
			CreateApplicationuserInput obj = new CreateApplicationuserInput();
			obj.setUserId(id);
			obj.setApplicationId(Long.valueOf(appsId));
			inputList.add(obj);
		}

		String msg = applicationuser.revokeApplicationAccessToUsers(inputList);
		return new ResponseEntity(msg, HttpStatus.OK);
	}

	//	// ------------ Delete workspace users ------------
	//	@PreAuthorize("hasAnyAuthority('WORKSPACEENTITY_DELETE')")
	//	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	//	@RequestMapping(value = "/{appId}/users", method = RequestMethod.DELETE)
	//	public void deleteApplicationUsers(@PathVariable String appId, @RequestBody List<Long> userIds) {
	//		FindAppsByIdOutput output = _appsAppService.findById(Long.valueOf(appId));
	//		if (output == null) {
	//			logHelper.getLogger().error("There does not exist a application with a id=%s", appId);
	//			throw new EntityNotFoundException(
	//					String.format("There does not exist a application with a id=%s", appId));
	//		}
	//
	//		applicationuser.deleteApplicationusers(Long.valueOf(appId), userIds);
	//	}

	// ------------ Retreive an app ------------
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindAppsByIdOutput> findById(@PathVariable String id, HttpServletRequest request) throws Exception {

		UserEntity loggedInUser = userService.getUser();
		FindAppsByIdOutput currentApps = _appsAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		if (currentApps == null) {
			logHelper.getLogger().error("Unable to find. Apps with id {} not found.", id);
			return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
		}

		String token = request.getHeader(SecurityConstants.HEADER_STRING);

		Boolean viewCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_CREATED_APP");
		Boolean viewAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_ASSIGNED_APP");
		Boolean viewNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_NON_CREATED_NON_ASSIGNED_APP");

		if(viewNonCreatedNonAssignedApp)
		{
			return new ResponseEntity(currentApps, HttpStatus.OK);
		}
		else if(loggedInUser.getId() == currentApps.getCreatorId() && viewCreatedApp)
		{
			return new ResponseEntity(currentApps, HttpStatus.OK);
		}
		else if(loggedInUser.getId() != currentApps.getCreatorId() && viewAssignedApp) {
			FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(Long.valueOf(id), loggedInUser.getId()));
			if(appUser !=null) {
				return new ResponseEntity(currentApps, HttpStatus.OK);
			}
			else {
				logHelper.getLogger().error("You don't have access to read application with the id=%s", id);
				throw new Exception(String.format("You don't have access to read application with the id=%s", id));
			}
		}
		else
		{
			logHelper.getLogger().error("You don't have access to read application with the id=%s", id);
			throw new Exception(String.format("You don't have access to read application with the id=%s", id));
		}

	}

	// ------------ Update apps ------------
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateAppsOutput> update(@PathVariable String id, @RequestBody @Valid UpdateAppsInput apps, HttpServletRequest request) throws Exception {

		UserEntity loggedInUser = userService.getUser();
		FindAppsByIdOutput currentApps = _appsAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentApps).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Apps with id=%s not found.", id)));

		String token = securityUtils.getTokenFromCookies(request.getCookies());
		apps.setVersion(currentApps.getVersion());
		apps.setTenantId(loggedInUser.getOrganization().getId());

		Boolean editCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "EDIT_CREATED_APP");
		Boolean editAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "EDIT_ASSIGNED_APP");
		Boolean editNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "EDIT_NON_CREATED_NON_ASSIGNED_APP");

		if(editNonCreatedNonAssignedApp)
		{
			return new ResponseEntity(_appsAppService.update(currentApps,apps), HttpStatus.OK);
		}
		else if(loggedInUser.getId() == currentApps.getCreatorId() && editCreatedApp)
		{
			return new ResponseEntity(_appsAppService.update(currentApps,apps), HttpStatus.OK);
		}
		else if(loggedInUser.getId() != currentApps.getCreatorId() && editAssignedApp) {
			FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(Long.valueOf(id), loggedInUser.getId()));
			if(appUser !=null) {
				return new ResponseEntity(_appsAppService.update(currentApps,apps), HttpStatus.OK);
			}
			else {
				logHelper.getLogger().error("You don't have access to update application with a id=%s", id);
				throw new Exception(String.format("You don't have access to update application with a id=%s", id));
			}
		}
		else
		{
			logHelper.getLogger().error("You don't have access to update application with a id=%s", id);
			throw new Exception(String.format("You don't have access to update application with a id=%s", id));
		}

	}

	@RequestMapping(value = "/{appId}/checkUpdatePermission", method = RequestMethod.GET)
	public ResponseEntity<Boolean> checkUpdatePermission(@PathVariable Long appId, HttpServletRequest request) {

		UserEntity user = userService.getUser();
		String token = securityUtils.getTokenFromCookies(request.getCookies());

		FindAppsByIdOutput currentApp = _appsAppService.findByIdAndTenantId(Long.valueOf(appId), user.getOrganization().getId());
		Optional.ofNullable(currentApp).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", appId)));

		Boolean updateCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_CREATED_APP");
		Boolean updateAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_ASSIGNED_APP");
		Boolean updateNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_NON_CREATED_NON_ASSIGNED_APP");

		if(!updateNonCreatedNonAssignedApp) {
			if(!(user.getId() == currentApp.getCreatorId() && updateCreatedApp) &&
					!(user.getId() != currentApp.getCreatorId() && updateAssignedApp)) {
				return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
			}
			else if(user.getId() != currentApp.getCreatorId() && updateAssignedApp) {
				FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(appId, user.getId()));
				if(appUser == null) {
					return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
				}
			}
		}
		return new ResponseEntity(true, HttpStatus.OK);
	}

	@RequestMapping(value = "/checkAppNameValidity/{workspaceId}/{appName}", method = RequestMethod.GET)
	public ResponseEntity<Boolean> findByNameInWorkspace(@PathVariable String appName, @PathVariable Long workspaceId) {

		FindWorkspaceByIdOutput output = workspaceAppService.findById(Long.valueOf(workspaceId));

		if(output == null) {
			logHelper.getLogger().error("Unable to find. Workspace with id {} not found.", workspaceId);
			return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
		}

		return new ResponseEntity(_appsAppService.checkAppExistsByAppNameInWorkspace(workspaceId, appName), HttpStatus.OK);
	}

	@RequestMapping(value = "/checkDestination", method = RequestMethod.GET)
	public ResponseEntity<Boolean> checkDestinationPathIsEmpty(@RequestParam("destinationPath") String destinationPath) throws Exception {

		//	FindWorkspaceByIdOutput output = workspaceAppService.findById(Long.valueOf(workspaceId));
		Optional.ofNullable(destinationPath).orElseThrow(() -> new Exception(String.format("Destination path is null")));

		Boolean isEmpty = _appsAppService.checkDestinationPathIsEmpty(destinationPath);
		Optional.ofNullable(isEmpty).orElseThrow(() -> new Exception(String.format("Not a valid directory")));

		return new ResponseEntity(isEmpty, HttpStatus.OK);
	}

	//	@RequestMapping(method = RequestMethod.GET)
	//	public ResponseEntity Find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
	//		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
	//		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }
	//
	//		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
	//		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
	//
	//		return ResponseEntity.ok(_appsAppService.find(searchCriteria,Pageable));
	//	}


	//	@RequestMapping(value = "/{appId}/tables", method = RequestMethod.GET)
	//	public ResponseEntity<List<String>> getTablesList(@PathVariable String appId) {
	//		
	//		FindAppsByIdOutput output = _appsAppService.findById(Long.valueOf(appId));
	//		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", appId)));
	//
	//		String packageName = output.getGroupId().concat("." + output.getArtifactId());
	//		String tempPackageName = packageName.concat(".domain.model.Temp");
	//		final String targetPath = output.getDestinationPath().concat("/" + output.getArtifactId()).concat("/target/classes");
	//
	//		List<String> tablesList = entityGeneratorUtils.getEntitiesList(targetPath, tempPackageName);
	//		if(tablesList == null)
	//		{
	//			logHelper.getLogger().error("Tables not found.");
	//			return new ResponseEntity(String.format("Tables not found."), HttpStatus.NOT_FOUND);
	//		}
	//		return new ResponseEntity(tablesList, HttpStatus.OK);
	//	}
	
	@RequestMapping(value = "/tablesWithFields", method = RequestMethod.POST)
	public ResponseEntity<Map<String, List<FieldDetails>>> getTablesAndFeildsMap(@RequestBody GenerationInfo info) throws Exception {

		UserEntity user = userService.getUser();

		if(info.getUpgrade()) {
			ObjectMapper objectMapper = new ObjectMapper();
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);

			FindAppsByIdOutput output = _appsAppService.findByIdAndTenantId(Long.valueOf(info.getAppId()), user.getOrganization().getId());
			Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", info.getAppId())));

			String str = objectMapper.writeValueAsString(output.getAuthenticationInfoObj());
			AuthenticationInfo authData = objectMapper.readValue(str, AuthenticationInfo.class);
			info.setAuthenticationInfo(authData);
		}

		try {
			Boolean isOnline = Boolean.parseBoolean(env.getProperty("fastCode.isOnline"));
			if(!info.getUpgrade()) {
				info.setDestinationPath(_appsAppService.validateDestinationPath(info.getDestinationPath(), isOnline) + "/" + user.getUserName());
			}
		} catch (InvalidInputException e) {
			e.printStackTrace();
			return new ResponseEntity(String.format("Destination path is not valid."), HttpStatus.NOT_FOUND);
		}

		Map<String,List<FieldDetails>> tablesMap = entityGeneratorUtils.getEntitiesAndFieldsMap(info);
		if(tablesMap == null)
		{
			logHelper.getLogger().error("Tables not found.");
			return new ResponseEntity(String.format("Tables not found."), HttpStatus.NOT_FOUND);
		}
		return new ResponseEntity(tablesMap, HttpStatus.OK);
	}

	//	@RequestMapping(value = "/{tableName}/fields", method = RequestMethod.POST)
	//	public ResponseEntity<List<FieldDetails>> getFieldsListOfTable(@RequestBody GenerationInfo info, @PathVariable String tableName ) {
	//
	//		List<FieldDetails> fieldsList = entityGeneratorUtils.getFieldsListOfTable(tableName , info);
	//		if(fieldsList.isEmpty())
	//		{
	//			logHelper.getLogger().error("Fields not found aginst given table");
	//			return new ResponseEntity(String.format("Fields not found aginst given table"), HttpStatus.NOT_FOUND);
	//		}
	//		return new ResponseEntity(fieldsList, HttpStatus.OK);
	//	}

	@RequestMapping(value = "/getRelationshipInfo", method = RequestMethod.POST)
	public ResponseEntity<List<RelationInfo>> getRelationInfoForEntities(@RequestBody GenerationInfo info) throws Throwable {

		List<RelationInfo> relationInfoList;
		UserEntity user = userService.getUser();
		if(info.getUpgrade()) {
			ObjectMapper objectMapper = new ObjectMapper();
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);

			FindAppsByIdOutput output = _appsAppService.findByIdAndTenantId(Long.valueOf(info.getAppId()), user.getOrganization().getId());
			Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", info.getAppId())));

			String str = objectMapper.writeValueAsString(output.getAuthenticationInfoObj());
			AuthenticationInfo authData = objectMapper.readValue(str, AuthenticationInfo.class);
			info.setAuthenticationInfo(authData);
		}

		try {
			Boolean isOnline = Boolean.parseBoolean(env.getProperty("fastCode.isOnline"));
			if(!info.getUpgrade()) {
				info.setDestinationPath(_appsAppService.validateDestinationPath(info.getDestinationPath(), isOnline) + "/" + user.getUserName());
			}
			
		} catch (InvalidInputException e) {
			e.printStackTrace();
			return new ResponseEntity(String.format("Destination path is not valid."), HttpStatus.NOT_FOUND);
		}

		try {
			relationInfoList = entityGeneratorUtils.getRelationInfoForEntities(info);
		} catch (Exception e) {
			System.out.println(e.getMessage());
			e.printStackTrace();
			return new ResponseEntity(String.format("Tables not found."), HttpStatus.NOT_FOUND);
		}

		return new ResponseEntity(relationInfoList, HttpStatus.OK);
	}

	@RequestMapping(value = "/generateCode", method = RequestMethod.POST)
	public ResponseEntity<HashMap<String, String>> generateCode(@RequestBody @Valid GenerationInfo info, HttpServletRequest request) throws Throwable {
		UserEntity user = userService.getUser();
//		List<String> ll = new ArrayList<>();
//		ll.add("Timesheet");
//		info.setExcludeEntitiesAppServiceForBackend(ll);
		try {
			Boolean isOnline = Boolean.parseBoolean(env.getProperty("fastCode.isOnline"));
			if(!info.getUpgrade()) {
				info.setDestinationPath(_appsAppService.validateDestinationPath(info.getDestinationPath(), isOnline) + "/" + user.getUserName());
			}
		
		} catch (InvalidInputException e) {
			e.printStackTrace();
			return new ResponseEntity(String.format("Destination path is not valid."), HttpStatus.NOT_FOUND);
		}

		String token = securityUtils.getTokenFromCookies(request.getCookies());
		HashMap<String, String> resp = new HashMap<String, String>();
		if(!info.getUpgrade() && !securityUtils.parseTokenAndCheckIfPermissionExists(token, "CREATE_APP")) {
			resp.put("message", "User is not allowed to create new application");
			return new ResponseEntity(resp, HttpStatus.UNAUTHORIZED);
		}
		else if (info.getUpgrade()) {

			FindAppsByIdOutput currentApp = _appsAppService.findByIdAndTenantId(Long.valueOf(info.getAppId()), user.getOrganization().getId());
			Optional.ofNullable(currentApp).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", info.getAppId())));

			Boolean updateCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_CREATED_APP");
			Boolean updateAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_ASSIGNED_APP");
			Boolean updateNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_NON_CREATED_NON_ASSIGNED_APP");

			if(!updateNonCreatedNonAssignedApp) {
				if(!(user.getId() == currentApp.getCreatorId() && updateCreatedApp) &&
						!(user.getId() != currentApp.getCreatorId() && updateAssignedApp))
				{
					logHelper.getLogger().error("You don't have access to update application with a id=%s", info.getAppId());
					resp.put("message", String.format("You don't have access to update application with a id=%s", info.getAppId()));
					return new ResponseEntity(resp, HttpStatus.UNAUTHORIZED);
				}
				else if(user.getId() != currentApp.getCreatorId() && updateAssignedApp) {
					FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(info.getAppId(), user.getId()));
					if(appUser ==null) {
						logHelper.getLogger().error("You don't have access to update application with a id=%s", info.getAppId());
						resp.put("message", String.format("You don't have access to update application with a id=%s", info.getAppId()));
						return new ResponseEntity(resp, HttpStatus.UNAUTHORIZED);
					}
				}
			}
		}

		CreateTaskOutput task = _appsAppService.createGenerateCodeTask(user.getOrganization().getId());
		_appsAppService.generateCode(task.getId(), info, user);
		resp.put("message", "Your request recieved and is being processed.");
		resp.put("pollingUrl", "/task/" + task.getId());
		return new ResponseEntity(resp, HttpStatus.ACCEPTED);
	}

	@RequestMapping(value = "/{appId}/downloadApplication", method = RequestMethod.GET)
	public ResponseEntity downloadApplication(@PathVariable Long appId, HttpServletRequest request) throws Exception {

		UserEntity loggedInUser = userService.getUser();
		String token = securityUtils.getTokenFromCookies(request.getCookies());

		FindAppsByIdOutput output = _appsAppService.findByIdAndTenantId(Long.valueOf(appId),loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", appId)));

		Boolean viewCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_CREATED_APP");
		Boolean viewAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_ASSIGNED_APP");
		Boolean viewNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_NON_CREATED_NON_ASSIGNED_APP");

		if(!viewNonCreatedNonAssignedApp) {
			if(!(loggedInUser.getId() == output.getCreatorId() && viewCreatedApp) &&
					!(loggedInUser.getId() != output.getCreatorId() && viewAssignedApp)) {
				logHelper.getLogger().error("You don't have access to download application with the id=%s", appId);
				throw new Exception(String.format("You don't have access to download application with the id=%s", appId));
			}
			else if(loggedInUser.getId() != output.getCreatorId() && viewAssignedApp) {
				FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(appId, loggedInUser.getId()));
				if(appUser ==null) {
					logHelper.getLogger().error("You don't have access to download application with the id=%s", appId);
					throw new Exception(String.format("You don't have access to download application with the id=%s", appId));
				}
			}
		}

		String zippedApplication;
		try {
			zippedApplication = generatorService.generateZippedApplication(appId,output.getDestinationPath().concat("/" + output.getName()));
		} catch (IOException ioe) {
			return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
		}
		InputStream inputStream = null;
		try {
			inputStream = new FileInputStream(zippedApplication);
			byte[] out = IOUtils.toByteArray(inputStream);
			HttpHeaders responseHeaders = new HttpHeaders();
			responseHeaders.add("content-disposition", "attachment; filename=application.zip");
			responseHeaders.add("Content-Type", "application/octet-stream");
			responseHeaders.add("Content-Transfer-Encoding", "binary");
			responseHeaders.add("Content-Length", String.valueOf(out.length));
			return new ResponseEntity(out, responseHeaders, HttpStatus.OK);
		} catch (IOException ioe) {
			logHelper.getLogger().error("Error sending zipped application",ioe);
			return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
		}
	}

	@RequestMapping(value = "/generateCodeOnGit", method = RequestMethod.POST)
	public ResponseEntity generateApplicationOnGit(@RequestBody @Valid GitGenerationInfo gitInfo, HttpServletRequest request) throws Throwable {

		UserEntity user = userService.getUser();
		try {
			Boolean isOnline = Boolean.parseBoolean(env.getProperty("fastCode.isOnline"));
			if(!gitInfo.getGenerationInfo().getUpgrade()) {
				gitInfo.getGenerationInfo().setDestinationPath(_appsAppService.validateDestinationPath(gitInfo.getGenerationInfo().getDestinationPath(), isOnline) + "/" + user.getUserName());
			}
		} catch (InvalidInputException e) {
			e.printStackTrace();
			return new ResponseEntity(String.format("Destination path is not valid."), HttpStatus.NOT_FOUND);
		}

		String token = securityUtils.getTokenFromCookies(request.getCookies());
		HashMap<String, String> resp = new HashMap<String, String>();

		if(!gitInfo.getGenerationInfo().getUpgrade() && !securityUtils.parseTokenAndCheckIfPermissionExists(token, "CREATE_APP")) {
			logHelper.getLogger().error("User is not allowed to create new application");
			resp.put("message", "User is not allowed to create new application");
			return new ResponseEntity(resp, HttpStatus.UNAUTHORIZED);
		}
		else if (gitInfo.getGenerationInfo().getUpgrade()) {
			FindAppsByIdOutput currentApp = _appsAppService.findByIdAndTenantId(Long.valueOf(gitInfo.getGenerationInfo().getAppId()), user.getOrganization().getId());
			Optional.ofNullable(currentApp).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", gitInfo.getGenerationInfo().getAppId())));

			Boolean updateCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_CREATED_APP");
			Boolean updateAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_ASSIGNED_APP");
			Boolean updateNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_NON_CREATED_NON_ASSIGNED_APP");

			if(!updateNonCreatedNonAssignedApp) {
				if(!(user.getId() == currentApp.getCreatorId() && updateCreatedApp) &&
						!(user.getId() != currentApp.getCreatorId() && updateAssignedApp)) {
					logHelper.getLogger().error("You don't have access to update application with the id=%s", gitInfo.getGenerationInfo().getAppId());
					resp.put("message", String.format("You don't have access to update application with a id=%s", gitInfo.getGenerationInfo().getAppId()));
					return new ResponseEntity(resp, HttpStatus.UNAUTHORIZED);
				}
				else if(user.getId() != currentApp.getCreatorId() && updateAssignedApp) {
					FindApplicationuserByIdOutput appUser = applicationuser.findById(new ApplicationuserId(gitInfo.getGenerationInfo().getAppId(), user.getId()));
					if(appUser ==null) {
						logHelper.getLogger().error("You don't have access to update application with the id=%s", gitInfo.getGenerationInfo().getAppId());
						resp.put("message", String.format("You don't have access to update application with a id=%s", gitInfo.getGenerationInfo().getAppId()));
						return new ResponseEntity(resp, HttpStatus.UNAUTHORIZED);
					}
				}
			}
		}

		CreateTaskOutput task = _appsAppService.createGenerateCodeTask(user.getOrganization().getId());
		_appsAppService.generateCodeOnGit(task.getId(), gitInfo, user);
		resp.put("message", "Your request recieved and is being processed.");
		resp.put("pollingUrl", "/task/" + task.getId());
		return new ResponseEntity(resp, HttpStatus.ACCEPTED);
	}

	//	//	@PreAuthorize("hasAnyAuthority('APPSENTITY_READ')")
	//	@RequestMapping(value = "/{id}/workspace", method = RequestMethod.GET)
	//	public ResponseEntity<GetWorkspaceOutput> getWorkspace(@PathVariable String id) {
	//		GetWorkspaceOutput output= _appsAppService.getWorkspace(Long.valueOf(id));
	//		if (output == null) {
	//			return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
	//		}
	//		return new ResponseEntity(output, HttpStatus.OK);
	//	}

	@PreAuthorize("hasAnyAuthority('GRANT_APPLICATIONUSER_ACCESS')")
	@RequestMapping(value = "/{appId}/availableUser", method = RequestMethod.GET)
	public ResponseEntity getAvailableUserList(@PathVariable String appId,@RequestParam(value = "search", required=false) String search,@RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception{

		UserEntity loggedInUser = userService.getUser();

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		FindAppsByIdOutput appExists = _appsAppService.findByIdAndTenantId(Long.valueOf(appId), loggedInUser.getOrganization().getId());
		Optional.ofNullable(appExists).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", appId)));

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<FindUserByIdOutput> output = _appsAppService.getAvailableUserList(Long.valueOf(appId),appExists.getCreatorId(),search,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Users not exists")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('REVOKE_APPLICATIONUSER_ACCESS')")
	@RequestMapping(value = "/{appId}/user", method = RequestMethod.GET)
	public ResponseEntity getUserList(@PathVariable String appId,@RequestParam(value = "search", required=false) String search,@RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception{

		UserEntity loggedInUser = userService.getUser();

		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		FindAppsByIdOutput appExists = _appsAppService.findByIdAndTenantId(Long.valueOf(appId), loggedInUser.getOrganization().getId());
		Optional.ofNullable(appExists).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a app with a id=%s", appId)));

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		List<FindUserByIdOutput> output = _appsAppService.getUserList(Long.valueOf(appId),search,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Users not exists")));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@RequestMapping(value = "/copy", method = RequestMethod.GET)
	public ResponseEntity<String> copyasset() throws Exception {
		fg.copyResources("E:/aaaa");
		return new ResponseEntity("okdsaf", HttpStatus.OK); 
	}

	@RequestMapping(value = "/conflicts", method = RequestMethod.GET) 
	public ResponseEntity<Map<String, String>> getConflicts(@RequestParam("destPath") String destPath) {
		String command = "git diff --name-only --diff-filter=U";
		String result = commandUtils.runProcess(command, destPath);
		Map<String, String> m = new HashMap();
		if(result != null && !result.isEmpty()) {
			m.put("files", result);
		}
		return new ResponseEntity(m, HttpStatus.OK); 
	}
}

