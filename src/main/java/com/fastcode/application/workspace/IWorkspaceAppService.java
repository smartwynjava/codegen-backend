package com.fastcode.application.workspace;

import java.util.List;
import java.util.Map;

import org.springframework.data.domain.Pageable;
import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.domain.model.QWorkspaceEntity;
import com.querydsl.core.BooleanBuilder;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.workspace.dto.*;

public interface IWorkspaceAppService {

	public CreateWorkspaceOutput create(CreateWorkspaceInput workspace);

    public void delete(Long id, Long tenantId);

    public UpdateWorkspaceOutput update(FindWorkspaceByIdOutput currentWorkspace, UpdateWorkspaceInput input);

    public FindWorkspaceByIdOutput findById(Long id);
    
    public FindWorkspaceByIdOutput findByIdAndTenantId(Long id, Long tenantId);
    
    public FindWorkspaceByNameOutput findByNameAndTenantId(String workspaceName, Long tenantId);
    
    public List<FindWorkspaceByIdOutput> findByTenantId(Long tenantId); 

    public List<FindWorkspaceByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
    
    public List<FindUserByIdOutput> getAvailableUserList(Long workspaceId, String search, Pageable pageable) throws Exception;
    
    public List<FindUserByIdOutput> getWorkspaceUserList(Long workspaceId, Long tenantId, String search, Pageable pageable) throws Exception;
    
    public void checkUsersProperties(List<SearchFields> search) throws Exception;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QWorkspaceEntity workspace, Map<String,SearchFields> map,Map<String,String> joinColumns);

}
