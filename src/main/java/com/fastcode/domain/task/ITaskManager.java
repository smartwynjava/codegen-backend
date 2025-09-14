package com.fastcode.domain.task;

import com.querydsl.core.types.Predicate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import com.fastcode.domain.model.TaskEntity;
import com.fastcode.domain.model.AppsEntity;

public interface ITaskManager {
    // CRUD Operations
    TaskEntity create(TaskEntity task);

    void delete(TaskEntity task);

    TaskEntity update(TaskEntity task);

    TaskEntity findById(Long id);
    
    TaskEntity findByIdAndTenantId(Long id, Long tenantId);
	
    Page<TaskEntity> findAll(Predicate predicate, Pageable pageable);
   
    //Apps
    public AppsEntity getApps(Long taskId, Long tenantId);
}
