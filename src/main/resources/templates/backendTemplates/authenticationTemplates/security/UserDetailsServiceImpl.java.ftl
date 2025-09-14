package [=PackageName].security;

import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppService;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Repository;

import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Component;

import java.util.List;

@Component
@RequiredArgsConstructor
public class UserDetailsServiceImpl implements UserDetailsService {

<#--	public UserDetailsServiceImpl(@Qualifier("[=AuthenticationTable?uncap_first]AppService")I[=AuthenticationTable]AppService userAppService) {-->
<#--	}-->

	@Qualifier("[=AuthenticationTable?uncap_first]Repository")
	@NonNull private final I[=AuthenticationTable]Repository usersRepository;

	@NonNull private final SecurityUtils securityUtils;

	@Override
	public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {

    <#if UserInput?? && AuthenticationFields??>
    [=AuthenticationTable] applicationUser = usersRepository.findBy[=AuthenticationFields.UserName.fieldName?cap_first]IgnoreCase(username);       
    <#else>
    [=AuthenticationTable] applicationUser = usersRepository.findByUserNameIgnoreCase(username);
    </#if>

	if (applicationUser == null) {
		throw new UsernameNotFoundException(username);
	}

	List<String> permissions = securityUtils.getAllPermissionsFromUserAndRole(applicationUser);
	String[] groupsArray = new String[permissions.size()];
   	List<GrantedAuthority> authorities = AuthorityUtils.createAuthorityList(permissions.toArray(groupsArray));

    <#if UserInput?? && AuthenticationFields??>
	return new org.springframework.security.core.userdetails.User(applicationUser.get[=AuthenticationFields.UserName.fieldName?cap_first](), applicationUser.get[=AuthenticationFields.Password.fieldName?cap_first](), authorities); // User class implements UserDetails Interface
	<#else>
    return new org.springframework.security.core.userdetails.User(applicationUser.getUserName(), applicationUser.getPassword(), authorities); // User class implements UserDetails Interface
    </#if>
	}


}
