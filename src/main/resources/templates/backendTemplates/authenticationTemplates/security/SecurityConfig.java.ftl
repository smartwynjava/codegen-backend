package [=PackageName].security;

<#if AuthenticationType !="oidc">
import org.springframework.core.env.Environment; 
</#if>
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.ApplicationContext;
import org.springframework.security.web.csrf.CookieCsrfTokenRepository;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpMethod;
import org.springframework.security.config.annotation.authentication.builders.AuthenticationManagerBuilder;
import org.springframework.security.config.annotation.method.configuration.EnableGlobalMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configuration.WebSecurityConfigurerAdapter;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
<#if AuthenticationType == "database" || AuthenticationType == "ldap">
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]Repository;
</#if>
<#if AuthenticationType == "ldap">
import [=PackageName].domain.core.authorization.role.IRoleRepository;
<#if UserOnly>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleRepository; 
</#if>
</#if> 
<#if AuthenticationType !="oidc">
import [=PackageName].security.JWTAuthenticationFilter;
</#if>
import [=PackageName].security.JWTAuthorizationFilter;

import static [=PackageName].security.SecurityConstants.CONFIRM;
import static [=PackageName].security.SecurityConstants.REGISTER;
import javax.naming.AuthenticationNotSupportedException;

import lombok.NonNull;
import lombok.RequiredArgsConstructor;

@Configuration
@EnableWebSecurity
@EnableGlobalMethodSecurity(prePostEnabled = true)
@RequiredArgsConstructor
public class SecurityConfig extends WebSecurityConfigurerAdapter {

<#if AuthenticationType =="database">
    @NonNull private final UserDetailsServiceImpl userDetailsService;
</#if>
<#if AuthenticationType !="oidc">
    @NonNull private final Environment env;
</#if>

<#if AuthenticationType == "database" || AuthenticationType == "ldap">
	@Qualifier("[=AuthenticationTable?uncap_first]Repository")
    @NonNull private final I[=AuthenticationTable]Repository [=AuthenticationTable?uncap_first]Repository;
</#if>
<#if AuthenticationType == "ldap"> 
    @Qualifier("roleRepository")
    @NonNull private IRoleRepository roleRepository;
    
    <#if UserOnly>
    @Qualifier("[=AuthenticationTable?lower_case]roleRepository")
    private I[=AuthenticationTable]roleRepository userRoleRepository;
    </#if>
</#if>   

    @NonNull private final ApplicationContext context;
    
    @Override
    protected void configure(HttpSecurity http) throws Exception {

	    http
	    .cors()
	    .and()
	    .csrf().ignoringAntMatchers("/auth","/auth/logout")
	    .csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse()).and()
	    .sessionManagement().sessionCreationPolicy(SessionCreationPolicy.STATELESS).and()
	    .authorizeRequests()
	    .antMatchers("/auth",<#if ReportingModule>"/reporting/viewResource/**",</#if><#if AuthenticationType =="database"><#if RegistrationModule>"/register/**",</#if>"/password/forgot","/password/reset",</#if>"/v2/api-docs", "/actuator/**", "/configuration/ui", "/swagger-resources", "/configuration/security", "/v3/api-docs/**", "/swagger-ui/**", "/swagger-ui.html", "/webjars/**", "/swagger-resources/configuration/ui", "/swagger-resources/configuration/security", "/browser/index.html#", "/browser/**").permitAll()
	    .antMatchers(HttpMethod.POST, REGISTER).permitAll()
	    .antMatchers(HttpMethod.POST, CONFIRM).permitAll()
	    .anyRequest().authenticated()
	    .and()
	    <#if AuthenticationType !="oidc">
	    .addFilter(new JWTAuthenticationFilter(authenticationManager(),context<#if AuthenticationType == "database" || AuthenticationType == "ldap">,[=AuthenticationTable?uncap_first]Repository</#if><#if AuthenticationType == "ldap">,roleRepository <#if UserOnly>, userRoleRepository</#if></#if>))
	    </#if>
	    .addFilter(new JWTAuthorizationFilter(authenticationManager(),context));

    }

<#if AuthenticationType !="oidc">
    @Autowired
    public void configure(AuthenticationManagerBuilder auth) throws Exception {

      <#if AuthenticationType =="database">
            auth
                    .userDetailsService(userDetailsService)
                    .passwordEncoder(new BCryptPasswordEncoder());
        </#if>
        <#if AuthenticationType =="ldap">
          auth
                .ldapAuthentication()
                .contextSource()
                .url(env.getProperty("fastCode.ldap.contextsourceurl"))
                .managerDn(env.getProperty("fastCode.ldap.manager.dn"))
                .managerPassword(env.getProperty("fastCode.ldap.manager.password"))
                .and()
                <#if !UserOnly>
                .groupSearchBase(env.getProperty("fastCode.ldap.groupsearchbase"))
                .groupSearchFilter(env.getProperty("fastCode.ldap.groupsearchfilter"))
                .rolePrefix(env.getProperty("fastCode.ldap.roleprefix"))
                </#if>
                .userSearchBase(env.getProperty("fastCode.ldap.usersearchbase"))
                .userSearchFilter(env.getProperty("fastCode.ldap.usersearchfilter"));
        </#if>
       
    }
    
</#if>

}
