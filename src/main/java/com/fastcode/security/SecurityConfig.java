package com.fastcode.security;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.web.csrf.CookieCsrfTokenRepository;
import org.springframework.context.ApplicationContext;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpMethod;
import org.springframework.security.authentication.AuthenticationProvider;
import org.springframework.security.config.annotation.authentication.builders.AuthenticationManagerBuilder;
import org.springframework.security.config.annotation.method.configuration.EnableGlobalMethodSecurity;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.annotation.web.configuration.WebSecurityConfigurerAdapter;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import static com.fastcode.security.SecurityConstants.CONFIRM;
import static com.fastcode.security.SecurityConstants.REGISTER;

import javax.naming.AuthenticationNotSupportedException;

@Configuration
@EnableWebSecurity
@EnableGlobalMethodSecurity(prePostEnabled = true, securedEnabled = true)
public class SecurityConfig extends WebSecurityConfigurerAdapter {

	@Autowired
	private CustomUserDetailsService userDetailsService;

	@Autowired
	private ApplicationContext context;

	@Autowired
	private Environment env;

	/**
	 * This is where access to various resources (urls) in the application is
	 * defined
	 */
	@Override
	protected void configure(HttpSecurity http) throws Exception {
		http
		.cors()
		.and()
//		.csrf().ignoringAntMatchers("/","/auth","/auth/logout").csrfTokenRepository(CookieCsrfTokenRepository.withHttpOnlyFalse()).and()
	 	.csrf().disable()
		.sessionManagement().sessionCreationPolicy(SessionCreationPolicy.STATELESS).and()
		.authorizeRequests()
		.antMatchers(
				"/",
				"/auth",
				"/password/**",
                "/register/**",
                "/v2/api-docs",
                "/actuator/**",
                "/configuration/ui",
                "/swagger-resources",
                "/configuration/security",
                "/swagger-ui.html",
                "/webjars/**",
                "/swagger-resources/configuration/ui",
                "/swagger-resources/configuration/security",
                "/browser/index.html#",
                "/browser/**").permitAll()
		.antMatchers(HttpMethod.POST, REGISTER).permitAll()
		.antMatchers(HttpMethod.POST, CONFIRM).permitAll()
		.anyRequest().authenticated()
		.and()
		.addFilter(new JWTAuthenticationFilter(authenticationManager(),context))
		.addFilter(new JWTAuthorizationFilter(authenticationManager(),context))
		.headers()
	    .contentSecurityPolicy("script-src 'self'");
		
	}

	/**
	 * Create an instance of the custom authentication filter which intercepts and
	 * processes the end user's login form submission for further authentication
	 * processing. This filter is added before other filters so that it can
	 * intercept the user login form submission and extract the the additional
	 * 'tenant' field
	 * 
	 * @return
	 * @throws Exception
	 */

	@Autowired
	public void configureGlobal(AuthenticationManagerBuilder auth) throws Exception {

		if (env.getProperty("fastCode.auth.method").equalsIgnoreCase("database") || 
				env.getProperty("fastCode.auth.method").equalsIgnoreCase("oidc") ) {
			auth.authenticationProvider(authProvider());
		}
		else if (env.getProperty("fastCode.auth.method").equalsIgnoreCase("ldap") ) {
			auth
			.ldapAuthentication()
			.contextSource()
			.url(env.getProperty("fastCode.ldap.contextsourceurl"))
			.managerDn(env.getProperty("fastCode.ldap.manager.dn"))
			.managerPassword(env.getProperty("fastCode.ldap.manager.password"))
			.and()
			.userSearchBase(env.getProperty("fastCode.ldap.usersearchbase"))
			.userSearchFilter(env.getProperty("fastCode.ldap.usersearchfilter"))
			.groupSearchBase(env.getProperty("fastCode.ldap.groupsearchbase"))
			.groupSearchFilter(env.getProperty("fastCode.ldap.groupsearchfilter"))
			.rolePrefix(env.getProperty("fastCode.ldap.roleprefix"));
		}
		else {
			throw new AuthenticationNotSupportedException();
		}
	}

	/**
	 * Authentication provider which provides the logged in user's credentials for
	 * verification and authentication if they are coeect
	 * 
	 * @return
	 */

	public AuthenticationProvider authProvider() {
		// The custom authentication provider defined for this app
		CustomUserDetailsAuthenticationProvider provider = new CustomUserDetailsAuthenticationProvider(
				passwordEncoder(), userDetailsService);
		return provider;
	}

	@Bean(name = "passwordEncoder")
	public PasswordEncoder passwordEncoder() {
		return new BCryptPasswordEncoder();
	}

}
