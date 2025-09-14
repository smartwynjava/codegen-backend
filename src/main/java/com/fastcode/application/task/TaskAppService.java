package com.fastcode.application.task;

import com.fastcode.application.task.dto.*;
import com.fastcode.domain.task.ITaskManager;
import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fastcode.domain.model.QTaskEntity;
import com.fastcode.domain.model.TaskEntity;
import com.fastcode.domain.organization.IOrganizationManager;
import com.fastcode.domain.apps.AppsManager;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.commons.search.*;
import com.fastcode.commons.logging.LoggingHelper;
import com.querydsl.core.BooleanBuilder;

import java.util.*;

import org.apache.commons.lang3.StringUtils;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

@Service
@Validated
public class TaskAppService implements ITaskAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	private ITaskManager _taskManager;

	@Autowired
	private AppsManager _appsManager;

	@Autowired
	private IOrganizationManager _organizationManager;

	@Autowired
	private ITaskMapper mapper;

	@Autowired
	private LoggingHelper logHelper;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateTaskOutput create(CreateTaskInput input) {

		TaskEntity task = mapper.createTaskInputToTaskEntity(input);
		task.setOrganization(_organizationManager.findById(input.getTenantId()));
		TaskEntity createdTask = _taskManager.create(task);

		if(input.getAppId() != null) {
			AppsEntity foundApps = _appsManager.findById(input.getAppId());
			if(foundApps != null) {
				task.setApps(foundApps);
			}
		}

		return mapper.taskEntityToCreateTaskOutput(createdTask);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateTaskOutput update(Long taskId, UpdateTaskInput input) {

		TaskEntity foundTask = _taskManager.findById(taskId);
		TaskEntity task = mapper.updateTaskInputToTaskEntity(input);

		if(input.getData() != null && !input.getData().isEmpty()) {
			task.setDataObj(parseDataToJsonObj(input.getData()));
		} else {
			task.setDataObj(foundTask.getDataObj());
		}

		if(input.getResponse() != null && !input.getResponse().isEmpty()) {
			task.setResponseObj(parseResponseToJsonObj(input.getResponse()));
		} else {
			task.setResponseObj(foundTask.getResponseObj());
		}

		task.setVersion(foundTask.getVersion());
		task.setOrganization(_organizationManager.findById(input.getTenantId()));

		if(StringUtils.isBlank(input.getStepName())) {
			task.setStepName(foundTask.getStepName());
		}
		if(input.getAppId()!=null) {
			AppsEntity foundApps = _appsManager.findById(input.getAppId());
			if(foundApps!=null) {
				task.setApps(foundApps);
			}
		}
		TaskEntity updatedTask = _taskManager.update(task);

		return mapper.taskEntityToUpdateTaskOutput(updatedTask);
	}

	public JSONObject parseDataToJsonObj(Map<String,Long> data) {
		ObjectMapper objectMapper = new ObjectMapper();
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);

		try {
			String str = objectMapper.writeValueAsString(data);

			JSONParser parser = new JSONParser();

			JSONObject jsonObj = (JSONObject) parser.parse(str);
			return jsonObj;
		} catch (ParseException | JsonProcessingException e) {
			e.printStackTrace();
		}
		return null;
	}

	public JSONObject parseResponseToJsonObj(Map<String,Object> response) {
		ObjectMapper objectMapper = new ObjectMapper();
		objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);

		try {
			String str = objectMapper.writeValueAsString(response);

			JSONParser parser = new JSONParser();

			JSONObject jsonObj = (JSONObject) parser.parse(str);
			return jsonObj;
		} catch (ParseException | JsonProcessingException e) {
			e.printStackTrace();
		}
		return null;
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(Long taskId, Long tenantId) {

		TaskEntity existing = _taskManager.findByIdAndTenantId(taskId,tenantId) ; 
		AppsEntity apps = _appsManager.findById(existing.getApps().getId());
		apps.removeTask(existing);
		//	_taskManager.delete(existing);

	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindTaskByIdOutput findById(Long taskId) {

		TaskEntity foundTask = _taskManager.findById(taskId);
		if (foundTask == null)  
			return null ; 

		FindTaskByIdOutput output=mapper.taskEntityToFindTaskByIdOutput(foundTask); 
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindTaskByIdOutput findByIdAndTenantId(Long taskId, Long tenantId) {

		TaskEntity foundTask = _taskManager.findByIdAndTenantId(taskId, tenantId);
		if (foundTask == null)  
			return null ; 

		FindTaskByIdOutput output=mapper.taskEntityToFindTaskByIdOutput(foundTask); 
		return output;
	}

	// ReST API Call - GET /task/1/apps
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public GetAppsOutput getApps(Long taskId, Long tenantId) {

		TaskEntity foundTask = _taskManager.findByIdAndTenantId(taskId, tenantId);
		if (foundTask == null) {
			logHelper.getLogger().error("There does not exist a task wth a id=%s", taskId);
			return null;
		}
		AppsEntity re = _taskManager.getApps(taskId, tenantId);
		return mapper.appsEntityToGetAppsOutput(re, foundTask);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindTaskByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception  {

		Page<TaskEntity> foundTask = _taskManager.findAll(search(search), pageable);
		List<TaskEntity> taskList = foundTask.getContent();
		Iterator<TaskEntity> taskIterator = taskList.iterator(); 
		List<FindTaskByIdOutput> output = new ArrayList<>();

		while (taskIterator.hasNext()) {
			output.add(mapper.taskEntityToFindTaskByIdOutput(taskIterator.next()));
		}
		return output;
	}

	public BooleanBuilder search(SearchCriteria search) throws Exception {

		QTaskEntity task= QTaskEntity.taskEntity;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(task, map,search.getJoinColumns());
		}
		return null;
	}

	public void checkProperties(List<String> list) throws Exception  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					list.get(i).replace("%20","").trim().equals("appId") ||
					list.get(i).replace("%20","").trim().equals("apps") ||
					list.get(i).replace("%20","").trim().equals("description") ||
					list.get(i).replace("%20","").trim().equals("id") ||
					list.get(i).replace("%20","").trim().equals("status") ||
					list.get(i).replace("%20","").trim().equals("type")
					)) 
			{
				throw new Exception("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	public BooleanBuilder searchKeyValuePair(QTaskEntity task, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		for (Map.Entry<String, SearchFields> details : map.entrySet()) {
			if(details.getKey().replace("%20","").trim().equals("description")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(task.description.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(task.description.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(task.description.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("status")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(task.status.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(task.status.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(task.status.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("type")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(task.type.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(task.type.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(task.type.ne(details.getValue().getSearchValue()));
			}
		}
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("appId")) {
				builder.and(task.apps.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		return builder;
	}

}


