package com.fastcode.domain.task;

import java.util.Optional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;
import com.fastcode.domain.model.TaskEntity;
import com.fastcode.domain.irepository.IAppsRepository;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.irepository.ITaskRepository;
import com.querydsl.core.types.Predicate;

@Component
public class TaskManager implements ITaskManager {

    @Autowired
    ITaskRepository  _taskRepository;
    
    @Autowired
	IAppsRepository  _appsRepository;
    
	public TaskEntity create(TaskEntity task) {

		return _taskRepository.save(task);
	}

	public void delete(TaskEntity task) {

		_taskRepository.delete(task);	
	}

	public TaskEntity update(TaskEntity task) {

		return _taskRepository.save(task);
	}

	public TaskEntity findById(Long taskId) {
    	Optional<TaskEntity> dbTask= _taskRepository.findById(taskId);
		if(dbTask.isPresent()) {
			TaskEntity existingTask = dbTask.get();
		    return existingTask;
		} else {
		    return null;
		}

	}
	
	public TaskEntity findByIdAndTenantId(Long taskId, Long tenantId) {
		return _taskRepository.findByIdAndTenantId(taskId, tenantId);
	}


	public Page<TaskEntity> findAll(Predicate predicate, Pageable pageable) {

		return _taskRepository.findAll(predicate,pageable);
	}
  
   //Apps
	public AppsEntity getApps(Long taskId, Long tenantId) {

		TaskEntity existingTask = _taskRepository.findByIdAndTenantId(taskId, tenantId);
		if(existingTask !=null) {
		return existingTask.getApps();
		}
		else return null;
	}
}
