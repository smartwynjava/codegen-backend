package com.fastcode.application.authorization.user;

import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.application.authorization.user.dto.*;
import com.fastcode.application.coder.ICoderService;
import com.fastcode.application.coder.dto.CoderUserOutput;
import com.fastcode.application.coder.dto.CoderWorkspaceOutput;
import com.fastcode.application.workspace.IWorkspaceAppService;
import com.fastcode.application.workspace.IWorkspaceMapper;
import com.fastcode.application.workspace.dto.FindWorkspaceByIdOutput;
import com.fastcode.application.workspaceuser.IWorkspaceuserAppService;
import com.fastcode.application.workspaceuser.dto.CreateWorkspaceuserInput;
import com.fastcode.domain.applicationuser.IApplicationuserManager;
import com.fastcode.domain.apps.IAppsManager;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.irepository.ICoderUserInfoRepository;
import com.fastcode.domain.irepository.IUserRepository;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.UserroleEntity;
import com.fastcode.domain.model.WorkspaceuserEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.fastcode.domain.organization.IOrganizationManager;
import com.fastcode.domain.workspaceuser.IWorkspaceuserManager;
import com.fastcode.email.application.mail.IEmailService;
import com.fastcode.git.service.GithubService;
import com.fastcode.git.service.GitlabService;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.git.service.interfaces.IGitAccountRepository;
import com.fastcode.git.service.interfaces.IGitCompanyRepository;
import com.fastcode.security.SecurityUtils;
import com.fastcode.domain.model.ApplicationuserEntity;
import com.fastcode.domain.model.ApplicationuserId;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.CoderUserInfoEntity;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.domain.model.OrganizationEntity;
import com.fastcode.domain.model.QUserEntity;
import com.querydsl.core.BooleanBuilder;

import liquibase.hub.model.Organization;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.validation.annotation.Validated;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.apache.commons.lang3.StringUtils;
import org.hibernate.Hibernate;

import static java.util.Collections.EMPTY_LIST;

import java.util.*;

@Service
@Validated
public class UserAppService implements IUserAppService {
	
	public static final long PASSWORD_TOKEN_EXPIRATION_TIME = 3_600_000; // 1 hour86400000

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	private IUserManager _userManager;

	@Autowired
	private IUserRepository userRepository;

	@Autowired
	private IGitCompanyRepository gitCompanyRepository;

	@Lazy
	@Autowired
	private GithubService githubService;

	@Lazy
	@Autowired
	private GitlabService gitlabService;

	@Autowired
	private IGitAccountRepository gitAccountRepository;

	@Autowired
	private IUserMapper mapper;

	@Autowired
	private IWorkspaceMapper workspaceMapper;

	@Lazy
	@Autowired 
	private IWorkspaceAppService workspaceAppService;
	
	@Autowired 
	private IWorkspaceuserAppService workspaceUserAppService;

	@Autowired
	private IAppsManager _appsManager;

	@Autowired
	private IWorkspaceuserManager _workspaceUserManager;

	@Autowired
	private IApplicationuserManager _appUserManager;
	
	@Autowired
	private IOrganizationManager _organizationManager;

	@Autowired 
	private IGitAccountRepository _gitAccountRepository;

    @Autowired
    private IEmailService _emailService;
    
    @Autowired
    private ICoderService coderService;
    
	@Autowired 
	private ICoderUserInfoRepository coderUserInfoRepository;

	public void saveToken(String code, GitProvider gitProvider) throws Exception {
		UserEntity loggedInUser = getUser();
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitProvider.getValue(),true, loggedInUser.getOrganization().getId());
		
		if(gitAccount == null) {
			gitAccount = new GitAccountEntity();
			gitAccount.setGitProvider(gitProvider.getValue());
			gitAccount.setOrganization(loggedInUser.getOrganization());
			gitAccount = gitAccountRepository.save(gitAccount);
		}

		if (gitProvider.equals(GitProvider.GITHUB)) {
			gitAccount.setGitOAuthToken(code);
			gitAccount = this.githubService.getSyncedUserFromGitProvider(gitAccount);
		} else if (gitProvider.equals(GitProvider.GITLAB)) {
			gitAccount.setGitOAuthToken(code);
			gitAccount = this.gitlabService.getSyncedUserFromGitProvider(gitAccount);
		}

