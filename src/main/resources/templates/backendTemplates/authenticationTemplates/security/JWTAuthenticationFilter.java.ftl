package [=PackageName].security;

import [=PackageName].domain.core.authorization.jwtentity.IJwtRepository;
import [=PackageName].domain.core.authorization.jwtentity.JwtEntity;

<#if ProcessManagement>
import [=PackageName].application.processmanagement.FlowableIdentityService;
</#if>
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import org.springframework.security.authentication.AuthenticationManager;
<#if AuthenticationType == "database" || (AuthenticationType == "ldap" )>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Repository;
</#if>
<#if AuthenticationType == "ldap">
import [=PackageName].domain.core.authorization.role.IRoleRepository;
import [=PackageName].domain.core.authorization.role.Role;
<#if UserOnly>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepository;   
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]role;   
</#if>
</#if>
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.AuthenticationException;

<#if AuthenticationType == "ldap">
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.ldap.userdetails.LdapUserDetailsImpl;
import org.springframework.security.core.GrantedAuthority;
</#if>
<#if AuthenticationType == "database">
import org.apache.http.auth.InvalidCredentialsException;
</#if>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import org.springframework.security.core.Authentication;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.context.ApplicationContext;
import org.springframework.http.MediaType;

import javax.servlet.http.Cookie;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.*;
import java.util.stream.Collectors;

public class JWTAuthenticationFilter extends UsernamePasswordAuthenticationFilter {

    <#if AuthenticationType == "ldap">
    private SecurityUtils securityUtils;
    private IRoleRepository _roleRepository;
    <#if UserOnly>
    private I[=AuthenticationTable]roleRepository _userRoleRepository;
    </#if>
    </#if>
    <#if AuthenticationType == "database" || AuthenticationType == "ldap">
    private I[=AuthenticationTable]Repository _userRepository;
    
    <#if ProcessManagement>
    private FlowableIdentityService idmIdentityService;
    private static final String COOKIE_NAME = "FLOWABLE_REMEMBER_ME";
	</#if>
    </#if>
    private IJwtRepository jwtRepo;
    private AuthenticationManager authenticationManager;

    public JWTAuthenticationFilter(AuthenticationManager authenticationManager,ApplicationContext ctx<#if AuthenticationType == "database" || AuthenticationType == "ldap">,I[=AuthenticationTable]Repository [=AuthenticationTable?uncap_first]Repository</#if><#if AuthenticationType == "ldap">, IRoleRepository roleRepository <#if UserOnly>,I[=AuthenticationTable]roleRepository userRoleRepository</#if></#if>) {
        this.authenticationManager = authenticationManager;
        <#if AuthenticationType == "ldap">
    	this.securityUtils = ctx.getBean(SecurityUtils.class);
    	this._userRepository = [=AuthenticationTable?uncap_first]Repository;
    	this._roleRepository = roleRepository;
    	<#if UserOnly>
    	this._userRoleRepository = userRoleRepository;
    	</#if>
    	</#if>
    	<#if AuthenticationType == "database">
    	this._userRepository = [=AuthenticationTable?uncap_first]Repository;
    	</#if>
		this.jwtRepo = ctx.getBean(IJwtRepository.class);
		<#if ProcessManagement>
 		this.idmIdentityService = ctx.getBean(FlowableIdentityService.class);
	 	</#if>
    }
    
    <#if AuthenticationType != "none">
    @Override
    public Authentication attemptAuthentication(HttpServletRequest request,
                                                HttpServletResponse res) throws AuthenticationException {
        try {
            LoginUserInput creds = new ObjectMapper()
                    .readValue(request.getInputStream(), LoginUserInput.class);
   <#if AuthenticationType == "database">
        <#if UserInput?? && AuthenticationFields??>
        [=AuthenticationTable] user = _userRepository.findBy[=AuthenticationFields.UserName.fieldName?cap_first]IgnoreCase(creds.getUserName());       
        if(user != null && user.get[=AuthenticationFields.IsActive.fieldName?cap_first]())
        <#else>
        [=AuthenticationTable] user = _userRepository.findByUserNameIgnoreCase(creds.getUserName());
        if(user != null && user.getIsActive())
        </#if>   
		{
			return authenticationManager.authenticate(
				new UsernamePasswordAuthenticationToken(creds.getUserName(),creds.getPassword(),new ArrayList<>()));
		}
		else
			throw new InvalidCredentialsException("Invalid Credentials");
    <#else>
    		return authenticationManager.authenticate(
				new UsernamePasswordAuthenticationToken(creds.getUserName(),creds.getPassword(),new ArrayList<>()));
    </#if>
		} catch (IOException<#if AuthenticationType == "database"> | InvalidCredentialsException</#if> e) {
            throw new RuntimeException(e);
        }
    }
    </#if>
    
