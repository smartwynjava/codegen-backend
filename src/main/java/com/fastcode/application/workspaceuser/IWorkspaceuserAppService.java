package com.fastcode.application.workspaceuser;

import java.util.List;
import java.util.Map;

import com.fastcode.domain.model.QWorkspaceuserEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.domain.model.WorkspaceuserId;
import com.querydsl.core.BooleanBuilder;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.application.workspaceuser.dto.*;

public interface IWorkspaceuserAppService {

	public CreateWorkspaceuserOutput create(CreateWorkspaceuserInput workspaceuser, Long tenantId) throws Exception;
	
	public String createWorkspaceusers(List<CreateWorkspaceuserInput> input) throws Exception;

    void delete(WorkspaceuserId workspaceuserId);

    public FindWorkspaceuserByIdOutput findById(WorkspaceuserId workspaceuserId);
    
    public UpdateWorkspaceuserOutput update(WorkspaceuserId workspaceuserId , UpdateWorkspaceuserInput input);

    List<FindWorkspaceuserByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;

    public GetUserOutput getUser(WorkspaceuserId workspaceuserId);
 
    public GetWorkspaceOutput getWorkspace(WorkspaceuserId workspaceuserId);
    
    public boolean checkIfWorkspaceAlreadyAssigned(UserEntity foundUser,WorkspaceEntity foundWorkspace);
    
    public void deleteWorkspaceusers(Long workspaceId, List<Long> userIds) throws Exception;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public BooleanBuilder searchAllProperties(QWorkspaceuserEntity workspaceuser,String value,String operator);
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchSpecificProperty(QWorkspaceuserEntity workspaceuser,List<String> list,String value,String operator);
    
    public BooleanBuilder searchKeyValuePair(QWorkspaceuserEntity workspaceuser, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public WorkspaceuserId parseWorkspaceuserKey(String keysString);
    
}