		gitAccountRepository.save(gitAccount);
	
	}

	@Transactional(readOnly = true)
	public Collection<GitCompanyEntity> getOrganizations(GitProvider gitProvider) {
		UserEntity loggedInUser = getUser();
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitProvider.getValue(),true, loggedInUser.getOrganization().getId());
		if(gitAccount == null)
		{
			return null;
		}
		
		Set<GitCompanyEntity> gitCompanies = gitCompanyRepository.findAllByGitAccountAndOrganization(gitAccount, loggedInUser.getOrganization());
		Hibernate.initialize(gitCompanies);
		return gitCompanies;
	}

	@Transactional(readOnly = true)
	public List<String> getProjects(String organizationName, GitProvider gitProvider) {
		Collection<GitCompanyEntity> organizations = this.getOrganizations(gitProvider);
		if (organizations.isEmpty() || organizations.size() == 0) {
			return EMPTY_LIST;
		}
		Optional<GitCompanyEntity> organization = organizations.stream().filter(test -> test.getName().equals
				(organizationName)).findFirst();
		if (!organization.isPresent()) {
			return EMPTY_LIST;
		} else {
			List<String> projects = organization.get().getGitProjects();
			Hibernate.initialize(projects);
			return projects;
		}
	}
	
	@Transactional
	public void removeGitConfig(GitProvider gitProvider)
	{
		UserEntity loggedInUser = getUser();
		GitAccountEntity gitAccount = _gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitProvider.getValue(), true, loggedInUser.getOrganization().getId());
		if(gitAccount !=null)
		{
			_gitAccountRepository.delete(gitAccount);
		}
	}

	@Transactional(readOnly = true)
	public UserEntity getUser() {
		return userRepository.findByUserName(SecurityUtils.getCurrentUserLogin().orElse(null));
	}
	
	public UserProfile getProfile(FindUserByIdOutput user) {
		return mapper.findUserByIdOutputToUserProfile(user);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateUserOutput create(CreateUserInput input, String clientUrl) throws Exception {
		UserEntity user = mapper.createUserInputToUserEntity(input);	
		OrganizationEntity org = _organizationManager.findByName(input.getTenant());
		user.setOrganization(org);
		user.setCreatedAt(new Date());
		UserEntity createdUser = _userManager.create(user);

		List<GitAccountEntity> gitAccountList = createGitAccount(input.getGithubUsername(), input.getGitlabUsername(),user);
		CreateUserOutput output = mapper.userEntityToCreateUserOutput(createdUser);
		for(GitAccountEntity gitAccount : gitAccountList)
		{
		if(gitAccount.getGitProvider().equals(GitProvider.GITHUB.getValue()))
			output.setGithubUsername(gitAccount.getGitUser());
		else if(gitAccount.getGitProvider().equals(GitProvider.GITLAB.getValue()))
			output.setGitlabUsername(gitAccount.getGitUser());
		}
		
		assignDefaultWorkspaceToUser(createdUser);
		if(clientUrl !=null) {
			sendVerificationEmail(clientUrl,user.getEmailAddress());
		}
		
//		input.setCoderOrgId(org.getCoderOrganizationId());
//		CoderUserOutput coderUser = coderService.createUser(input);
//		String coderToken = coderService.generateUserToken(coderUser.getId());
//		CoderUserInfoEntity cui = new CoderUserInfoEntity();
//		cui.setCoderUserId(coderUser.getId());
//		cui.setCoderUserToken(coderToken);
//		cui.setOrganization(org);
//		cui.setUserId(createdUser.getId());
//		cui.setUser(createdUser);
//		coderUserInfoRepository.save(cui);
		
		return output;
	}
	
	private void sendVerificationEmail(String clientUrl, String emailAddress) {

        String subject = "Welcome to fastCode";
        String emailText =
            "To access your account, click the link below:\n" +
            clientUrl;
        

        _emailService.sendEmail(_emailService.buildEmail(emailAddress, subject, emailText, "fastCode"));
    }
	
	public OrganizationEntity createOrganizationEntity(UserEntity user) {
		OrganizationEntity organization = new OrganizationEntity();
		organization.setName(user.getUserName());
		
		return  _organizationManager.create(organization);
		
	}
	
	public void assignDefaultWorkspaceToUser (UserEntity user) throws Exception {
		
		 List<FindWorkspaceByIdOutput> workspacesList = workspaceAppService.findByTenantId(user.getOrganization().getId());
		 CreateWorkspaceuserInput workspaceUser = new CreateWorkspaceuserInput();
		 workspaceUser.setUserId(user.getId());
		 workspaceUser.setWorkspaceId(workspacesList.get(0).getId());
		 
		 workspaceUserAppService.create(workspaceUser, user.getOrganization().getId());
	}

	public List<GitAccountEntity> createGitAccount(String gitHubUser, String gitLabUser, UserEntity user)
	{  
		
		List<GitAccountEntity> list = new ArrayList<>();
		
		if(!StringUtils.isBlank(gitHubUser))
		{
			GitAccountEntity gitHubAccount = _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(user.getId(), GitProvider.GITHUB.getValue(), user.getOrganization().getId());
			if (gitHubAccount == null)
			{
				gitHubAccount = new GitAccountEntity();
			}
			
			gitHubAccount.setUser(user);
			gitHubAccount.setOrganization(user.getOrganization());
			gitHubAccount.setGitUser(gitHubUser);
			gitHubAccount.setGitEmail(user.getEmailAddress());
			gitHubAccount.setGitProvider("github");
			gitHubAccount.setIsCompanyAccount(false);                                                                                     
			gitHubAccount = _gitAccountRepository.save(gitHubAccount);
			list.add(gitHubAccount);
		}

		if(!StringUtils.isBlank(gitLabUser))
		{
			GitAccountEntity gitLabAccount = _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(user.getId(), GitProvider.GITLAB.getValue(), user.getOrganization().getId());
			if (gitLabAccount == null)
			{
				gitLabAccount = new GitAccountEntity();
			}
			gitLabAccount.setUser(user);
			gitLabAccount.setOrganization(user.getOrganization());
			gitLabAccount.setGitUser(gitLabUser);
			gitLabAccount.setGitProvider("gitlab");
			gitLabAccount.setIsCompanyAccount(false);
			gitLabAccount = _gitAccountRepository.save(gitLabAccount);
			list.add(gitLabAccount);
		}

		return list;

	}

	public Boolean checkGitAccountByGitUser(String gitHubUser, String gitLabUser)
	{
		UserEntity loggedInUser = getUser();
		Boolean status = false;
		GitAccountEntity gitHubAccount = null;
		GitAccountEntity gitLabAccount = null;
		
		if(StringUtils.isBlank(gitHubUser) && StringUtils.isBlank(gitLabUser))
		{
			 return false;
		}
		
		if(!StringUtils.isBlank(gitHubUser))
		{
			gitHubAccount=_gitAccountRepository.findByProviderNameAndGitUserAndTenantId(GitProvider.GITHUB.getValue(),gitHubUser, loggedInUser.getOrganization().getId());
		
		}
		
		if(!StringUtils.isBlank(gitLabUser))
		{
			gitLabAccount=_gitAccountRepository.findByProviderNameAndGitUserAndTenantId(GitProvider.GITLAB.getValue(), gitLabUser, loggedInUser.getOrganization().getId());
		}

		if(gitHubAccount != null || gitLabAccount != null)
		{
			status = true;
		}
		
		return status;
	}

	public Boolean checkGitAccountByUserId(String gitHubUser, String gitLabUser, Long userId)
	{
		UserEntity loggedInUser = getUser();
		Boolean status = false;
		GitAccountEntity gitHubAccount = null;
		GitAccountEntity gitLabAccount = null;
		
		if(StringUtils.isBlank(gitHubUser) && StringUtils.isBlank(gitLabUser))
		{
			 return false;
		}
		
		if(!StringUtils.isBlank(gitHubUser))
		{
			gitHubAccount=_gitAccountRepository.findByProviderNameAndGitUserAndTenantId(GitProvider.GITHUB.getValue(),gitHubUser, loggedInUser.getOrganization().getId());
		
		}
		
		if(!StringUtils.isBlank(gitLabUser))
		{
			gitLabAccount=_gitAccountRepository.findByProviderNameAndGitUserAndTenantId(GitProvider.GITLAB.getValue(), gitLabUser, loggedInUser.getOrganization().getId());
		}

		
		if(gitHubAccount != null && gitHubAccount.getUser().getId() != userId)
		{
			status = true;
		}
		
		if(gitLabAccount != null && gitLabAccount.getUser().getId() != userId)
		{
			status = true;
		}
		
		return status;
	}


//	public UserroleEntity assignUserRole(UserEntity user, RoleEntity role)
//	{
//		UserroleEntity createdUserrole = new UserroleEntity();
//	//	createdUserrole.setRole(role);
//	//	createdUserrole.setUser(user);
//		createdUserrole.setUserId(user.getId());
//		createdUserrole.setRoleId(role.getId());
//		user.addUserrole(createdUserrole);
//		role.addUserrole(createdUserrole);
//	//	createdUserrole = _userroleManager.create(createdUserrole);
//
//		return createdUserrole;
//	}

//	public UserroleEntity updateUserRole(Long userId, RoleEntity foundRole)
//	{
//		UserEntity foundUser = _userManager.findById(userId);
//		Set<UserroleEntity> userRole = foundUser.getUserroleSet();
//		Iterator rIterator = userRole.iterator();
//		while (rIterator.hasNext()) { 
//			UserroleEntity ur = (UserroleEntity) rIterator.next();
//			if (ur.getUserId() == foundUser.getId()) {
//				if(ur.getRoleId() != foundRole.getId())
//				{
//					foundUser.removeUserrole(ur);
//					foundRole.removeUserrole(ur);
//					//_userroleManager.delete(ur);
//					return assignUserRole(foundUser, foundRole);
//				}
//			}
//		}
//		return null;
//	}

	public List<GitAccountEntity> updateGitAccount(String gitHubUser, String gitLabUser, Long userId, Long tenantId) {
		UserEntity user = _userManager.findByIdAndTenantId(userId, tenantId);

		List<GitAccountEntity> gitAccount = createGitAccount(gitHubUser, gitLabUser, user);
		return gitAccount;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateUserOutput update(Long userId, UpdateUserInput input) {

		UserEntity user = mapper.updateUserInputToUserEntity(input);
		user.setOrganization(_organizationManager.findById(input.getTenantId()));
	//	RoleEntity foundRole = _roleManager.findById(input.getRoleId());
	//	updateUserRole(user.getId(), foundRole);
		List<GitAccountEntity> gitAccountList = updateGitAccount(input.getGithubUsername(), input.getGitlabUsername(), userId, input.getTenantId());
		UserEntity updatedUser = _userManager.update(user);
		UpdateUserOutput output =  mapper.userEntityToUpdateUserOutput(updatedUser);
		for(GitAccountEntity gitAccount : gitAccountList) {
		if(gitAccount.getGitProvider().equals(GitProvider.GITHUB.getValue()))
			output.setGithubUsername(gitAccount.getGitUser());
		if(gitAccount.getGitProvider().equals(GitProvider.GITLAB.getValue()))
			output.setGitlabUsername(gitAccount.getGitUser());
		}
		return output;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long userId, Long tenantId) {

		UserEntity existing = _userManager.findByIdAndTenantId(userId, tenantId) ; 
		_userManager.delete(existing);

	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserByIdOutput findById(Long userId) {

		UserEntity foundUser = _userManager.findById(userId);
		if (foundUser == null)  
			return null ; 

//		RoleEntity role = findRoleByUser(foundUser);
		FindUserByIdOutput output = mapper.userEntityToFindUserByIdOutput(foundUser); 
		GitAccountEntity githubAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITHUB.getValue(), foundUser.getOrganization().getId());
		if(githubAccount !=null) {
		output.setGithubUsername(githubAccount.getGitUser());
		}
		GitAccountEntity gitlabAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITLAB.getValue(), foundUser.getOrganization().getId());
		if(gitlabAccount !=null) {
		output.setGitlabUsername(gitlabAccount.getGitUser());
		}
		return output;
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserByIdOutput findByIdAndTenantId(Long userId, Long tenantId) {

		UserEntity foundUser = _userManager.findByIdAndTenantId(userId, tenantId);
		if (foundUser == null)  
			return null ; 

		FindUserByIdOutput output = mapper.userEntityToFindUserByIdOutput(foundUser); 
		GitAccountEntity githubAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITHUB.getValue(), tenantId);
		if(githubAccount !=null) {
		output.setGithubUsername(githubAccount.getGitUser());
		}
		GitAccountEntity gitlabAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITLAB.getValue(), tenantId);
		if(gitlabAccount !=null) {
		output.setGitlabUsername(gitlabAccount.getGitUser());
		}
		return output;
	}

