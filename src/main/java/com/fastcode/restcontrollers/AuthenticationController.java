package com.fastcode.restcontrollers; 

import com.fastcode.security.JWTAppService;
import com.fastcode.commons.domain.EmptyJsonResponse;
import org.springframework.http.ResponseEntity; 
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpStatus; 
import org.springframework.web.bind.annotation.RequestMapping; 
import org.springframework.web.bind.annotation.RequestMethod; 
import org.springframework.web.bind.annotation.RestController;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.fastcode.security.SecurityConstants;
import com.fastcode.security.SecurityUtils;
import java.util.List;
import javax.persistence.EntityNotFoundException;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import com.fastcode.domain.model.RoleEntity;
import com.fastcode.domain.authorization.role.IRoleManager;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.model.UserEntity;
import java.util.ArrayList;
import java.util.stream.Collectors;

@RestController 
@RequestMapping("/auth")
@SuppressWarnings({ "rawtypes", "unchecked" })
public class AuthenticationController { 

	@Autowired 
	private JWTAppService _jwtAppService;

	@Autowired
	private IUserManager _userMgr;

	@Autowired
	private IRoleManager _roleManager;

	@Autowired
	private SecurityUtils utils;

	@Autowired 
	private HttpServletRequest request;

	@Autowired
	private Environment environment;

	@RequestMapping(value = "/myPermissions", method = RequestMethod.GET)
	public ResponseEntity getMeInfo() throws Exception{

		String token = utils.getTokenFromCookies(request.getCookies());
		String userName = "";

		SignedJWT accessToken = null;
		JWTClaimsSet claimSet = null;

		accessToken = SignedJWT.parse(token.replace(SecurityConstants.TOKEN_PREFIX, ""));
		claimSet = accessToken.getJWTClaimsSet();
		userName = claimSet.getSubject();

		if(environment.getProperty("fastCode.auth.userOnly").equalsIgnoreCase("true")) {


			// Add all the roles and permissions in a list and then convert the list into all permissions, removing duplicates
			List<String> permissions=null;
			UserEntity user = _userMgr.findByUserName(userName);  
			if(user !=null )
			{
				permissions = utils.getAllPermissionsFromUserAndRole(user);
			}
			else
				throw new EntityNotFoundException (
						String.format("There does not exist a user with a name=%s", userName));
			return new ResponseEntity(permissions, HttpStatus.OK);}
		else {
			List<String> groups = new ArrayList<String>();
			groups = (ArrayList<String>) claimSet.getClaims().get("groups");
			List<String> permissionsList = new ArrayList<String>();
			for( String item : groups)
			{
				UserEntity user = _userMgr.findByUserName(userName);  
				RoleEntity role = _roleManager.findByRoleNameAndTenantId(item, user.getOrganization().getId() );
				if(role != null) {
					List<String> permissions= utils.getAllPermissionsFromRole(role);

					permissionsList.addAll(permissions);
				}
				else
					throw new EntityNotFoundException(
							String.format("There does not exist a role with a name=%s", item));

			}
			permissionsList= permissionsList.stream().distinct().collect(Collectors.toList());

			return new ResponseEntity(permissionsList, HttpStatus.OK);
		}
	}

	@RequestMapping(value = "/logout", method = RequestMethod.POST) 
	public ResponseEntity logout(HttpServletRequest request, HttpServletResponse response) throws Exception { 

		String token = request.getHeader(SecurityConstants.HEADER_STRING);
		_jwtAppService.deleteToken(token);

		handleLogOutResponse(response);
		return new ResponseEntity(new EmptyJsonResponse(), HttpStatus.OK); 
	} 

	private void handleLogOutResponse(HttpServletResponse response) {
		Cookie[] cookies = request.getCookies();
		for (Cookie cookie : cookies) {
			if(cookie.getName().equals("Authentication")) {
			cookie.setMaxAge(0);
			cookie.setValue(null);
			cookie.setPath("/");
			response.addCookie(cookie);
			}
		}
	}

	@RequestMapping(method = RequestMethod.OPTIONS) 
	public ResponseEntity getCsrfToken(HttpServletRequest request) {
		return new ResponseEntity(null, HttpStatus.OK);
	}

	//    @RequestMapping("/oidc") 
	//    public void securedPageOIDC(Model model, OAuth2AuthenticationToken authentication) { 
	// 
	//        connection.getJwtToken((List<String>) authentication.getPrincipal().getAttributes().get("groups"), (String) authentication.getPrincipal().getAttributes().get("preferred_username")); 
	// 
	//    } 


} 