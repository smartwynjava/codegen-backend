package com.fastcode.security;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.nimbusds.jose.JWSVerifier;
import com.nimbusds.jose.crypto.RSASSAVerifier;
import com.nimbusds.jose.jwk.JWKSet;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import com.fastcode.commons.error.ApiError;
import com.fastcode.commons.error.ExceptionMessageConstants;
import com.fastcode.commons.logging.LoggingHelper;
import io.jsonwebtoken.*;
import org.apache.commons.lang3.StringUtils;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.web.authentication.www.BasicAuthenticationFilter;
import org.springframework.context.ApplicationContext;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import java.util.stream.Collectors;
import com.fastcode.domain.model.JwtEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.irepository.IJwtRepository;
import java.net.URL;
import org.springframework.security.core.authority.AuthorityUtils;
import java.util.*;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.OutputStream;

public class JWTAuthorizationFilter extends BasicAuthenticationFilter {

	private IJwtRepository jwtRepo;
	private Environment environment;
	private SecurityUtils securityUtils;
	private IUserManager _userMgr;

	public JWTAuthorizationFilter(AuthenticationManager authManager,ApplicationContext ctx) {
		super(authManager);
		this.jwtRepo = ctx.getBean(IJwtRepository.class);
		this.environment = ctx.getBean(Environment.class);
		this.securityUtils = ctx.getBean(SecurityUtils.class);
		this._userMgr = ctx.getBean(IUserManager.class);
	}

	@Override
	protected void doFilterInternal(HttpServletRequest req,
			HttpServletResponse res,
			FilterChain chain) throws IOException, ServletException {
		String authenticationToken = securityUtils.getTokenFromCookies(req.getCookies()); 
		String authorizationToken = req.getHeader(SecurityConstants.HEADER_STRING);

		if (authorizationToken == null || authenticationToken == null || !authorizationToken.startsWith(SecurityConstants.TOKEN_PREFIX) || !authenticationToken.startsWith(SecurityConstants.TOKEN_PREFIX)) {
			chain.doFilter(req, res);
			return;
		}

		ApiError apiError = new ApiError(HttpStatus.UNAUTHORIZED);
		LoggingHelper logHelper = new LoggingHelper();
		try {
			if(environment.getProperty("fastCode.auth.method").equalsIgnoreCase("database")) {
				CustomAuthenticationToken customAuthentication =null;
				customAuthentication = getDatabaseAuthentication(req);
				SecurityContextHolder.getContext().setAuthentication(customAuthentication);
			} else {
				UsernamePasswordAuthenticationToken authentication = null;
				authentication = getAuthentication(req);
				SecurityContextHolder.getContext().setAuthentication(authentication);
			}

			chain.doFilter(req, res);
			return;

		} catch (ExpiredJwtException exception) {
			apiError.setMessage(ExceptionMessageConstants.TOKEN_EXPIRED);
			logHelper.getLogger().error("An Exception Occurred:", exception);
			res.setStatus(401);
		} catch (UnsupportedJwtException exception) {
			apiError.setMessage(ExceptionMessageConstants.TOKEN_UNSUPPORTED);
			logHelper.getLogger().error("An Exception Occurred:", exception);
			res.setStatus(401);
		} catch (MalformedJwtException exception) {
			apiError.setMessage(ExceptionMessageConstants.TOKEN_MALFORMED);
			logHelper.getLogger().error("An Exception Occurred:", exception);
			res.setStatus(401);
		} catch (SignatureException exception) {
			apiError.setMessage(ExceptionMessageConstants.TOKEN_INCORRECT_SIGNATURE);
			logHelper.getLogger().error("An Exception Occurred:", exception);
			res.setStatus(401);
		} catch (IllegalArgumentException exception) {
			apiError.setMessage(ExceptionMessageConstants.TOKEN_ILLEGAL_ARGUMENT);
			logHelper.getLogger().error("An Exception Occurred:", exception);
			res.setStatus(401);
		} catch (JwtException exception) {
			apiError.setMessage(ExceptionMessageConstants.TOKEN_UNAUTHORIZED);
			logHelper.getLogger().error("An Exception Occurred:", exception);
			res.setStatus(401);
		}

		OutputStream out = res.getOutputStream();
		com.fasterxml.jackson.databind.ObjectMapper mapper = new ObjectMapper();
		mapper.writeValue(out, apiError);
		out.flush();
	}

	//	private ResponseEntity<Object> buildResponseEntity(ApiError apiError) {
	//		return new ResponseEntity<>(apiError, apiError.getStatus());
	//	}