//	public RoleEntity findRoleByUser(UserEntity foundUser)
//	{
//		Set<UserroleEntity> userRole = foundUser.getUserroleSet();
//		for(UserroleEntity ur : userRole)
//		{
//			if(ur.getUserId() == foundUser.getId())
//			{
//				RoleEntity role = _roleManager.findById(ur.getRoleId());
//				return role;
//			}
//		}
//
//		return null;
//	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserByNameOutput findByUserNameAndTenantId(String userName, Long tenantId) {
       
		UserEntity foundUser = _userManager.findByUserNameAndTenantId(userName, tenantId);
		if (foundUser == null) {
			return null;
		}
		
		return  mapper.userEntityToFindUserByNameOutput(foundUser);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserByNameOutput findByUserNameAndTenantName(String userName, String tenantName) {
		
		UserEntity foundUser = _userManager.findByUserNameAndTenantName(userName, tenantName);
		if (foundUser == null) {
			return null;
		}
		
		return  mapper.userEntityToFindUserByNameOutput(foundUser);
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserByNameOutput findByUserName(String userName) {
       
		UserEntity foundUser = _userManager.findByUserName(userName);
		if (foundUser == null) {
			return null;
		}
		
		return  mapper.userEntityToFindUserByNameOutput(foundUser);
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserByNameOutput findByEmailAddressAndTenantId(String emailAddress, Long tenantId) {

		UserEntity foundUser = _userManager.findByEmailAddressAndTenantId(emailAddress, tenantId);
		if (foundUser == null) {
			return null;
		}
	
		return  mapper.userEntityToFindUserByNameOutput(foundUser);
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserByNameOutput findByEmailAddress(String emailAddress) {

		UserEntity foundUser = _userManager.findByEmailAddress(emailAddress);
		if (foundUser == null) {
			return null;
		}
	
		return  mapper.userEntityToFindUserByNameOutput(foundUser);
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public void updateUserData(FindUserWithAllFieldsByIdOutput user)
	{
		UserEntity foundUser = mapper.findUserWithAllFieldsByIdOutputToUserEntity(user);
		foundUser.setOrganization(_organizationManager.findById(user.getTenantId()));
		
		_userManager.update(foundUser);
	}
	
	public UserProfile updateUserProfile(FindUserWithAllFieldsByIdOutput user, UserProfile userProfile)
	{
		UpdateUserInput userInput = mapper.findUserWithAllFieldsByIdOutputAndUserProfileToUpdateUserInput(user, userProfile);
		userInput.setTenantId(user.getTenantId());
		UpdateUserOutput output = update(user.getId(),userInput);
		
		return mapper.updateUserOutputToUserProfile(output);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserWithAllFieldsByIdOutput findWithAllFieldsByIdAndTenantId(Long userId, Long tenantId) {

		UserEntity foundUser = _userManager.findByIdAndTenantId(userId, tenantId);
		if (foundUser == null)  
			return null ; 
//		RoleEntity role = findRoleByUser(foundUser);
		
		FindUserWithAllFieldsByIdOutput output = mapper.userEntityToFindUserWithAllFieldsByIdOutput(foundUser); 
		GitAccountEntity githubAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITHUB.getValue(), tenantId);
		if(githubAccount !=null) {
		output.setGithubUsername(githubAccount.getGitUser());
		}
		GitAccountEntity gitlabAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITLAB.getValue(), tenantId);
		if(gitlabAccount !=null) {
		output.setGitlabUsername(gitlabAccount.getGitUser());
		}
		return output;
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindUserWithAllFieldsByIdOutput findWithAllFieldsById(Long userId) {
	
		UserEntity foundUser = _userManager.findById(userId);
		if (foundUser == null)  
			return null ; 
//		RoleEntity role = findRoleByUser(foundUser);
		
		FindUserWithAllFieldsByIdOutput output=mapper.userEntityToFindUserWithAllFieldsByIdOutput(foundUser); 
		GitAccountEntity githubAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITHUB.getValue(), foundUser.getOrganization().getId());
		if(githubAccount !=null) {
		output.setGithubUsername(githubAccount.getGitUser());
		}
		GitAccountEntity gitlabAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITLAB.getValue(), foundUser.getOrganization().getId());
		if(gitlabAccount !=null) {
		output.setGitlabUsername(gitlabAccount.getGitUser());
		}
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindUserByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<UserEntity> foundUser = _userManager.findAll(search(search), pageable);
		List<UserEntity> userList = foundUser.getContent();
		Iterator<UserEntity> userIterator = userList.iterator(); 
		List<FindUserByIdOutput> output = new ArrayList<>();

		while (userIterator.hasNext()) {
			UserEntity user = userIterator.next();
		//	RoleEntity role = findRoleByUser(user);
			FindUserByIdOutput obj = mapper.userEntityToFindUserByIdOutput(user);
			GitAccountEntity githubAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(user.getId(),GitProvider.GITHUB.getValue(), user.getOrganization().getId());
			if(githubAccount !=null) {
			obj.setGithubUsername(githubAccount.getGitUser());
			}
			GitAccountEntity gitlabAccount =  _gitAccountRepository.findByUserIdAndProviderNameAndTenantId(user.getId(),GitProvider.GITLAB.getValue(), user.getOrganization().getId());
			if(gitlabAccount !=null) {
			obj.setGitlabUsername(gitlabAccount.getGitUser());
			}
			output.add(obj);
		}
		return output;
	}

	public BooleanBuilder search(SearchCriteria search) throws Exception {

		QUserEntity user= QUserEntity.userEntity;
		if(search != null) {
			if(search.getType()==case1)
			{
				return searchAllProperties(user, search.getValue(),search.getOperator());
			}
			else if(search.getType()==case2)
			{
				List<String> keysList = new ArrayList<String>();
				for(SearchFields f: search.getFields())
				{
					keysList.add(f.getFieldName());
				}
				checkProperties(keysList);
				return searchSpecificProperty(user,keysList,search.getValue(),search.getOperator());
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
				
				Map<String, String> joinColumn = search.getJoinColumns();
				if(joinColumn ==null) {
					joinColumn = new HashMap<String, String>();
				}
				
				UserEntity loggedInUser =  getUser();
				joinColumn.put("tenantId", loggedInUser.getOrganization().getId().toString());
				return searchKeyValuePair(user, map,joinColumn);
			}

		}
		return null;
	}

	public BooleanBuilder searchAllProperties(QUserEntity user,String value,String operator) {
		BooleanBuilder builder = new BooleanBuilder();

		if(operator.equals("contains")) {
			builder.or(user.authenticationSource.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.emailAddress.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.emailConfirmationCode.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.firstName.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.isPhoneNumberConfirmed.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.lastName.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.password.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.phoneNumber.likeIgnoreCase("%"+ value + "%"));
			builder.or(user.userName.likeIgnoreCase("%"+ value + "%"));
		}
		else if(operator.equals("equals"))
		{
			builder.or(user.authenticationSource.eq(value));
			builder.or(user.emailAddress.eq(value));
			builder.or(user.emailConfirmationCode.eq(value));
			builder.or(user.firstName.eq(value));
			builder.or(user.isPhoneNumberConfirmed.eq(value));
			builder.or(user.lastName.eq(value));
			builder.or(user.password.eq(value));
			builder.or(user.phoneNumber.eq(value));
			builder.or(user.userName.eq(value));
			if(value.equalsIgnoreCase("true") || value.equalsIgnoreCase("false")) {
				builder.or(user.isActive.eq(Boolean.parseBoolean(value)));
				builder.or(user.isEmailConfirmed.eq(Boolean.parseBoolean(value)));
				builder.or(user.isLockoutEnabled.eq(Boolean.parseBoolean(value)));
				builder.or(user.isTwoFactorEnabled.eq(Boolean.parseBoolean(value)));
			}
			else if(StringUtils.isNumeric(value)){
				builder.or(user.accessFailedCount.eq(Integer.valueOf(value)));
				builder.or(user.profilePictureId.eq(Long.valueOf(value)));
			}
			else if(SearchUtils.stringToDate(value)!=null) {
				builder.or(user.lastLoginTime.eq(SearchUtils.stringToDate(value)));
				builder.or(user.lockoutEndDateUtc.eq(SearchUtils.stringToDate(value)));
			}
		}

		return builder;
	}

	public void checkProperties(List<String> list) throws Exception  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("roleId") ||

					list.get(i).replace("%20","").trim().equals("accessFailedCount") ||
					list.get(i).replace("%20","").trim().equals("authenticationSource") ||
					list.get(i).replace("%20","").trim().equals("emailAddress") ||
					list.get(i).replace("%20","").trim().equals("emailConfirmationCode") ||
					list.get(i).replace("%20","").trim().equals("firstName") ||
					list.get(i).replace("%20","").trim().equals("id") ||
					list.get(i).replace("%20","").trim().equals("tenantId") ||
					list.get(i).replace("%20","").trim().equals("isEmailConfirmed") ||
					list.get(i).replace("%20","").trim().equals("isLockoutEnabled") ||
					list.get(i).replace("%20","").trim().equals("isPhoneNumberConfirmed") ||
					list.get(i).replace("%20","").trim().equals("lastLoginTime") ||
					list.get(i).replace("%20","").trim().equals("lastName") ||
					list.get(i).replace("%20","").trim().equals("lockoutEndDateUtc") ||
					list.get(i).replace("%20","").trim().equals("isActive") ||
					list.get(i).replace("%20","").trim().equals("password") ||
					list.get(i).replace("%20","").trim().equals("passwordResetCode") ||
					list.get(i).replace("%20","").trim().equals("phoneNumber") ||
					list.get(i).replace("%20","").trim().equals("profilePictureId") ||
					list.get(i).replace("%20","").trim().equals("userrole") ||
					list.get(i).replace("%20","").trim().equals("isTwoFactorEnabled") ||
					list.get(i).replace("%20","").trim().equals("userName") ||
					list.get(i).replace("%20","").trim().equals("userpermission")
					)) 
			{
				throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	public BooleanBuilder searchSpecificProperty(QUserEntity user,List<String> list,String value,String operator)  {
		BooleanBuilder builder = new BooleanBuilder();

		for (int i = 0; i < list.size(); i++) {

			if(list.get(i).replace("%20","").trim().equals("accessFailedCount")) {
				if(operator.equals("equals") && StringUtils.isNumeric(value))
					builder.or(user.accessFailedCount.eq(Integer.valueOf(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("authenticationSource")) {
				if(operator.equals("contains"))
					builder.or(user.authenticationSource.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.authenticationSource.eq(value));
			}
			if(list.get(i).replace("%20","").trim().equals("emailAddress")) {
				if(operator.equals("contains"))
					builder.or(user.emailAddress.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals)"))
					builder.or(user.emailAddress.eq(value));
			}
			if(list.get(i).replace("%20","").trim().equals("emailConfirmationCode")) {
				if(operator.equals("contains"))
					builder.or(user.emailConfirmationCode.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.emailConfirmationCode.eq(value));
			}
			if(list.get(i).replace("%20","").trim().equals("firstName")) {
				if(operator.equals("contains"))
					builder.or(user.firstName.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.firstName.eq(value));
			}
			if(list.get(i).replace("%20","").trim().equals("isEmailConfirmed")) {
				if(operator.equals("equals") && (value.equalsIgnoreCase("true") || value.equalsIgnoreCase("false")))
					builder.or(user.isEmailConfirmed.eq(Boolean.parseBoolean(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("isLockoutEnabled")) {
				if(operator.equals("equals") && (value.equalsIgnoreCase("true") || value.equalsIgnoreCase("false")))
					builder.or(user.isLockoutEnabled.eq(Boolean.parseBoolean(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("isPhoneNumberConfirmed")) {
				if(operator.equals("contains"))
					builder.or(user.isPhoneNumberConfirmed.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.isPhoneNumberConfirmed.eq(value));
			}
			if(list.get(i).replace("%20","").trim().equals("lastLoginTime")) {
				if(operator.equals("equals") && SearchUtils.stringToDate(value)!=null)
					builder.or(user.lastLoginTime.eq(SearchUtils.stringToDate(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("lastName")) {
				if(operator.equals("contains"))
					builder.or(user.lastName.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.lastName.eq(value));
			}
			if(list.get(i).replace("%20","").trim().equals("lockoutEndDateUtc")) {
				if(operator.equals("equals") && SearchUtils.stringToDate(value)!=null)
					builder.or(user.lockoutEndDateUtc.eq(SearchUtils.stringToDate(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("isActive")) {
				if(operator.equals("equals") && (value.equalsIgnoreCase("true") || value.equalsIgnoreCase("false")))
					builder.or(user.isActive.eq(Boolean.parseBoolean(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("password")) {
				if(operator.equals("contains"))
					builder.or(user.password.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.password.eq(value));
			}
			
			if(list.get(i).replace("%20","").trim().equals("phoneNumber")) {
				if(operator.equals("contains"))
					builder.or(user.phoneNumber.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.phoneNumber.eq(value));
			}
			if(list.get(i).replace("%20","").trim().equals("profilePictureId")) {
				if(operator.equals("equals") && StringUtils.isNumeric(value))
					builder.or(user.profilePictureId.eq(Long.valueOf(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("isTwoFactorEnabled")) {
				if(operator.equals("equals") && (value.equalsIgnoreCase("true") || value.equalsIgnoreCase("false")))
					builder.or(user.isTwoFactorEnabled.eq(Boolean.parseBoolean(value)));
			}
			if(list.get(i).replace("%20","").trim().equals("userName")) {
				if(operator.equals("contains"))
					builder.or(user.userName.likeIgnoreCase("%"+ value + "%"));
				else if(operator.equals("equals"))
					builder.or(user.userName.eq(value));
			}

		}
		return builder;
	}

	public BooleanBuilder searchKeyValuePair(QUserEntity user, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		for (Map.Entry<String, SearchFields> details : map.entrySet()) {
			if(details.getKey().replace("%20","").trim().equals("accessFailedCount")) {
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(user.accessFailedCount.eq(Integer.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(user.accessFailedCount.ne(Integer.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
					if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
						builder.and(user.accessFailedCount.between(Integer.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
					else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
						builder.and(user.accessFailedCount.goe(Integer.valueOf(details.getValue().getStartingValue())));
					else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
						builder.and(user.accessFailedCount.loe(Integer.valueOf(details.getValue().getEndingValue())));
				}
			}
			
			if(details.getKey().replace("%20","").trim().equals("emailAddress")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.emailAddress.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.emailAddress.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.emailAddress.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("emailConfirmationCode")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.emailConfirmationCode.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.emailConfirmationCode.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.emailConfirmationCode.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("firstName")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.firstName.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.firstName.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.firstName.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("isEmailConfirmed")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isEmailConfirmed.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isEmailConfirmed.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("isLockoutEnabled")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isLockoutEnabled.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isLockoutEnabled.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("isPhoneNumberConfirmed")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.isPhoneNumberConfirmed.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.isPhoneNumberConfirmed.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.isPhoneNumberConfirmed.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("lastLoginTime")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and(user.lastLoginTime.eq(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and(user.lastLoginTime.ne(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
					Date startDate= SearchUtils.stringToDate(details.getValue().getStartingValue());
					Date endDate= SearchUtils.stringToDate(details.getValue().getEndingValue());
					if(startDate!=null && endDate!=null)	 
						builder.and(user.lastLoginTime.between(startDate,endDate));
					else if(endDate!=null)
						builder.and(user.lastLoginTime.loe(endDate));
					else if(startDate!=null)
						builder.and(user.lastLoginTime.goe(startDate));  
				}

			}
			if(details.getKey().replace("%20","").trim().equals("lastName")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.lastName.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.lastName.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.lastName.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("lockoutEndDateUtc")) {
				if(details.getValue().getOperator().equals("equals") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and(user.lockoutEndDateUtc.eq(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && SearchUtils.stringToDate(details.getValue().getSearchValue()) !=null)
					builder.and(user.lockoutEndDateUtc.ne(SearchUtils.stringToDate(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
					Date startDate= SearchUtils.stringToDate(details.getValue().getStartingValue());
					Date endDate= SearchUtils.stringToDate(details.getValue().getEndingValue());
					if(startDate!=null && endDate!=null)	 
						builder.and(user.lockoutEndDateUtc.between(startDate,endDate));
					else if(endDate!=null)
						builder.and(user.lockoutEndDateUtc.loe(endDate));
					else if(startDate!=null)
						builder.and(user.lockoutEndDateUtc.goe(startDate));  
				}

			}
			if(details.getKey().replace("%20","").trim().equals("isActive")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isActive.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isActive.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("password")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.password.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.password.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.password.ne(details.getValue().getSearchValue()));
			}
			
			if(details.getKey().replace("%20","").trim().equals("phoneNumber")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.phoneNumber.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.phoneNumber.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.phoneNumber.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("profilePictureId")) {
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(user.profilePictureId.eq(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(user.profilePictureId.ne(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
					if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
						builder.and(user.profilePictureId.between(Long.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
					else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
						builder.and(user.profilePictureId.goe(Long.valueOf(details.getValue().getStartingValue())));
					else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
						builder.and(user.profilePictureId.loe(Long.valueOf(details.getValue().getEndingValue())));
				}
			}
			if(details.getKey().replace("%20","").trim().equals("isTwoFactorEnabled")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isTwoFactorEnabled.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(user.isTwoFactorEnabled.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("userName")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(user.userName.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(user.userName.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(user.userName.ne(details.getValue().getSearchValue()));
			}
		}
		
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("tenantId")) {
				builder.and(user.organization.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}

		return builder;
	}

	public Boolean checkIsAdmin(UserEntity user)
	{
		Set<UserroleEntity> ure = user.getUserroleSet();
		Iterator<UserroleEntity> iterator = ure.iterator();
		while(iterator.hasNext())
		{
			UserroleEntity ur = (UserroleEntity) iterator.next();
			if(ur.getRole().getName().equals("ROLE_Admin"))
				return true;
		}

		return false;
	}

	public Map<String,String> parseUserpermissionJoinColumn(String keysString) {

		Map<String,String> joinColumnMap = new HashMap<String,String>();
		joinColumnMap.put("userId", keysString);
		return joinColumnMap;
	}

	public Map<String,String> parseUserroleJoinColumn(String keysString) {

		Map<String,String> joinColumnMap = new HashMap<String,String>();
		joinColumnMap.put("userId", keysString);
		return joinColumnMap;

	}

	public List<FindWorkspaceByIdOutput> getWorkspaces(Long userId,Long tenantId, Boolean isListAllAccess) throws Exception
	{
		UserEntity user = _userManager.findByIdAndTenantId(userId, tenantId);
		List<FindWorkspaceByIdOutput> output = new ArrayList<>();

		Set<WorkspaceuserEntity> workspaceSet = user.getWorkspaceuserSet();
		Set<ApplicationuserEntity> appsSet = user.getApplicationuserSet();

		if(!isListAllAccess)
		{
			for(WorkspaceuserEntity workspaceUser : workspaceSet)
			{
				WorkspaceuserEntity wu = _workspaceUserManager.findById(new WorkspaceuserId(workspaceUser.getWorkspaceId(), userId));
				if(wu !=null) {
					//	WorkspaceEntity entity = _workspaceManager.findById(workspaceUser.getWorkspaceId());
					//	FindWorkspaceByUserIdOutput obj = workspaceMapper.workspaceEntityToFindWorkspaceByUserIdOutput(entity);
					FindWorkspaceByIdOutput obj= workspaceAppService.findById(workspaceUser.getWorkspaceId());
					obj.setIsAssigned(true);
					if(!output.stream().filter(o -> o.getId().equals(obj.getId())).findFirst().isPresent()) {
						output.add(obj);
					}
				}

			}

			for(ApplicationuserEntity appUser : appsSet)
			{
				ApplicationuserEntity au = _appUserManager.findById(new ApplicationuserId(appUser.getApplicationId(), userId));
				if(au !=null) {
					AppsEntity app = _appsManager.findById(au.getApplicationId());
					FindWorkspaceByIdOutput obj = workspaceMapper.workspaceEntityToFindWorkspaceByIdOutput(app.getWorkspace());

					obj.setIsAssigned(false);

					if(!output.stream().filter(o -> o.getId().equals(obj.getId())).findFirst().isPresent()) {
						output.add(obj);
					}
				}

			}
		}

		else {

			Pageable Pageable = new OffsetBasedPageRequest(0,10000);
			SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject("");

			return workspaceAppService.find(searchCriteria,Pageable);
		}

		return output;
	}


}

