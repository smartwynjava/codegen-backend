package com.fastcode.application.task;

import java.util.List;
import java.util.Map;

import org.springframework.data.domain.Pageable;

import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchFields;
import com.fastcode.domain.model.QTaskEntity;
import com.querydsl.core.BooleanBuilder;
import com.fastcode.application.task.dto.*;

public interface ITaskAppService {

	public CreateTaskOutput create(CreateTaskInput task);

    public void delete(Long id, Long tenantId);

    public UpdateTaskOutput update(Long id, UpdateTaskInput input);

    public FindTaskByIdOutput findById(Long id);
    
    public FindTaskByIdOutput findByIdAndTenantId(Long id, Long tenantId);

    public List<FindTaskByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;

    public GetAppsOutput getApps(Long taskid, Long tenantId);
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QTaskEntity task, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    
    
}
