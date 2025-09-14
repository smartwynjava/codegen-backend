package com.fastcode.restcontrollers;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.servlet.http.HttpServletRequest;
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
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.security.SecurityUtils;

import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.commons.domain.EmptyJsonResponse;
import com.fastcode.application.apps.IAppsAppService;
import com.fastcode.application.apps.dto.FindAppsByIdOutput;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.workspace.IWorkspaceAppService;
import com.fastcode.application.workspace.dto.*;
import com.fastcode.application.workspaceuser.IWorkspaceuserAppService;
import com.fastcode.application.workspaceuser.dto.CreateWorkspaceuserInput;
import com.fastcode.application.workspaceuser.dto.FindWorkspaceuserByIdOutput;

import java.util.ArrayList;
import java.util.Date;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

import com.fastcode.commons.logging.LoggingHelper;

@RestController
@RequestMapping("/workspace")
@SuppressWarnings({"unchecked", "rawtypes"})
public class WorkspaceController {

	@Autowired
	private IWorkspaceAppService _workspaceAppService;

	@Autowired
	private IAppsAppService _appsAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private IUserAppService userService;

	@Autowired
	private Environment env;

	@Autowired
	private IWorkspaceuserAppService _workspaceuserAppService;

	@Autowired
	private SecurityUtils securityUtils;

	public WorkspaceController(IWorkspaceAppService workspaceAppService,
			LoggingHelper helper) {
		super();
		this._workspaceAppService = workspaceAppService;
		this.logHelper = helper;
	}

	@PreAuthorize("hasAnyAuthority('WORKSPACE_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateWorkspaceOutput> create(@RequestBody @Valid CreateWorkspaceInput workspace, HttpServletRequest request) {

		UserEntity loggedInUser = userService.getUser();
		FindWorkspaceByNameOutput existingWorkspace = _workspaceAppService.findByNameAndTenantId(workspace.getName(), loggedInUser.getOrganization().getId());
		if(existingWorkspace != null)
		{
			logHelper.getLogger().error("There exists a workspace with a name=%s", workspace.getName());
			throw new EntityExistsException(
					String.format("There exists a workspace with a name=%s", workspace.getName()));
		}
		UserEntity user = userService.getUser();
		workspace.setCreatorId(user.getId());
		workspace.setCreatedDate(new Date());
		workspace.setTenantId(loggedInUser.getOrganization().getId());
		CreateWorkspaceOutput output=_workspaceAppService.create(workspace);
		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete workspace ------------
	@PreAuthorize("hasAnyAuthority('WORKSPACE_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id, HttpServletRequest request) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		FindWorkspaceByIdOutput output = _workspaceAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a workspace with a id=%s", id)));
		
		_workspaceAppService.delete(Long.valueOf(id),loggedInUser.getOrganization().getId());
	}

	@PreAuthorize("hasAnyAuthority('ASSIGN_WORKSPACEUSER')")
	@RequestMapping(value = "/{workspaceId}/users", method = RequestMethod.POST)
	public ResponseEntity<String> createWorkspaceusers(@PathVariable String workspaceId, @RequestBody List<Long> userIds) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		
		FindWorkspaceByIdOutput output = _workspaceAppService.findByIdAndTenantId(Long.valueOf(workspaceId), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a workspace with a id=%s", workspaceId)));
		
		List<CreateWorkspaceuserInput> inputList = new ArrayList<>();
		for(Long id : userIds)
		{
			CreateWorkspaceuserInput obj = new CreateWorkspaceuserInput();
			obj.setUserId(id);
			obj.setWorkspaceId(Long.valueOf(workspaceId));
			inputList.add(obj);
		}

		String msg = _workspaceuserAppService.createWorkspaceusers(inputList);
		return new ResponseEntity(msg, HttpStatus.OK);
	}

	// ------------ Delete workspace users ------------
	@PreAuthorize("hasAnyAuthority('REMOVE_WORKSPACEUSER')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{workspaceId}/users", method = RequestMethod.DELETE)
	public void deleteWorkspaceUsers(@PathVariable String workspaceId, @RequestBody List<Long> userIds) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		
		FindWorkspaceByIdOutput output = _workspaceAppService.findByIdAndTenantId(Long.valueOf(workspaceId), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a workspace with a id=%s", workspaceId)));
		
		_workspaceuserAppService.deleteWorkspaceusers(Long.valueOf(workspaceId), userIds);
	}

	// ------------ Update workspace ------------
	@PreAuthorize("hasAnyAuthority('WORKSPACE_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateWorkspaceOutput> update(@PathVariable String id, @RequestBody @Valid UpdateWorkspaceInput workspace, HttpServletRequest request) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		
		FindWorkspaceByIdOutput currentWorkspace = _workspaceAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentWorkspace).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Workspace with id=%s not found.", id)));
      //  workspace.setVersion(currentWorkspace.getVersion());
