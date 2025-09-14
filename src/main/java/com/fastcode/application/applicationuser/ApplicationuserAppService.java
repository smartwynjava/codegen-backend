package com.fastcode.application.applicationuser;

import com.fastcode.application.applicationuser.dto.*;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.domain.applicationuser.IApplicationuserManager;
import com.fastcode.domain.model.QApplicationuserEntity;
import com.fastcode.domain.model.RoleEntity;
import com.fastcode.domain.model.ApplicationuserEntity;
import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceuserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.domain.workspaceuser.IWorkspaceuserManager;
import com.fastcode.git.service.GitService;
import com.fastcode.git.service.interfaces.IGitCompanyRepository;
import com.fastcode.domain.apps.IAppsManager;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.commons.search.*;
import com.fastcode.commons.logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.Map;
import java.util.Set;
import java.util.List;
import java.util.HashMap;
import java.util.Iterator;
import java.util.ArrayList;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Validated
public class ApplicationuserAppService implements IApplicationuserAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	private IApplicationuserManager _applicationuserManager;

	@Autowired
	private IWorkspaceuserManager _workspaceuserManager;

	@Autowired
	private IUserManager _userManager;

	@Autowired
	@Lazy
	private IUserAppService _userService;

	@Autowired
	private IAppsManager _applicationManager;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private IApplicationuserMapper mapper;

	@Autowired
	private IGitCompanyRepository _gitCompanyRepository;

	@Autowired
	private GitService _gitService;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateApplicationuserOutput create(CreateApplicationuserInput input) {

		ApplicationuserEntity applicationuser = mapper.createApplicationuserInputToApplicationuserEntity(input);

		if(input.getUserId()!=null)
		{
			UserEntity foundUser = _userManager.findById(input.getUserId());
			AppsEntity foundApplication = _applicationManager.findById(input.getApplicationId());

			if(foundUser!=null)
			{		
				WorkspaceuserEntity foundWorkspaceuser = _workspaceuserManager.findById(new WorkspaceuserId(foundApplication.getWorkspace().getId(),foundUser.getId()));
				if(!checkIfApplicationAlreadyAssigned(foundUser, foundApplication) && (foundWorkspaceuser == null ||  input.getRevoked()))
				{
					//					applicationuser.setApplication(foundApplication);
					//					applicationuser.setUser(foundUser);
					//					applicationuser.setRevoked(input.getRevoked());
					foundUser.addApplicationuser(applicationuser);
					foundApplication.addApplicationuser(applicationuser);

					//					ApplicationuserEntity createdApplicationuser = _applicationuserManager.create(applicationuser);
					return mapper.applicationAndUserEntityToCreateApplicationuserOutput(foundApplication, foundUser);
				}
			}
		}

		return null;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public Boolean grantAccess(CreateApplicationuserInput input) throws Exception {

		UserEntity loggedInUser = _userService.getUser();
		ApplicationuserEntity applicationuser = mapper.createApplicationuserInputToApplicationuserEntity(input);

		if(input.getUserId()!=null)
		{
			UserEntity foundUser = _userManager.findByIdAndTenantId(input.getUserId(), loggedInUser.getOrganization().getId());
			AppsEntity foundApplication = _applicationManager.findByIdAndTenantId(input.getApplicationId(), loggedInUser.getOrganization().getId());

			if(foundUser!=null) {
				GitCompanyEntity gitCompany = _gitCompanyRepository.findByCompanyNameAndTenantId(foundApplication.getGitCompany(), foundUser.getOrganization().getId());
				GitAccountEntity gitAccount =null;
				if (gitCompany != null) {
					gitAccount = gitCompany.getGitAccount();
				}
				//				WorkspaceuserEntity foundWorkspaceuser = _workspaceuserManager.findById(new WorkspaceuserId(foundApplication.getWorkspace().getId(),foundUser.getId()));
				//				if(foundWorkspaceuser !=null)
				//				{
				ApplicationuserEntity foundAppUser = _applicationuserManager.findById(new ApplicationuserId(foundApplication.getId(), foundUser.getId()));
				if(foundAppUser !=null)
				{
					if(foundAppUser.getRevoked()) {
						foundAppUser.setRevoked(false);
						_applicationuserManager.update(foundAppUser);
					}
				}

				//				}
				else 
				{
					applicationuser.setApplication(foundApplication);
					applicationuser.setUser(foundUser);
					applicationuser.setRevoked(false);
					_applicationuserManager.create(applicationuser);
					//					if(gitAccount != null) {
					//						_gitService.addUserAsCollaboratorByUserId(gitAccount, foundUser.getId(), foundApplication.getGitCompany(), foundApplication.getGitProvider(),
					//								foundApplication.getRepositoryName());
					//					}
					//					return true;

				}
				if(gitAccount != null) {
					_gitService.addUserAsCollaboratorByUserId(gitAccount, foundUser.getId(), foundApplication.getGitCompany(), foundApplication.getGitProvider(),
							foundApplication.getRepositoryName());
				}
				return true;
			}
		}


		return false;

	}

	public String grantApplicationAccessToUsers(List<CreateApplicationuserInput> input) throws Exception
	{
		String msg = null;
		Boolean output =null;
		for(CreateApplicationuserInput obj : input)
		{
			output = grantAccess(obj);
			if(!output)
				msg = "Added successfully, some users already has access to application or might not exists.";
		}

		if(output == null)
		{
			msg = "Error occurred while granting access, try again.";
		}
		else if(msg == null)
		{
			msg = "Access granted successfully.";
		}

		return msg;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public Boolean revokeAccess(CreateApplicationuserInput input) throws Exception {

		UserEntity loggedInUser = _userService.getUser();
		ApplicationuserEntity applicationuser = mapper.createApplicationuserInputToApplicationuserEntity(input);

		if(input.getUserId()!=null)
		{
			UserEntity foundUser = _userManager.findByIdAndTenantId(input.getUserId(), loggedInUser.getOrganization().getId());
			AppsEntity foundApplication = _applicationManager.findByIdAndTenantId(input.getApplicationId(), loggedInUser.getOrganization().getId());

			if(foundUser!=null)
			{		
				GitCompanyEntity gitCompany = _gitCompanyRepository.findByCompanyNameAndTenantId(foundApplication.getGitCompany(), foundApplication.getOrganization().getId());
				GitAccountEntity gitAccount = null;
				if (gitCompany != null) {
					gitAccount = gitCompany.getGitAccount();
				}

//				WorkspaceuserEntity foundWorkspaceuser = _workspaceuserManager.findById(new WorkspaceuserId(foundApplication.getWorkspace().getId(),foundUser.getId()));
//				if(foundWorkspaceuser !=null)
//				{
//					applicationuser.setApplication(foundApplication);
//					applicationuser.setUser(foundUser);
//					applicationuser.setRevoked(true);
//					_applicationuserManager.create(applicationuser);
//					if(gitAccount != null) {
//						_gitService.addUserAsCollaboratorByUserId(gitAccount, foundUser.getId(), foundApplication.getGitCompany(), foundApplication.getGitProvider(),
//								foundApplication.getRepositoryName());
//					}
//					return true;
//				}
//				else 
//				{
					ApplicationuserEntity foundAppUser = _applicationuserManager.findById(new ApplicationuserId(foundApplication.getId(), foundUser.getId()));
					if(foundAppUser != null)
					{
						if(!foundAppUser.getRevoked()) {
							foundAppUser.setRevoked(true);
							_applicationuserManager.update(foundAppUser);
						}
						
					}
					else {
						applicationuser.setApplication(foundApplication);
						applicationuser.setUser(foundUser);
						applicationuser.setRevoked(true);
						_applicationuserManager.create(applicationuser);
						
					}
					
					if(gitAccount != null) {
						_gitService.removeUserAsCollaboratorByUserId(gitAccount, foundUser.getId(), foundApplication.getGitCompany(), foundApplication.getGitProvider(),
								foundApplication.getRepositoryName());
					}
					return true;
			}
		}

		return false;
	}

	public String revokeApplicationAccessToUsers(List<CreateApplicationuserInput> input) throws Exception
	{
		String msg = null;
		Boolean output = null;
		for(CreateApplicationuserInput obj : input)
		{
			//			if(!_userAppService.checkIsAdmin(_userManager.FindById(obj.getUserId())))
			//			{
			output = revokeAccess(obj);
			if(!output)
				msg = "Revoked successfully, some users already revoked from application or might not exists.";
			//			}
		}

		if(output==null)
		{
			msg = "Error occurred while revoking access, try again.";
		}
		else if(msg == null)
		{
			msg = "Access revoked successfully.";
		}

		return msg;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateApplicationuserOutput update(ApplicationuserId applicationuserId , UpdateApplicationuserInput input) {

		ApplicationuserEntity applicationuser = mapper.updateApplicationuserInputToApplicationuserEntity(input);

		if(input.getUserId() != null || input.getApplicationId() != null)
		{
			UserEntity foundUser = _userManager.findById(input.getUserId());
			AppsEntity foundApplication = _applicationManager.findById(input.getApplicationId());

			if(foundUser != null || foundApplication != null)
			{			
				if(checkIfApplicationAlreadyAssigned(foundUser, foundApplication))
				{
					applicationuser.setApplication(foundApplication);
					applicationuser.setUser(foundUser);
					applicationuser.setRevoked(input.getRevoked());

					ApplicationuserEntity updatedApplicationuser = _applicationuserManager.update(applicationuser);
					return mapper.applicationuserEntityToUpdateApplicationuserOutput(updatedApplicationuser);
				}
			}
		}

		return null;
	}

	public boolean checkIfApplicationAlreadyAssigned(UserEntity foundUser,AppsEntity foundApplication)
	{

		Set<ApplicationuserEntity> userApplication = foundUser.getApplicationuserSet();

		Iterator pIterator = userApplication.iterator();
		while (pIterator.hasNext()) { 
			ApplicationuserEntity pe = (ApplicationuserEntity) pIterator.next();
			if (pe.getApplication() == foundApplication ) {
				return true;
			}
		}

		return false;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(ApplicationuserId applicationuserId) {

		ApplicationuserEntity existing = _applicationuserManager.findById(applicationuserId) ; 
		_applicationuserManager.delete(existing);

	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void deleteApplicationusers(Long applicationId, List<Long> userIds)
	{
		_applicationuserManager.deleteApplicationUsers(applicationId, userIds);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindApplicationuserByIdOutput findById(ApplicationuserId applicationuserId ) {

		ApplicationuserEntity foundApplicationuser = _applicationuserManager.findById(applicationuserId);
		if (foundApplicationuser == null)  
			return null ; 

		FindApplicationuserByIdOutput output=mapper.applicationuserEntityToFindApplicationuserByIdOutput(foundApplicationuser); 
		return output;
	}
	//User
	// ReST API Call - GET /applicationuser/1/user
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetUserOutput getUser(ApplicationuserId applicationuserId ) {

		ApplicationuserEntity foundApplicationuser = _applicationuserManager.findById(applicationuserId);
		if (foundApplicationuser == null) {
			logHelper.getLogger().error("There does not exist a applicationuser wth a id=%s", applicationuserId);
			return null;
		}
		UserEntity re = _applicationuserManager.getUser(applicationuserId);
		return mapper.userEntityToGetUserOutput(re, foundApplicationuser);
	}

	//Application
	// ReST API Call - GET /applicationuser/1/application
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetApplicationOutput getApplication(ApplicationuserId applicationuserId ) {

		ApplicationuserEntity foundApplicationuser = _applicationuserManager.findById(applicationuserId);
		if (foundApplicationuser == null) {
			logHelper.getLogger().error("There does not exist a applicationuser wth a id=%s", applicationuserId);
			return null;
		}
		AppsEntity re = _applicationuserManager.getApplication(applicationuserId);
		return mapper.applicationEntityToGetApplicationOutput(re, foundApplicationuser);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindApplicationuserByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<ApplicationuserEntity> foundApplicationuser = _applicationuserManager.findAll(search(search), pageable);
		List<ApplicationuserEntity> applicationuserList = foundApplicationuser.getContent();
		Iterator<ApplicationuserEntity> applicationuserIterator = applicationuserList.iterator(); 
		List<FindApplicationuserByIdOutput> output = new ArrayList<>();

		while (applicationuserIterator.hasNext()) {
			output.add(mapper.applicationuserEntityToFindApplicationuserByIdOutput(applicationuserIterator.next()));
		}
		return output;
	}

	public BooleanBuilder search(SearchCriteria search) throws Exception {

		QApplicationuserEntity applicationuser= QApplicationuserEntity.applicationuserEntity;
		if(search != null) {
			if(search.getType()==case1)
			{
				return searchAllProperties(applicationuser, search.getValue(),search.getOperator());
			}
			else if(search.getType()==case2)
			{
				List<String> keysList = new ArrayList<String>();
				for(SearchFields f: search.getFields())
				{
					keysList.add(f.getFieldName());
				}
				checkProperties(keysList);
				return searchSpecificProperty(applicationuser,keysList,search.getValue(),search.getOperator());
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
				return searchKeyValuePair(applicationuser, map,search.getJoinColumns());
			}

		}
		return null;
	}

	public BooleanBuilder searchAllProperties(QApplicationuserEntity applicationuser,String value,String operator) {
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

	public void checkProperties(List<String> list) throws Exception  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("userId")||
					list.get(i).replace("%20","").trim().equals("application") ||
					list.get(i).replace("%20","").trim().equals("applicationId") ||
					list.get(i).replace("%20","").trim().equals("user")
					)) 
			{
				throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	public BooleanBuilder searchSpecificProperty(QApplicationuserEntity applicationuser,List<String> list,String value,String operator)  {
		BooleanBuilder builder = new BooleanBuilder();

		for (int i = 0; i < list.size(); i++) {

			if(list.get(i).replace("%20","").trim().equals("userId")) {
				builder.or(applicationuser.user.id.eq(Long.parseLong(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("applicationId")) {
				builder.or(applicationuser.application.id.eq(Long.parseLong(value)));
			}
		}
		return builder;
	}

	public BooleanBuilder searchKeyValuePair(QApplicationuserEntity applicationuser, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {

			if(joinCol != null && joinCol.getKey().equals("userId")) {
				builder.and(applicationuser.user.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("applicationId")) {
				builder.and(applicationuser.application.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		return builder;
	}

	public ApplicationuserId parseApplicationuserKey(String keysString) {

		String[] keyEntries = keysString.split(",");
		ApplicationuserId applicationuserId = new ApplicationuserId();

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

		applicationuserId.setApplicationId(Long.valueOf(keyMap.get("applicationId")));
		applicationuserId.setUserId(Long.valueOf(keyMap.get("userId")));
		return applicationuserId;
	}	


}


