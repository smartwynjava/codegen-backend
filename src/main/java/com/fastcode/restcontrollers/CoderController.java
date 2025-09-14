package com.fastcode.restcontrollers;

import java.util.HashMap;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;

import com.fastcode.domain.model.UserEntity;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.coder.ICoderService;
import com.fastcode.application.coder.dto.CoderWorkspaceOutput;

@RestController
@RequestMapping("/coder")
@SuppressWarnings({"rawtypes", "unchecked"})
public class CoderController {

	@Autowired
	private ICoderService coderService;
	
	@Autowired
	private IUserAppService  _userService;

	@Autowired
	private Environment env;

	@RequestMapping(method = RequestMethod.GET, path="/getWorkspaceId")
	public ResponseEntity<Map<String, String>> getWorkspaceId() {
		UserEntity loggedInUser = _userService.getUser();
		
		Map<String, String> res = new HashMap<String, String>();
		String workspaceId = coderService.getWorkspaceId(loggedInUser);
		res.put("workspaceId", workspaceId);
		
		return new ResponseEntity(res, HttpStatus.OK);
	}
	
	@RequestMapping(method = RequestMethod.GET, path="/buildWorkspace")
	public ResponseEntity buildWorkspace() {
		UserEntity loggedInUser = _userService.getUser();
//		coderService.updateWorkspace(null, loggedInUser.getCoderUserInfo().getCoderUserToken(), coderService.getWorkspaceId(loggedInUser));
		return new ResponseEntity(HttpStatus.OK);
	}
	
	@RequestMapping(method = RequestMethod.GET, path="/getWorkspace")
	public ResponseEntity getWorkspace() {
		UserEntity loggedInUser = _userService.getUser();

		String workspaceId = coderService.getWorkspaceId(loggedInUser);
		CoderWorkspaceOutput workspace = coderService.getWorkspace(workspaceId);
		
		return new ResponseEntity(workspace, HttpStatus.OK);
	}
}