    @Override
    protected void successfulAuthentication(HttpServletRequest request,
                                            HttpServletResponse response,
                                            FilterChain chain,
                                            Authentication auth) throws IOException {

        Claims claims = Jwts.claims();
        Claims cookieClaims = Jwts.claims();
        String userName = "";
        response.setContentType("application/json");
		PrintWriter out = response.getWriter();
        <#if ProcessManagement>
        String cookieValue = null;
	    </#if>
   
        <#if AuthenticationType == "database">
            if (auth != null && auth.getPrincipal() instanceof org.springframework.security.core.userdetails.User) {
                userName = ((org.springframework.security.core.userdetails.User) auth.getPrincipal()).getUsername();
                claims.setSubject(userName);
                cookieClaims.setSubject(userName);
            }
        </#if>    
        <#if AuthenticationType == "ldap">
            if (auth != null && auth.getPrincipal() instanceof LdapUserDetailsImpl) {
                userName = ((LdapUserDetailsImpl) auth.getPrincipal()).getUsername();
                claims.setSubject(userName);
                cookieClaims.setSubject(userName);
            }
        </#if>  
        <#if ProcessManagement>
            //Flowable IDM Support
            if(userName != "") {
                 cookieValue = idmIdentityService.createTokenAndCookie(userName, request, res);
            }
	    </#if>  
        
        <#if AuthenticationType == "database">
        claims.put("scopes", (auth.getAuthorities().stream().map(s -> s.toString()).collect(Collectors.toList())));
        <#if UserInput?? && AuthenticationFields??>
        [=AuthenticationTable] user = _userRepository.findBy[=AuthenticationFields.UserName.fieldName?cap_first]IgnoreCase(userName);       
        <#else>
        [=AuthenticationTable] user = _userRepository.findByUserNameIgnoreCase(userName);
        </#if>
        <#if RegistrationModule>
        if (user != null && (user.get<#if AuthenticationFields??>[=AuthenticationFields.IsEmailConfirmed.fieldName?cap_first]<#else>IsEmailConfirmed</#if>() == null || !user.get<#if AuthenticationFields??>[=AuthenticationFields.IsEmailConfirmed.fieldName?cap_first]<#else>IsEmailConfirmed</#if>())) {

			out.println("{");
			out.println(
					"\"message\":" + "\"User email is not confirmed\","
					);
			out.println(
					"\"status\":" + "\"EmailNotConfirmed\""
					);
			out.println("}");
			out.close();
			return;
		} else {
		</#if>
        </#if>
        <#if AuthenticationType == "ldap">
        List<String> permissionsList = new ArrayList<String>();
		
		<#if UserInput?? && AuthenticationFields??>
        [=AuthenticationTable] user = _userRepository.findBy[=AuthenticationFields.UserName.fieldName?cap_first]IgnoreCase(userName);       
        <#else>
        [=AuthenticationTable] user = _userRepository.findByUserNameIgnoreCase(userName);
        </#if>   
           
        if (user == null) {
            // Insert the user into the database
            user = new [=AuthenticationTable]();
            <#if UserInput?? && AuthenticationFields??>
            user.set[=AuthenticationFields.UserName.fieldName?cap_first](userName);
        	<#else>
        	user.setUserName(userName);
        	</#if>
            user.setVersiono(0L);
            _userRepository.save(user);
            <#if AuthenticationType == "ldap" && UserOnly>
            assignDefaultRole(user);
            </#if>
            _userRepository.flush();
		}
        List<GrantedAuthority> authorities = null;

        <#if !UserOnly>
		List<Long> roleIds = getRoleIds((List<GrantedAuthority>) auth.getAuthorities());
        //Need to write the method GetRoleIds; Iterate over List<GrantedAuthority>; an item authority is just a  (role name); get roleId from role repo using the role name
        List<String> permissions = securityUtils.getAllPermissionsFromUserAndLdapRole(user, roleIds);
        permissionsList.addAll(permissions);
        String[] groupsArray = new String[permissionsList.size()];
        authorities = AuthorityUtils.createAuthorityList(permissionsList.toArray(groupsArray));
        <#else>
         
        List<String> permissions = securityUtils.getAllPermissionsFromUserAndRole(user);
        permissionsList.addAll(permissions);
        String[] groupsArray = new String[permissionsList.size()];
        authorities = AuthorityUtils.createAuthorityList(permissionsList.toArray(groupsArray));
        </#if>
        
		claims.put("scopes", (authorities.stream().map(s -> s.toString()).collect(Collectors.toList())));
        </#if>
        
        Date expDate = new Date(System.currentTimeMillis() + SecurityConstants.EXPIRATION_TIME);
		Long time = SecurityConstants.EXPIRATION_TIME/1000;
		
		claims.setExpiration(expDate);
		cookieClaims.setExpiration(expDate);
		
		String authorizationToken = Jwts.builder()
				.setClaims(claims)
				.signWith(SignatureAlgorithm.HS512, SecurityConstants.SECRET.getBytes())
				.compact();
		
		String authenticationToken = Jwts.builder()
				.setClaims(cookieClaims)
				.signWith(SignatureAlgorithm.HS512, SecurityConstants.SECRET.getBytes())
				.compact();
 
        // Add the user and token to the JwtEntity table 
        JwtEntity jwt = new JwtEntity(); 
        jwt.setAuthorizationToken(SecurityConstants.TOKEN_PREFIX + authorizationToken); 
        jwt.setUserName(userName); 
        jwt.setAuthenticationToken(SecurityConstants.TOKEN_PREFIX + authenticationToken);
        
        jwtRepo.save(jwt); 
        
        Cookie authenticationCookie =  new Cookie(SecurityConstants.HEADER_STRING_AUTHENTICATION, SecurityConstants.TOKEN_PREFIX + authenticationToken);
		authenticationCookie.setPath("/");
		authenticationCookie.setSecure(true);
		authenticationCookie.setHttpOnly(true);
		authenticationCookie.setMaxAge(time.intValue());
		
		response.setHeader("Access-Control-Allow-Credentials", "true");
		response.addCookie(authenticationCookie);

        response.addHeader(SecurityConstants.HEADER_STRING, SecurityConstants.TOKEN_PREFIX + authorizationToken);
        response.setContentType("application/json");

        out.println("{");
        out.println("\"token\":" + "\"" + SecurityConstants.TOKEN_PREFIX + authorizationToken + "\"");
        <#if ProcessManagement>
         if(cookieValue != null) {
             out.println(",\"" + COOKIE_NAME + "\":" + "\"" + cookieValue + "\"");
         }
	    </#if>
        out.println("}");
        out.close();
        <#if AuthenticationType == "database" && RegistrationModule>
        }
        </#if>

    }
    
    @Override
    protected void unsuccessfulAuthentication(HttpServletRequest request, HttpServletResponse response, AuthenticationException authException) throws IOException {
	    logger.info("Authentication failed");
	    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
	    response.setContentType(MediaType.TEXT_PLAIN_VALUE);
	    response.getWriter().print(authException.getLocalizedMessage());
	    response.getWriter().flush();
    }

    <#if AuthenticationType == "ldap" && !UserOnly>
	protected List<Long> getRoleIds(List<GrantedAuthority> authorities) {
        List<Long> roleIds = new ArrayList<Long>();

        for (GrantedAuthority ga : authorities) {

            String roleName = ga.getAuthority();
            Role role = _roleRepository.findByRoleNameIgnoreCase(roleName);

            if (role != null) {
                Long roleId = role.getId();
                roleIds.add(roleId);
            }
        }
        return roleIds;
    }
    </#if>
    <#if AuthenticationType == "ldap" && UserOnly>
    public void assignDefaultRole([=AuthenticationTable?cap_first] user) {
    	
    	Role role = _roleRepository.findByRoleName("ROLE_Default");
        [=AuthenticationTable]role userrole = new [=AuthenticationTable]role();
        userrole.setRole(role);
        userrole.set[=AuthenticationTable?cap_first](user);
        userrole.set<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable][=key?cap_first]And<#else>[=AuthenticationTable][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>user.getId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list AuthPrimaryKeys as key,value><#if key_has_next>user.get[=AuthenticationTable][=key?cap_first](),<#else>user.get[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>);
        userrole.setRoleId(role.getId());
        userrole.setVersiono(0L);
        _userRoleRepository.save(userrole);
    }
    </#if>
}
