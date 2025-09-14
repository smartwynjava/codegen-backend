package [=PackageName].security;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;
import java.util.Optional;
import javax.servlet.http.Cookie;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.stereotype.Component;
import [=PackageName].domain.core.authorization.rolepermission.Rolepermission;
<#if AuthenticationType != "database" && AuthenticationType == "ldap">
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]permission.I[=AuthenticationTable]permissionRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]permission.[=AuthenticationTable]permission;
import [=PackageName].domain.core.authorization.role.Role;
import [=PackageName].domain.core.authorization.rolepermission.IRolepermission;
import [=PackageName].domain.core.authorization.rolepermission.IRolepermissionRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]role;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepository;
<#else>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]permission.[=AuthenticationTable]permission;
import [=PackageName].domain.core.authorization.rolepermission.IRolepermissionRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.[=AuthenticationTable]role;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]permission.I[=AuthenticationTable]permissionRepository;
</#if>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import lombok.NonNull;
import lombok.RequiredArgsConstructor;

@Component
@RequiredArgsConstructor
public class SecurityUtils {

    <#if AuthenticationType != "database" && UserOnly>
    @Qualifier("rolepermissionRepository")
    @NonNull private final IRolepermissionRepository rolepermissionRepository;
    
    @Qualifier("[=AuthenticationTable?uncap_first]permissionRepository")
    @NonNull private final I[=AuthenticationTable]permissionRepository [=AuthenticationTable?lower_case]permissionRepository;
    
    @Qualifier("[=AuthenticationTable?uncap_first]roleRepository")
    @NonNull private final I[=AuthenticationTable]roleRepository [=AuthenticationTable?lower_case]roleRepository;
    <#else>
    <#if AuthenticationType == "database">
    @Qualifier("[=AuthenticationTable?uncap_first]roleRepository")
    @NonNull private final I[=AuthenticationTable]roleRepository [=AuthenticationTable?lower_case]roleRepository;
    
    </#if>
    @Qualifier("rolepermissionRepository")
    @NonNull private final IRolepermissionRepository rolepermissionRepository;
    
    @Qualifier("[=AuthenticationTable?uncap_first]permissionRepository")
    @NonNull private final I[=AuthenticationTable]permissionRepository [=AuthenticationTable?lower_case]permissionRepository;
    </#if>
  
   <#if AuthenticationType != "database" && !UserOnly>
	public List<String> getAllPermissionsFromRole(Role role)
    {
    	List<String> permissions = new ArrayList<>();
    	
    	List<Rolepermission> srp= rolepermissionRepository.findByRoleId(role.getId());
    	for (Rolepermission item : srp) {
			permissions.add(item.getPermission().getName());
        }
    	
    	return permissions;
    	
    }
    
    public List<String> getAllPermissionsFromUserAndLdapRole([=AuthenticationTable] user, List<Long> roleIds) {
        List<String> permissions = new ArrayList<>();

        for (Long urId : roleIds) {
            List<Rolepermission> srp = rolepermissionRepository.findByRoleId(urId);
            for (Rolepermission item : srp) {
                permissions.add(item.getPermission().getName());
            }
        }

		List<[=AuthenticationTable]permission> spe = [=AuthenticationTable?lower_case]permissionRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>[=AuthenticationTable?uncap_first].getId()<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first].get[=key?cap_first](),<#else>[=AuthenticationTable?uncap_first].get[=key?cap_first]()</#if></#list></#if>);

        for ([=AuthenticationTable]permission up : spe) {
            if (permissions.contains(up.getPermission().getName()) && (up.getRevoked() != null && up.getRevoked())) {
                permissions.remove(up.getPermission().getName());
            }
            if (!permissions.contains(up.getPermission().getName()) && (up.getRevoked() == null || !up.getRevoked())) {
                permissions.add(up.getPermission().getName());
            }
        }

        return permissions.stream().distinct().collect(Collectors.toList());
    }
    
   <#else>
    public List<String> getAllPermissionsFromUserAndRole([=AuthenticationTable] [=AuthenticationTable?uncap_first]) {

        List<String> permissions = new ArrayList<>();
        List<[=AuthenticationTable]role> ure = [=AuthenticationTable?lower_case]roleRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>[=AuthenticationTable?uncap_first].getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first].get[=key?cap_first](),<#else>[=AuthenticationTable?uncap_first].get[=key?cap_first]()</#if></#list></#if>);

        for ([=AuthenticationTable]role ur : ure) {

            List<Rolepermission> srp= rolepermissionRepository.findByRoleId(ur.getRoleId());
            for (Rolepermission item : srp) {
                permissions.add(item.getPermission().getName());
            }
        }

        List<[=AuthenticationTable]permission> spe = [=AuthenticationTable?lower_case]permissionRepository.findBy<#if (AuthenticationType!="none" && !UserInput??)>UserId<#elseif AuthenticationType!="none" && UserInput??><#list AuthPrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?cap_first][=key?cap_first]And<#else>[=AuthenticationTable?cap_first][=key?cap_first]</#if></#list></#if>(<#if (AuthenticationType!="none" && !UserInput??)>[=AuthenticationTable?uncap_first].getId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>[=AuthenticationTable?uncap_first].get[=key?cap_first](),<#else>[=AuthenticationTable?uncap_first].get[=key?cap_first]()</#if></#list></#if>);

        for ([=AuthenticationTable]permission up : spe) {

            if(permissions.contains(up.getPermission().getName()) && (up.getRevoked() != null && up.getRevoked()))
            {
                permissions.remove(up.getPermission().getName());
            }
            if(!permissions.contains(up.getPermission().getName()) && (up.getRevoked()==null || !up.getRevoked()))
            {
                permissions.add(up.getPermission().getName());

            }
        }
		
		return permissions
				.stream()
				.distinct()
				.collect(Collectors.toList());
	}
	</#if>
	
	public String getTokenFromCookies(Cookie[] cookies)
    {
    	if(cookies !=null) {
    		for(Cookie c : cookies)
			{
				if(c.getName().equals(SecurityConstants.HEADER_STRING_AUTHENTICATION)) {
					return c.getValue();
				}
			}
    	}
    	return null;
    }
	
	public static Optional<String> getCurrentUserLogin() {
        SecurityContext securityContext = SecurityContextHolder.getContext();
        return Optional.ofNullable(securityContext.getAuthentication())
            .map(authentication -> {
                if (authentication.getPrincipal() instanceof UserDetails) {
                    UserDetails springSecurityUser = (UserDetails) authentication.getPrincipal();
                    return springSecurityUser.getUsername();
                } else if (authentication.getPrincipal() instanceof String) {
                    return (String) authentication.getPrincipal();
                }
                return null;
            });
    }

}
