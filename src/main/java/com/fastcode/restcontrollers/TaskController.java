package com.fastcode.restcontrollers;

import java.util.Optional;

import javax.persistence.EntityNotFoundException;
import javax.validation.Valid;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.fastcode.commons.search.SearchCriteria;
import com.fastcode.commons.search.SearchUtils;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.task.ITaskAppService;
import com.fastcode.application.task.dto.*;

@RestController
@RequestMapping("/task")
@SuppressWarnings({"rawtypes", "unchecked"})
public class TaskController {

	@Autowired
	private ITaskAppService _taskAppService;
	
	@Autowired
	private IUserAppService _userService;

	@Autowired
	private Environment env;


	public TaskController(ITaskAppService taskAppService) {
		super();
		this._taskAppService = taskAppService;
	}

	@RequestMapping(method = RequestMethod.POST)
	public ResponseEntity<CreateTaskOutput> create(@RequestBody @Valid CreateTaskInput task) {
		UserEntity loggedInUser = _userService.getUser();
		task.setTenantId(loggedInUser.getOrganization().getId());
		CreateTaskOutput output=_taskAppService.create(task);
		return new ResponseEntity(output, HttpStatus.OK);
	}

	// ------------ Delete task ------------
	@ResponseStatus(value = HttpStatus.NO_CONTENT)
	@RequestMapping(value = "/{id}", method = RequestMethod.DELETE)
	public void delete(@PathVariable String id) {
		UserEntity loggedInUser = _userService.getUser();
		FindTaskByIdOutput output = _taskAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a task with a id=%s", id)));

		_taskAppService.delete(Long.valueOf(id), loggedInUser.getOrganization().getId());
	}

	// ------------ Update task ------------
	@RequestMapping(value = "/{id}", method = RequestMethod.PUT)
	public ResponseEntity<UpdateTaskOutput> update(@PathVariable String id, @RequestBody @Valid UpdateTaskInput task) {
		UserEntity loggedInUser = _userService.getUser();
		FindTaskByIdOutput currentTask = _taskAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(currentTask).orElseThrow(() -> new EntityNotFoundException(String.format("Unable to update. Task with id=%s not found.", id)));

		task.setVersion(currentTask.getVersion());
		return new ResponseEntity(_taskAppService.update(Long.valueOf(id),task), HttpStatus.OK);
	}
	@RequestMapping(value = "/{id}", method = RequestMethod.GET)
	public ResponseEntity<FindTaskByIdOutput> findById(@PathVariable String id) {
		UserEntity loggedInUser = _userService.getUser();
		FindTaskByIdOutput output = _taskAppService.findByIdAndTenantId(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a task with a id=%s", id)));

		return new ResponseEntity(output, HttpStatus.OK);
	}

	@RequestMapping(method = RequestMethod.GET)
	public ResponseEntity find(@RequestParam(value="search", required=false) String search, @RequestParam(value = "offset", required=false) String offset, @RequestParam(value = "limit", required=false) String limit, Sort sort) throws Exception {
		if (offset == null) { offset = env.getProperty("fastCode.offset.default"); }
		if (limit == null) { limit = env.getProperty("fastCode.limit.default"); }

		Pageable Pageable = new OffsetBasedPageRequest(Integer.parseInt(offset), Integer.parseInt(limit), sort);
		SearchCriteria searchCriteria = SearchUtils.generateSearchCriteriaObject(search);

		return ResponseEntity.ok(_taskAppService.find(searchCriteria,Pageable));
	}
	@RequestMapping(value = "/{id}/apps", method = RequestMethod.GET)
	public ResponseEntity<GetAppsOutput> getApps(@PathVariable String id) {
		UserEntity loggedInUser = _userService.getUser();
		GetAppsOutput output= _taskAppService.getApps(Long.valueOf(id), loggedInUser.getOrganization().getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a apps against task id=%s", id)));

		return new ResponseEntity(output, HttpStatus.OK);
	}


}