	private CustomAuthenticationToken getDatabaseAuthentication(HttpServletRequest request) throws JwtException {

		String authorizationToken = request.getHeader(SecurityConstants.HEADER_STRING);
		String authenticationToken =securityUtils.getTokenFromCookies(request.getCookies());
		// Check that the token is inactive in the JwtEntity table
		JwtEntity jwt = jwtRepo.findByAuthorizationTokenAndAuthenticationToken(authorizationToken,authenticationToken);

		if(jwt == null) {
			throw new JwtException("Token Does Not Exist");
		}
		Claims claims;

		if (StringUtils.isNotEmpty(authenticationToken) && authenticationToken.startsWith(SecurityConstants.TOKEN_PREFIX)) {
			claims = Jwts.parser()
					.setSigningKey(SecurityConstants.SECRET.getBytes())
					.parseClaimsJws(authenticationToken.replace(SecurityConstants.TOKEN_PREFIX, ""))
					.getBody();
		}
		
		if (StringUtils.isNotEmpty(authorizationToken) && authorizationToken.startsWith(SecurityConstants.TOKEN_PREFIX)) {
			String userName = null;
			String tenant = null;
			List<GrantedAuthority> authorities = null;
			claims = Jwts.parser()
					.setSigningKey(SecurityConstants.SECRET.getBytes())
					.parseClaimsJws(authorizationToken.replace(SecurityConstants.TOKEN_PREFIX, ""))
					.getBody();
			userName = claims.getSubject();
			tenant = claims.get("tenant",String.class);
			List<String> scopes = claims.get("scopes", List.class);
			authorities = scopes.stream()
					.map(authority -> new SimpleGrantedAuthority(authority))
					.collect(Collectors.toList());


			if ((userName != null) && StringUtils.isNotEmpty(userName)) {
				return new CustomAuthenticationToken(userName,null,tenant, authorities);
			}
		}
		return null;

	}

	private UsernamePasswordAuthenticationToken getAuthentication(HttpServletRequest request) throws JwtException {

		String authorizationToken = request.getHeader(SecurityConstants.HEADER_STRING);
		String authenticationToken =securityUtils.getTokenFromCookies(request.getCookies());

		// Check that the token is inactive in the JwtEntity table
		if(environment.getProperty("fastCode.auth.method").equalsIgnoreCase("ldap")) {
			JwtEntity jwt =  jwtRepo.findByAuthorizationTokenAndAuthenticationToken(authorizationToken,authenticationToken);
			if(jwt == null) {
				throw new JwtException("Token Does Not Exist");
			}
		}
		Claims claims;
		
		if (StringUtils.isNotEmpty(authenticationToken) && authenticationToken.startsWith(SecurityConstants.TOKEN_PREFIX)) {
			claims = Jwts.parser()
					.setSigningKey(SecurityConstants.SECRET.getBytes())
					.parseClaimsJws(authenticationToken.replace(SecurityConstants.TOKEN_PREFIX, ""))
					.getBody();
		}

		if (StringUtils.isNotEmpty(authorizationToken) && authorizationToken.startsWith(SecurityConstants.TOKEN_PREFIX)) {
			String userName = null;
			List<GrantedAuthority> authorities = null;
			if(environment.getProperty("fastCode.auth.method").equalsIgnoreCase("ldap")) {
				claims = Jwts.parser()
						.setSigningKey(SecurityConstants.SECRET.getBytes())
						.parseClaimsJws(authorizationToken.replace(SecurityConstants.TOKEN_PREFIX, ""))
						.getBody();
				userName = claims.getSubject();
				List<String> scopes = claims.get("scopes", List.class);
				authorities = scopes.stream()
						.map(authority -> new SimpleGrantedAuthority(authority))
						.collect(Collectors.toList());

			} 
			else if(environment.getProperty("fastCode.auth.method").equalsIgnoreCase("oidc")) {

				SignedJWT accessToken = null;
				JWTClaimsSet claimSet = null;

				try {

					accessToken = SignedJWT.parse(authorizationToken.replace(SecurityConstants.TOKEN_PREFIX, ""));
					String kid = accessToken.getHeader().getKeyID();
					JWKSet jwks = null;
					jwks = JWKSet.load(new URL(environment.getProperty("spring.security.oauth2.client.provider.oidc.issuer-uri") + "/v1/keys"));

					RSAKey jwk = (RSAKey) jwks.getKeyByKeyId(kid);
					JWSVerifier verifier = new RSASSAVerifier(jwk);

					if (accessToken.verify(verifier)) {
						System.out.println("valid signature");
						claimSet = accessToken.getJWTClaimsSet();
						userName = claimSet.getSubject();
						List<String> aud = null;
						aud = (ArrayList) claimSet.getClaims().get("aud");
						if(!aud.get(0).equals("localhost:5555")) {
							throw new JwtException("Invalid token");
						}

					} else {
						System.out.println("invalid signature");
					}
				} catch (Exception e) {
					e.printStackTrace();
				}

				UserEntity user = _userMgr.findByUserName(userName);
				if (user == null) {
					throw new UsernameNotFoundException(userName);
				}

				List<String> permissions = securityUtils.getAllPermissionsFromUserAndRole(user);
				String[] groupsArray = new String[permissions.size()];
				authorities = AuthorityUtils.createAuthorityList(permissions.toArray(groupsArray));
			}
			if (StringUtils.isNotEmpty(userName)) {
				return new UsernamePasswordAuthenticationToken(userName, null, authorities);
			}
		}
		return null;
	}
}