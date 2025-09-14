package com.fastcode.application.apps;

import java.util.List;
import java.util.Map;

import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.data.domain.Pageable;

import com.fastcode.application.apps.dto.*;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.task.dto.CreateTaskOutput;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.QAppsEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.git.service.enums.GitProvider;
import com.querydsl.core.BooleanBuilder;

public interface IAppsAppService {

	public CreateAppsOutput create(CreateAppsInput apps);

    public void delete(Long id, Long tenantId, Boolean isDeleteLocal);

    public UpdateAppsOutput update(FindAppsByIdOutput apps, UpdateAppsInput input);

    public FindAppsByIdOutput findById(Long id);
    
    public FindAppsByIdOutput findByIdAndTenantId(Long appsId, Long tenantId);
    
    public Boolean checkAppExistsByAppNameInWorkspace(Long workspaceId, String appName);

    public List<FindAppsByIdOutput> getApplicationByUser(UserEntity user);
    
    public List<FindAppsByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
    
    public List<FindAppsByIdOutput> filterRevokedApps(List<FindAppsByIdOutput> list, Long userId, Boolean isWorkspaceAssigned);
    
    public List<FindAppsByIdOutput> fetchCreatedApps(List<FindAppsByIdOutput> list, Long userId);
    
    public GetWorkspaceOutput getWorkspace(Long appsId, Long workspaceId);
    
    public Boolean checkDestinationPathIsEmpty(String destinationPath);
    
    public List<FindUserByIdOutput> getAvailableUserList(Long appId, Long creatorId, String search, Pageable pageable) throws Exception;
    
    public List<FindUserByIdOutput> getUserList(Long appId, String search, Pageable pageable) throws Exception;
    
    public void checkUsersProperties(List<SearchFields> search) throws Exception;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QAppsEntity apps, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public Map<String,String> parseAppsJoinColumn(String keysString);
    
    public String getValidSchema(Map<String, String> connectionInfo, String schema) throws InvalidInputException;
    
    public GenerationInfo processGenerationInfo(GenerationInfo info) throws Exception;

    public AppsEntity getAppEntity(GenerationInfo info, UserEntity user);
    
    public void generateBaseAppAndRunReverseMapping(CreateAppsInput apps, Long taskId);
    
    public String validateDestinationPath(String destPath, Boolean isOnline) throws InvalidInputException;
    
    public void hasUncommittedChanges(Boolean upgrade, Boolean isOnline, String destPath) throws InvalidInputException;
    
    public GitProvider isValidProvider(String gitProvider) throws Exception;
    
    public Boolean checkIfRepositoryExists(String gitCompany,String repoName, Boolean upgrade, GitProvider provider, Long tenantId) throws InvalidInputException;

    public CreateTaskOutput createReverseMappingTask(Long tenantId);
    
    public CreateTaskOutput createDbValidationTask(Long tenantId);
    
    public void validateDatabaseInfo(Long taskId,GenerationInfo info, Long tenantId);
    
    public CreateTaskOutput createGenerateCodeTask(Long tenantId);
    
    public void generateCode(Long taskId, GenerationInfo info, UserEntity user) throws Throwable;
    
    public void generateCodeOnGit(Long taskId, GitGenerationInfo gitInfo, UserEntity user) throws InvalidInputException,Throwable;
    
    
}
