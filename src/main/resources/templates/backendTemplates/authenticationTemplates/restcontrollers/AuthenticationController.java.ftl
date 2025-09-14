package [=PackageName].restcontrollers.core;

import lombok.NonNull;
import lombok.RequiredArgsConstructor;
<#if AuthenticationType !="None" && AuthenticationType != "oidc"> 
import javax.servlet.http.Cookie;
import [=PackageName].security.JWTAppService;
import [=PackageName].security.SecurityConstants;
import [=CommonModulePackage].domain.EmptyJsonResponse;
import org.springframework.security.core.context.SecurityContextHolder; 
</#if>
import org.springframework.http.ResponseEntity; 
import org.springframework.beans.factory.annotation.Autowired; 
import org.springframework.http.HttpStatus; 
import org.springframework.web.bind.annotation.RequestMapping; 
import org.springframework.web.bind.annotation.RequestMethod; 
import org.springframework.web.bind.annotation.RestController; 
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
<#if AuthenticationType == "oidc">
import javax.servlet.http.HttpServletRequest;
import [=PackageName].security.SecurityConstants;
import [=PackageName].security.SecurityUtils;
import java.util.List;
import javax.persistence.EntityNotFoundException;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
<#if UserOnly>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Manager;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
<#else>
import [=PackageName].domain.core.authorization.role.Role;
import [=PackageName].domain.core.authorization.role.IRoleManager;
import java.util.ArrayList;
import java.util.stream.Collectors;
</#if>
</#if>
 
@RestController 
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthenticationController { 
    <#if AuthenticationType !="none" && AuthenticationType != "oidc">

	@NonNull protected final JWTAppService _jwtAppService;

	@NonNull protected final HttpServletRequest request;
	
	@NonNull protected final HttpServletResponse response;

	@RequestMapping(value = "/logout", method = RequestMethod.POST) 
	public ResponseEntity logout() { 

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
    </#if>
    <#if AuthenticationType == "oidc">
    <#if UserOnly>

	@NonNull protected final I[=AuthenticationTable]Manager _userMgr;
    <#else>

	@NonNull protected final IRoleManager _roleManager;
    </#if>

	@NonNull protected final SecurityUtils utils;

	@NonNull protected final HttpServletRequest request;

	@RequestMapping(value = "/myPermissions", method = RequestMethod.GET, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity getMeInfo() throws Exception{

		String token = utils.getTokenFromCookies(req.getCookies());
		String userName = "";
		
		SignedJWT accessToken = null;
		JWTClaimsSet claimSet = null;
		
		accessToken = SignedJWT.parse(token.replace(SecurityConstants.TOKEN_PREFIX, ""));
		claimSet = accessToken.getJWTClaimsSet();
		userName = claimSet.getSubject();
		
		<#if UserOnly>
		// Add all the roles and permissions in a list and then convert the list into all permissions, removing duplicates
		List<String> permissions=null;
		[=AuthenticationTable] user = _userMgr.findBy<#if AuthenticationFields?? && AuthenticationFields.UserName??>[=AuthenticationFields.UserName.fieldName?cap_first]<#else>UserName</#if>(userName);  
		if(user !=null )
		{
			permissions = utils.getAllPermissionsFromUserAndRole(user);
		}
		else
			throw new EntityNotFoundException (
					String.format("There does not exist a user with a name=%s", userName));
		return new ResponseEntity(permissions, HttpStatus.OK);
		<#else>
		List<String> groups = new ArrayList<String>();
		groups = (ArrayList<String>) claimSet.getClaims().get("groups");
		List<String> permissionsList = new ArrayList<String>();
		for( String item : groups)
		{
			Role role = _roleManager.findByRoleName(item);
			if(role != null) {
				List<String> permissions= utils.getAllPermissionsFromRole(role);

				permissionsList.addAll(permissions);
			}
		else
			throw new EntityNotFoundException(
					String.format("There does not exist a role with a name=%s", item));

		}
		permissionsList= permissionsList.stream().distinct().collect(Collectors.toList());

		return new ResponseEntity<>(permissionsList, HttpStatus.OK);
        </#if>
	}

    </#if>
    
    @RequestMapping(method = RequestMethod.OPTIONS) 
    public ResponseEntity getCsrfToken(HttpServletRequest request) {
        return new ResponseEntity<>("", HttpStatus.OK);
    }
    
} 
