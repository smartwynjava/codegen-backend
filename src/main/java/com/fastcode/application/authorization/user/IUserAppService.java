package com.fastcode.application.authorization.user;

import org.springframework.data.domain.Pageable;

import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.domain.model.QUserEntity;
import com.fastcode.domain.model.RoleEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.UserroleEntity;
import com.fastcode.git.service.enums.GitProvider;
import com.querydsl.core.BooleanBuilder;
import com.fastcode.application.authorization.user.dto.*;
import com.fastcode.application.workspace.dto.FindWorkspaceByIdOutput;

import java.util.Collection;
import java.util.List;
import java.util.Map;

public interface IUserAppService {

	public void saveToken(String code, GitProvider gitProvider) throws Exception;
	
	public CreateUserOutput create(CreateUserInput user, String clientUrl) throws Exception;
	
	public Collection<GitCompanyEntity> getOrganizations(GitProvider gitProvider);
	
	public List<String> getProjects(String organizationName, GitProvider gitProvider);
	
	public UserEntity getUser();
	
	public UserProfile getProfile(FindUserByIdOutput user);
	
	public void removeGitConfig(GitProvider gitProvider);
	
	public List<GitAccountEntity> createGitAccount(String gitHubUser, String gitLabUser, UserEntity user);
	
	public Boolean checkGitAccountByGitUser(String gitHubUser, String gitLabUser);
	
	public Boolean checkGitAccountByUserId(String gitHubUser, String gitLabUser, Long userId);
	
//	public UserroleEntity assignUserRole(UserEntity user, RoleEntity role);
//	
//	public UserroleEntity updateUserRole(Long userId, RoleEntity foundRole);
	
	public List<GitAccountEntity> updateGitAccount(String gitHubUser, String gitLabUser, Long userId, Long tenantId);
	
//	public RoleEntity findRoleByUser(UserEntity foundUser);
	
	public FindUserByNameOutput findByUserNameAndTenantId(String userName, Long tenantId);

	public FindUserByNameOutput findByUserName(String userName);
	
	public FindUserByNameOutput findByEmailAddressAndTenantId(String emailAddress, Long tenantId);
	
	public FindUserByNameOutput findByEmailAddress(String emailAddress);
	
	public void updateUserData(FindUserWithAllFieldsByIdOutput user);
	
	public UserProfile updateUserProfile(FindUserWithAllFieldsByIdOutput user, UserProfile userProfile);
	
	public FindUserWithAllFieldsByIdOutput findWithAllFieldsByIdAndTenantId(Long userId, Long tenantId);

	public FindUserWithAllFieldsByIdOutput findWithAllFieldsById(Long userId);

    void delete(Long id, Long tenantId);

    public UpdateUserOutput update(Long userId, UpdateUserInput input);

    public FindUserByIdOutput findById(Long id);
    
    public FindUserByIdOutput findByIdAndTenantId(Long id, Long tenantId);

    public List<FindUserByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public BooleanBuilder searchAllProperties(QUserEntity user,String value,String operator);
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchSpecificProperty(QUserEntity user,List<String> list,String value,String operator);
    
    public BooleanBuilder searchKeyValuePair(QUserEntity user, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public Boolean checkIsAdmin(UserEntity user);
    
    public Map<String,String> parseUserpermissionJoinColumn(String keysString);
    
    public Map<String,String> parseUserroleJoinColumn(String keysString);
    
    public List<FindWorkspaceByIdOutput> getWorkspaces(Long userId, Long tenantId, Boolean isListAllAccess) throws Exception;  

}
