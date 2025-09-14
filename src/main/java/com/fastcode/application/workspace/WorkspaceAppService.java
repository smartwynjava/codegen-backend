package com.fastcode.application.workspace;

import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.workspace.dto.*;
import com.fastcode.domain.workspace.IWorkspaceManager;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.model.QWorkspaceEntity;
import com.fastcode.domain.model.RoleEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.domain.organization.IOrganizationManager;
import com.fastcode.commons.search.*;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Validated
public class WorkspaceAppService implements IWorkspaceAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	private IWorkspaceManager _workspaceManager;

	@Autowired
	private IWorkspaceMapper mapper;

	@Autowired
	private IUserManager _userManager;
	
	@Autowired
	private IOrganizationManager _organizationManager;

	@Autowired
	private IUserAppService _userAppService;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateWorkspaceOutput create(CreateWorkspaceInput input) {

		WorkspaceEntity workspace = mapper.createWorkspaceInputToWorkspaceEntity(input);
		if(input.getCreatorId() != null) {
			workspace.setUser(_userManager.findById(input.getCreatorId()));
		}
		workspace.setOrganization(_organizationManager.findById(input.getTenantId()));
		WorkspaceEntity createdWorkspace = _workspaceManager.create(workspace);
        
		return mapper.workspaceEntityToCreateWorkspaceOutput(createdWorkspace);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateWorkspaceOutput update(FindWorkspaceByIdOutput currentWorkspace, UpdateWorkspaceInput input) {

		WorkspaceEntity workspace = mapper.updateWorkspaceInputToWorkspaceEntity(currentWorkspace,input);
		WorkspaceEntity updatedWorkspace = _workspaceManager.update(workspace);

		return mapper.workspaceEntityToUpdateWorkspaceOutput(updatedWorkspace);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long workspaceId, Long tenantId) {

		WorkspaceEntity existing = _workspaceManager.findByIdAndTenantId(workspaceId, tenantId) ; 
		_workspaceManager.delete(existing);

	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindWorkspaceByIdOutput findById(Long workspaceId) {

		WorkspaceEntity foundWorkspace = _workspaceManager.findById(workspaceId);
		if (foundWorkspace == null)  
			return null ; 

		FindWorkspaceByIdOutput output= mapper.workspaceEntityToFindWorkspaceByIdOutput(foundWorkspace); 
		output.setIsAssigned(true);
		return output;
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindWorkspaceByIdOutput findByIdAndTenantId(Long workspaceId, Long tenantId) {

		WorkspaceEntity foundWorkspace = _workspaceManager.findByIdAndTenantId(workspaceId, tenantId);
		if (foundWorkspace == null)  
			return null ; 

		FindWorkspaceByIdOutput output= mapper.workspaceEntityToFindWorkspaceByIdOutput(foundWorkspace); 
		output.setIsAssigned(true);
		return output;
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindWorkspaceByIdOutput> findByTenantId(Long tenantId) {

		List<WorkspaceEntity> foundWorkspaces = _workspaceManager.findByTenantId(tenantId);
		List<FindWorkspaceByIdOutput> workspacesList = new ArrayList<FindWorkspaceByIdOutput>();
		for(WorkspaceEntity w : foundWorkspaces) {
		FindWorkspaceByIdOutput output= mapper.workspaceEntityToFindWorkspaceByIdOutput(w); 
		output.setIsAssigned(true);
		workspacesList.add(output);
		}
		
		return workspacesList;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindWorkspaceByNameOutput findByNameAndTenantId(String workspaceName, Long tenantId) {

		WorkspaceEntity foundWorkspace = _workspaceManager.findByWorkspaceNameAndTenantId(workspaceName, tenantId);
		if (foundWorkspace == null)  
			return null ; 

		FindWorkspaceByNameOutput output=mapper.workspaceEntityToFindWorkspaceByNameOutput(foundWorkspace); 
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindUserByIdOutput> getAvailableUserList(Long workspaceId, String search, Pageable pageable) throws Exception {
		UserEntity loggedInUser =  _userAppService.getUser();
		Page<UserEntity> foundUser = _workspaceManager.getAvailableUsersList(workspaceId,loggedInUser.getOrganization().getId(),search,pageable);
		List<UserEntity> userList = foundUser.getContent();
		Iterator<UserEntity> userIterator = userList.iterator();
		List<FindUserByIdOutput> output = new ArrayList<>();

		while (userIterator.hasNext()) {
			UserEntity user = userIterator.next();
		//	RoleEntity role = _userAppService.findRoleByUser(user);
			FindUserByIdOutput obj = mapper.userEntityToFindUserByIdOutput(user);
			output.add(obj);
		}
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindUserByIdOutput> getWorkspaceUserList(Long workspaceId, Long tenantId, String search, Pageable pageable) throws Exception {
	//	UserEntity loggedInUser =  _userAppService.getUser();
		Page<UserEntity> foundUser = _workspaceManager.getWorkspaceUsersList(workspaceId, tenantId, search, pageable);
		List<UserEntity> userList = foundUser.getContent();
		Iterator<UserEntity> userIterator = userList.iterator();
		List<FindUserByIdOutput> output = new ArrayList<>();

		while (userIterator.hasNext()) {
			UserEntity user = userIterator.next();
		//	RoleEntity role = _userAppService.findRoleByUser(user);
			FindUserByIdOutput obj = mapper.userEntityToFindUserByIdOutput(user);
			
			output.add(obj);
		}
		return output;
	}

	public void checkUsersProperties(List<SearchFields> search) throws Exception
	{
		List<String> keysList = new ArrayList<String>();
		for (SearchFields obj : search) {
			keysList.add(obj.getFieldName());
		}
		_userAppService.checkProperties(keysList);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindWorkspaceByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<WorkspaceEntity> foundWorkspace = _workspaceManager.findAll(search(search), pageable);
		List<WorkspaceEntity> workspaceList = foundWorkspace.getContent();
		Iterator<WorkspaceEntity> workspaceIterator = workspaceList.iterator(); 
		List<FindWorkspaceByIdOutput> output = new ArrayList<>();

		while (workspaceIterator.hasNext()) {
			FindWorkspaceByIdOutput obj = mapper.workspaceEntityToFindWorkspaceByIdOutput(workspaceIterator.next());
			obj.setIsAssigned(true);
			output.add(obj);
		}
		return output;
	}

	public BooleanBuilder search(SearchCriteria search) throws Exception {

		QWorkspaceEntity workspace= QWorkspaceEntity.workspaceEntity;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			
			Map<String, String> joinColumn = search.getJoinColumns();
			if(joinColumn ==null) {
				joinColumn = new HashMap<String, String>();
			}
			
			UserEntity loggedInUser =  _userAppService.getUser();
			joinColumn.put("tenantId", loggedInUser.getOrganization().getId().toString());
			return searchKeyValuePair(workspace, map,joinColumn);
		}
		return null;
	}

	public void checkProperties(List<String> list) throws Exception  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("id") ||
					list.get(i).replace("%20","").trim().equals("tenantId") ||
					list.get(i).replace("%20","").trim().equals("name")
					)) 
			{
				throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	public BooleanBuilder searchKeyValuePair(QWorkspaceEntity workspace, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		for (Map.Entry<String, SearchFields> details : map.entrySet()) {
			if(details.getKey().replace("%20","").trim().equals("name")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(workspace.name.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(workspace.name.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(workspace.name.ne(details.getValue().getSearchValue()));
			}
		}
		
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("tenantId")) {
				builder.and(workspace.organization.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		return builder;
	}

}