//		UserEntity loggedInUser = userService.getUser();
//		String token = securityUtils.getTokenFromCookies(request.getCookies());
//		Boolean updateByCreatorAccess =securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_WORKSPACE_BY_CREATOR");
//		Boolean updateByNonCreatorAccess = securityUtils.parseTokenAndCheckIfPermissionExists(token, "UPDATE_WORKSPACE_BY_NONCREATOR");
//		if(loggedInUser.getId() == currentWorkspace.getCreatorId() && updateByCreatorAccess)
//		{
//			return new ResponseEntity(_workspaceAppService.update(Long.valueOf(id),workspace), HttpStatus.OK);
//		}
//		else if(loggedInUser.getId() != currentWorkspace.getCreatorId() && updateByNonCreatorAccess)
//		{
//			return new ResponseEntity(_workspaceAppService.update(Long.valueOf(id),workspace), HttpStatus.OK);
//		}
//		else
//		{
//			logHelper.getLogger().error("You don't have access to update workspace with a id=%s", id);
//			throw new Exception(String.format("You don't have access to update workspace with a id=%s", id));
//			//return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
//		}
		return new ResponseEntity(_workspaceAppService.update(currentWorkspace,workspace), HttpStatus.OK);
	}

//	@PreAuthorize("hasAnyAuthority('LIST_ALL_WORKSPACES')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindWorkspaceByIdOutput> findById(@PathVariable String id, HttpServletRequest request) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		
		FindWorkspaceByIdOutput currentWorkspace = _workspaceAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());

		if (currentWorkspace == null) {
			logHelper.getLogger().error("Workspace with id {} not found.", id);
			return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
		}
		return new ResponseEntity(currentWorkspace, HttpStatus.OK);
	}
	//	@PreAuthorize("hasAnyAuthority('WORKSPACEENTITY_READ')")
	//	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	//	public ResponseEntity<FindWorkspaceByIdOutput> findById(@PathVariable String id) {
	//		FindWorkspaceByIdOutput output = _workspaceAppService.findById(Long.valueOf(id));
	//		if (output == null) {
	//			return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.NOT_FOUND);
	//		}
	//	//TODO:
	// //worspaceUser directly associated?
	////if not Associated check app assigned?
	//		return new ResponseEntity(output, HttpStatus.OK);
	//	}

	//		@PreAuthorize("hasAnyAuthority('WORKSPACEENTITY_READ')")
	//		@RequestMapping(method = RequestMethod.GET)
	//		public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
	//			if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
	//			if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }
	//	
	//			Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
	//			SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
	//	
	//			return ResponseEntity.ok(_workspaceAppService.find(searchCriteria,Pageable));
	//		}

	//	@PreAuthorize("hasAnyAuthority('WORKSPACEENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity<List<FindWorkspaceByIdOutput>> getWorkspaceByUserId(HttpServletRequest request) throws Exception {
		
		UserEntity user = userService.getUser();
		String token = securityUtils.getTokenFromCookies(request.getCookies());
		Boolean isListAllAccess = securityUtils.parseTokenAndCheckIfPermissionExists(token, "LIST_ALL_WORKSPACES");
		FindUserByIdOutput output = userService.findByIdAndTenantId(Long.valueOf(user.getId()), user.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a workspace against  user id=%s", user.getId())));
		
		return new ResponseEntity(userService.getWorkspaces(Long.valueOf(user.getId()), user.getOrganization().getId(), isListAllAccess), HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('ASSIGN_WORKSPACEUSER')")
	@RequestMapping(value = "/{workspaceId}/availableUser", method = RequestMethod.GET)
	public ResponseEntity GetAvailableUserList(@PathVariable String workspaceId,@RequestParam(value = "search", required=false) String search,@RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception{
		
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		List<FindUserByIdOutput> output = _workspaceAppService.getAvailableUserList(Long.valueOf(workspaceId),search,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

	@PreAuthorize("hasAnyAuthority('ASSIGN_WORKSPACEUSER')")
	@RequestMapping(value = "/{workspaceId}/user", method = RequestMethod.GET)
	public ResponseEntity GetWorkpsaceUserList(@PathVariable String workspaceId,@RequestParam(value = "search", required=false) String search,@RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception{
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);

		UserEntity loggedInUser = userService.getUser();
		List<FindUserByIdOutput> output = _workspaceAppService.getWorkspaceUserList(Long.valueOf(workspaceId),loggedInUser.getOrganization().getId(),search,pageable);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

	//	@PreAuthorize("hasAnyAuthority('WORKSPACEENTITY_READ')")
	@RequestMapping(value = "/{workspaceid}/apps", method = RequestMethod.GET)
	public ResponseEntity getApps(@PathVariable String workspaceid, @RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort, HttpServletRequest request)throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		UserEntity user = userService.getUser();

		List<FindAppsByIdOutput> output = new ArrayList<FindAppsByIdOutput>();
		FindWorkspaceuserByIdOutput workspaceUser = _workspaceuserAppService.findById(new WorkspaceuserId(Long.valueOf(workspaceid), user.getId()));
		
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		Map<String,String> joinColDetails=_appsAppService.parseAppsJoinColumn(workspaceid);
		Optional.ofNullable(joinColDetails).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid join column")));
		
		searchCriteria.setJoinColumns(joinColDetails);

		output = _appsAppService.find(searchCriteria,pageable);

		String token = securityUtils.getTokenFromCookies(request.getCookies());
	
		Boolean viewCreatedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_CREATED_APP");
		Boolean viewAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_ASSIGNED_APP");
		Boolean viewNonCreatedNonAssignedApp = securityUtils.parseTokenAndCheckIfPermissionExists(token, "VIEW_NON_CREATED_NON_ASSIGNED_APP");
		
		if(viewNonCreatedNonAssignedApp)
			return new ResponseEntity(output, HttpStatus.OK);

		else if (viewAssignedApp && viewCreatedApp) {
			List<FindAppsByIdOutput> assignedApps =_appsAppService.filterRevokedApps(output,user.getId(), workspaceUser !=null);
			List<FindAppsByIdOutput> createdApps =_appsAppService.fetchCreatedApps(output,user.getId());
			Set<FindAppsByIdOutput> set = new LinkedHashSet<>(assignedApps);
	        set.addAll(createdApps);
	        List<FindAppsByIdOutput> combinedList = new ArrayList<>(set);
	        return new ResponseEntity(combinedList,HttpStatus.OK);
		}
		else if(viewAssignedApp) {
			return new ResponseEntity(_appsAppService.filterRevokedApps(output,user.getId(), workspaceUser !=null), HttpStatus.OK);
		}
		else if(viewCreatedApp) {
			return new ResponseEntity(_appsAppService.fetchCreatedApps(output,user.getId()), HttpStatus.OK);
		}
		
		else
			throw new Exception("You don't have permission to fetch apps against this workspace ");

	}   

}

