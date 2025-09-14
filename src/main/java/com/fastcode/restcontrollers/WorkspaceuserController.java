package com.fastcode.restcontrollers;

import java.util.Optional;

import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;

import org.springframework.security.access.prepost.PreAuthorize;
import org.eclipse.jdt.core.compiler.InvalidInputException;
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

import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.workspaceuser.IWorkspaceuserAppService;
import com.fastcode.application.workspaceuser.dto.*;
import com.fastcode.commons.application.OffsetBasedPageRequest;

@RestController
@RequestMapping("/workspaceuser")
@SuppressWarnings({"rawtypes", "unchecked"})
public class WorkspaceuserController {

	@Autowired
	private IWorkspaceuserAppService _workspaceuserAppService;
    
    @Autowired
	private IUserAppService  _userAppService;
    
    @Autowired
    private IUserManager _userManager;

	@Autowired
	private Environment env;
	
	 public WorkspaceuserController(IWorkspaceuserAppService workspaceuserAppService, IUserAppService userAppService) {
		super();
		this._workspaceuserAppService = workspaceuserAppService;
		this._userAppService = userAppService;
	}

    @PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_CREATE')")
	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateWorkspaceuserOutput> create(@RequestBody @Valid CreateWorkspaceuserInput workspaceuser) throws Exception {
    	
		UserEntity loggedInUser = _userAppService.getUser();
    	if(_userAppService.checkIsAdmin(_userManager.findById(workspaceuser.getUserId())))
    	{
    		throw new InvalidInputException("Admin already has access to all workspaces you cannot assign workspace to admin");
    	}
    	
    	CreateWorkspaceuserOutput output=_workspaceuserAppService.create(workspaceuser, loggedInUser.getOrganization().getId());
    	Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

//    @PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_CREATE')")
//	@RequestMapping(method = RequestMethod.POST)
//	public ResponseEntity<CreateWorkspaceuserOutput> createWorkspaces(@RequestBody @Valid List<CreateWorkspaceuserInput> workspaceuser) throws InvalidInputException {
//		
//		if(workspaceuser.isEmpty())
//		{
//			logHelper.getLogger().error("Provided list is empty");
//			throw new InvalidInputException(
//				String.format("Provided list is empty"));
//		}
//		String output=_workspaceuserAppService.createWorkspaces(workspaceuser);
//		
//		return new ResponseEntity(output, HttpStatus.OK);
//	}
    
	// ------------ Delete workspaceuser ------------
	@PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_DELETE')")
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		WorkspaceuserId workspaceuserid =_workspaceuserAppService.parseWorkspaceuserKey(id);
		Optional.ofNullable(workspaceuserid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s",id)));
		
		FindWorkspaceuserByIdOutput output = _workspaceuserAppService.findById(workspaceuserid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a workspaceuser with a id=%s",id)));
		
		 _workspaceuserAppService.delete(workspaceuserid);
    }
	
//	// ------------ Delete list of workspaceuser ------------
//		@PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_DELETE')")
//		@ResponseStatus(value = HttpStatus.NO_CONTENT)
//		@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
//		public void deleteWorspaceuser(@PathVariable List<String> id) {
//			
//			if(workspaceuser.isEmpty())
//			{
//				logHelper.getLogger().error("Provided list is empty");
//				throw new InvalidInputException(
//					String.format("Provided list is empty"));
//			}
//			WorkspaceuserId workspaceuserid =_workspaceuserAppService.parseWorkspaceuserKey(id);
//			if(workspaceuserid == null)
//			{
//				logHelper.getLogger().error("Invalid id=%s", id);
//				throw new EntityNotFoundException(
//					String.format("Invalid id=%s", id));
//			}
//			FindWorkspaceuserByIdOutput output = _workspaceuserAppService.findById(workspaceuserid);
//			if (output == null) {
//				logHelper.getLogger().error("There does not exist a workspaceuser with a id=%s", id);
//				throw new EntityNotFoundException(
//					String.format("There does not exist a workspaceuser with a id=%s", id));
//			}
//			
//			 _workspaceuserAppService.delete(workspaceuserid);
//		      
//	    }
//	
	// ------------ Update workspaceuser ------------
	@PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_UPDATE')")
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateWorkspaceuserOutput> update(@PathVariable String id, @RequestBody @Valid UpdateWorkspaceuserInput workspaceuser) {
		
		WorkspaceuserId workspaceuserid =_workspaceuserAppService.parseWorkspaceuserKey(id);
		Optional.ofNullable(workspaceuserid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s",id)));
		
		FindWorkspaceuserByIdOutput currentWorkspaceuser = _workspaceuserAppService.findById(workspaceuserid);	
		Optional.ofNullable(currentWorkspaceuser).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Workspaceuser with id=%s not found.",id)));
	
		workspaceuser.setVersion(currentWorkspaceuser.getVersion());
		return new ResponseEntity(_workspaceuserAppService.update(workspaceuserid,workspaceuser), HttpStatus.OK);
	}

    @PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_READ')")
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindWorkspaceuserByIdOutput> findById(@PathVariable String id) {
		WorkspaceuserId workspaceuserid =_workspaceuserAppService.parseWorkspaceuserKey(id);
		Optional.ofNullable(workspaceuserid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s",id)));
		
		FindWorkspaceuserByIdOutput output = _workspaceuserAppService.findById(workspaceuserid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a workspaceuser with a id=%s",id)));
		
		
		return new ResponseEntity(output, HttpStatus.OK);
	}
    
    @PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_READ')")
	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);
		
		return ResponseEntity.ok(_workspaceuserAppService.find(searchCriteria,Pageable));
	}
	
	@PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_READ')")
	@RequestMapping(value = "/{id}/user", method = RequestMethod.GET)
	public ResponseEntity<GetUserOutput> GetUser(@PathVariable String id) {
		WorkspaceuserId workspaceuserid =_workspaceuserAppService.parseWorkspaceuserKey(id);
		Optional.ofNullable(workspaceuserid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s",id)));
		
		GetUserOutput output= _workspaceuserAppService.getUser(workspaceuserid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("User not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}
	
	@PreAuthorize("hasAnyAuthority('WORKSPACEUSERENTITY_READ')")
	@RequestMapping(value = "/{id}/workspace", method = RequestMethod.GET)
	public ResponseEntity<GetWorkspaceOutput> getWorkspace(@PathVariable String id) {
		WorkspaceuserId workspaceuserid =_workspaceuserAppService.parseWorkspaceuserKey(id);
		Optional.ofNullable(workspaceuserid).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid id=%s",id)));
		
	
		GetWorkspaceOutput output= _workspaceuserAppService.getWorkspace(workspaceuserid);
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Workspace not found")));
		
		return new ResponseEntity(output, HttpStatus.OK);
	}

}

