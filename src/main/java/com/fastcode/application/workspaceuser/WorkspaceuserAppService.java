package com.fastcode.application.workspaceuser;

import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.workspaceuser.dto.*;
import com.fastcode.domain.workspaceuser.IWorkspaceuserManager;
import com.fastcode.git.service.GitService;
import com.fastcode.git.service.interfaces.IGitCompanyRepository;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.domain.model.QWorkspaceuserEntity;
import com.fastcode.domain.model.WorkspaceuserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.workspace.IWorkspaceManager;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.commons.search.*;
import com.fastcode.commons.logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.apache.commons.lang3.StringUtils;

@Service
@Validated
public class WorkspaceuserAppService implements IWorkspaceuserAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	private IWorkspaceuserManager _workspaceuserManager;

	@Autowired
	private IUserManager _userManager;
	
	@Autowired
	@Lazy
	private IUserAppService _userAppService;

	@Autowired
	private IWorkspaceManager _workspaceManager;

	@Autowired
	private IWorkspaceuserMapper mapper;

	@Autowired
	private GitService _gitService;
	
	@Autowired
	private LoggingHelper logHelper;
	
	@Autowired
	private IGitCompanyRepository _gitCompanyRepository;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateWorkspaceuserOutput create(CreateWorkspaceuserInput input, Long tenantId) throws Exception {

		WorkspaceuserEntity workspaceuser = mapper.createWorkspaceuserInputToWorkspaceuserEntity(input);
		if(input.getUserId() != null)
		{
			UserEntity foundUser = _userManager.findByIdAndTenantId(input.getUserId(), tenantId);
			WorkspaceEntity foundWorkspace = _workspaceManager.findById(input.getWorkspaceId());

			if(foundUser!=null)
			{			
				if(!checkIfWorkspaceAlreadyAssigned(foundUser, foundWorkspace))
				{
//					foundUser.addWorkspaceuser(workspaceuser);
//					foundWorkspace.addWorkspaceuser(workspaceuser);
					workspaceuser.setWorkspace(foundWorkspace);
					workspaceuser.setUser(foundUser);

					Set<AppsEntity> appsSet = foundWorkspace.getAppsSet();
					for(AppsEntity app : appsSet)
					{
						GitCompanyEntity gitCompany = _gitCompanyRepository.findByCompanyNameAndTenantId(app.getGitCompany(), tenantId);
						if(gitCompany != null) {
							GitAccountEntity gitAccount = gitCompany.getGitAccount();
							_gitService.addUserAsCollaboratorByUserId(gitAccount, foundUser.getId(),
									app.getGitCompany(), app.getGitProvider(), app.getRepositoryName());
						}
					}

					WorkspaceuserEntity createdWorkspaceuser = _workspaceuserManager.create(workspaceuser);
					return mapper.workspaceuserEntityToCreateWorkspaceuserOutput(createdWorkspaceuser);
				//	return mapper.workspaceAndUserEntityToCreateWorkspaceuserOutput(foundUser, foundWorkspace);
				}
			}
		}
		return null;

//		WorkspaceuserEntity createdWorkspaceuser = _workspaceuserManager.create(workspaceuser);
//		return mapper.workspaceuserEntityToCreateWorkspaceuserOutput(createdWorkspaceuser);
	} 

	public String createWorkspaceusers(List<CreateWorkspaceuserInput> input) throws Exception
	{
		UserEntity loggedInUser = _userAppService.getUser();
		String msg = null;
		List<CreateWorkspaceuserOutput> outputList = new ArrayList<>();
		for(CreateWorkspaceuserInput obj : input)
		{
		//	if(!_userAppService.checkIsAdmin(_userManager.FindById(obj.getUserId())))
		//	{
			CreateWorkspaceuserOutput output = create(obj, loggedInUser.getOrganization().getId());
			if(output != null)
				outputList.add(output);
			else
				msg = "Added successfully, some users already associated with the workspace or might not exists.";
		//	}
		}

		if(outputList.isEmpty())
		{
			msg = "Error occurred while adding users, try again.";
		}
		else if(msg == null)
		{
			msg = "Users added successfully.";
		}

		return msg;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateWorkspaceuserOutput update(WorkspaceuserId workspaceuserId , UpdateWorkspaceuserInput input) {

		WorkspaceuserEntity workspaceuser = mapper.updateWorkspaceuserInputToWorkspaceuserEntity(input);
		if(input.getUserId()!=null || input.getWorkspaceId()!=null)
		{
			UserEntity foundUser = _userManager.findById(input.getUserId());
			WorkspaceEntity foundWorkspace = _workspaceManager.findById(input.getWorkspaceId());

			if(foundUser!=null || foundWorkspace!=null)
			{			
				if(checkIfWorkspaceAlreadyAssigned(foundUser, foundWorkspace))
				{
					workspaceuser.setWorkspace(foundWorkspace);
					workspaceuser.setUser(foundUser);
					
					WorkspaceuserEntity updatedWorkspaceuser = _workspaceuserManager.create(workspaceuser);
					return mapper.workspaceuserEntityToUpdateWorkspaceuserOutput(updatedWorkspaceuser);
				}
			}
		}
		
		return null;
	}

	public boolean checkIfWorkspaceAlreadyAssigned(UserEntity foundUser,WorkspaceEntity foundWorkspace)
	{

		Set<WorkspaceuserEntity> userWorkspace = foundUser.getWorkspaceuserSet();
		Iterator rIterator = userWorkspace.iterator();
		while (rIterator.hasNext()) { 
			WorkspaceuserEntity ur = (WorkspaceuserEntity) rIterator.next();
			if (ur.getWorkspace() == foundWorkspace) {
				return true;
			}
		}

		return false;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(WorkspaceuserId workspaceuserId) {

		WorkspaceuserEntity existing = _workspaceuserManager.findById(workspaceuserId) ;
		_workspaceuserManager.delete(existing);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public void deleteWorkspaceusers(Long workspaceId, List<Long> userIds) throws Exception
	{
		UserEntity loggedInUser = _userAppService.getUser();
		WorkspaceEntity foundWorkspace = _workspaceManager.findById(workspaceId);
		_workspaceuserManager.deleteWorkspaceUsers(workspaceId, userIds);
		Set<AppsEntity> appsSet = foundWorkspace.getAppsSet();
		for(AppsEntity app : appsSet)
		{
			GitCompanyEntity gitCompany = _gitCompanyRepository.findByCompanyNameAndTenantId(app.getGitCompany(), loggedInUser.getOrganization().getId());
			if(gitCompany !=null) {
				GitAccountEntity gitAccount = gitCompany.getGitAccount();
				for (Long userId : userIds) {
					_gitService.removeUserAsCollaboratorByUserId(gitAccount, userId,
							app.getGitCompany(), app.getGitProvider(), app.getRepositoryName());
				}
			}
		}
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindWorkspaceuserByIdOutput findById(WorkspaceuserId workspaceuserId) {

		WorkspaceuserEntity foundWorkspaceuser = _workspaceuserManager.findById(workspaceuserId);
		if (foundWorkspaceuser == null)  
			return null ; 

		FindWorkspaceuserByIdOutput output = mapper.workspaceuserEntityToFindWorkspaceuserByIdOutput(foundWorkspaceuser);
		return output;
	}
	
	//User
	// ReST API Call - GET /workspaceuser/1/user
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetUserOutput getUser(WorkspaceuserId workspaceuserId) {

		WorkspaceuserEntity foundWorkspaceuser = _workspaceuserManager.findById(workspaceuserId);
		if (foundWorkspaceuser == null) {
			logHelper.getLogger().error("There does not exist a workspaceuser wth a id=%s", workspaceuserId);
			return null;
		}
		UserEntity re = _workspaceuserManager.getUser(workspaceuserId);
		return mapper.userEntityToGetUserOutput(re, foundWorkspaceuser);
	}

	//Workspace
	// ReST API Call - GET /workspaceuser/1/workspace
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetWorkspaceOutput getWorkspace(WorkspaceuserId workspaceuserId) {

		WorkspaceuserEntity foundWorkspaceuser = _workspaceuserManager.findById(workspaceuserId);
		if (foundWorkspaceuser == null) {
			logHelper.getLogger().error("There does not exist a workspaceuser wth a id=%s", workspaceuserId);
			return null;
		}
		WorkspaceEntity re = _workspaceuserManager.getWorkspace(workspaceuserId);
		return mapper.workspaceEntityToGetWorkspaceOutput(re, foundWorkspaceuser);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindWorkspaceuserByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<WorkspaceuserEntity> foundWorkspaceuser = _workspaceuserManager.findAll(search(search), pageable);
		List<WorkspaceuserEntity> workspaceuserList = foundWorkspaceuser.getContent();
		Iterator<WorkspaceuserEntity> workspaceuserIterator = workspaceuserList.iterator(); 
		List<FindWorkspaceuserByIdOutput> output = new ArrayList<>();

		while (workspaceuserIterator.hasNext()) {
			output.add(mapper.workspaceuserEntityToFindWorkspaceuserByIdOutput(workspaceuserIterator.next()));
		}
		return output;
	}

	public BooleanBuilder search(SearchCriteria search) throws Exception {

		QWorkspaceuserEntity workspaceuser= QWorkspaceuserEntity.workspaceuserEntity;
		if(search != null) {
			if(search.getType()==case1)
			{
				return searchAllProperties(workspaceuser, search.getValue(),search.getOperator());
			}
			else if(search.getType()==case2)
			{
				List<String> keysList = new ArrayList<String>();
				for(SearchFields f: search.getFields())
				{
					keysList.add(f.getFieldName());
				}
				checkProperties(keysList);
				return searchSpecificProperty(workspaceuser,keysList,search.getValue(),search.getOperator());
			}
			else if(search.getType()==case3)
			{
				Map<String,SearchFields> map = new HashMap<>();
				for(SearchFields fieldDetails: search.getFields())
				{
					map.put(fieldDetails.getFieldName(),fieldDetails);
				}
				List<String> keysList = new ArrayList<String>(map.keySet());
				checkProperties(keysList);
				return searchKeyValuePair(workspaceuser, map,search.getJoinColumns());
			}

		}
		return null;
	}

	public BooleanBuilder searchAllProperties(QWorkspaceuserEntity workspaceuser,String value,String operator) {
		BooleanBuilder builder = new BooleanBuilder();

		if(operator.equals("contains")) {
		}
		else if(operator.equals("equals"))
		{
			if(value.equalsIgnoreCase("true") || value.equalsIgnoreCase("false")) {
			}
			else if(StringUtils.isNumeric(value)){
			}
			else if(SearchUtils.stringToDate(value)!=null) {
			}
		}

		return builder;
	}

	public void checkProperties(List<String> list) throws Exception {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("userId")||
					list.get(i).replace("%20","").trim().equals("workspace") ||
					list.get(i).replace("%20","").trim().equals("workspaceId") ||
					list.get(i).replace("%20","").trim().equals("user"))) 
			{
				throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	public BooleanBuilder searchSpecificProperty(QWorkspaceuserEntity workspaceuser,List<String> list,String value,String operator)  {
		BooleanBuilder builder = new BooleanBuilder();

		for (int i = 0; i < list.size(); i++) {
			if(list.get(i).replace("%20","").trim().equals("userId")) {
				builder.or(workspaceuser.user.id.eq(Long.parseLong(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("workspaceId")) {
				builder.or(workspaceuser.workspace.id.eq(Long.parseLong(value)));
			}
		}
		return builder;
	}

	public BooleanBuilder searchKeyValuePair(QWorkspaceuserEntity workspaceuser, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("userId")) {
				builder.and(workspaceuser.user.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("workspaceId")) {
				builder.and(workspaceuser.workspace.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		return builder;
	}

	public WorkspaceuserId parseWorkspaceuserKey(String keysString) {

		String[] keyEntries = keysString.split(",");
		WorkspaceuserId workspaceuserId = new WorkspaceuserId();

		Map<String,String> keyMap = new HashMap<String,String>();
		if(keyEntries.length > 1) {
			for(String keyEntry: keyEntries)
			{
				String[] keyEntryArr = keyEntry.split(":");
				if(keyEntryArr.length > 1) {
					keyMap.put(keyEntryArr[0], keyEntryArr[1]);					
				}
				else {
					return null;
				}
			}
		}
		else {
			return null;
		}

		workspaceuserId.setWorkspaceId(Long.valueOf(keyMap.get("workspaceId")));
		workspaceuserId.setUserId(Long.valueOf(keyMap.get("userId")));
		return workspaceuserId;

	}	

}
