package [=PackageName].restcontrollers.core;

import java.util.Date;
import java.util.HashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.Optional;

import javax.persistence.EntityNotFoundException;
import javax.servlet.http.HttpServletRequest;

import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;
<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
</#if>
import [=PackageName].domain.core.authorization.tokenverification.Tokenverification;
import [=PackageName].application.core.authorization.tokenverification.ITokenVerificationAppService;
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable?cap_first]AppService;
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case].dto.*;
import [=PackageName].addons.email.application.mail.IEmailService;
import [=CommonModulePackage].logging.LoggingHelper;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable?cap_first]Repository;
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable?cap_first];
import [=PackageName].security.JWTAppService;

@RestController
@RequestMapping("/password")
@SuppressWarnings({ "rawtypes", "unchecked" })
public class PasswordController {

	@Autowired
	private ITokenVerificationAppService _tokenAppService;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppService")
	private I[=AuthenticationTable?cap_first]AppService _[=AuthenticationTable?uncap_first]AppService;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]Repository")
	private I[=AuthenticationTable?cap_first]Repository _[=AuthenticationTable?uncap_first]Repository;

	@Autowired
	private IEmailService _emailService;

	@Autowired
	private PasswordEncoder pEncoder;
	
	@Autowired
	private JWTAppService _jwtAppService;

	@Autowired
	private LoggingHelper logHelper;

	public static final Pattern VALID_EMAIL_ADDRESS_REGEX = 
			Pattern.compile("[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?", Pattern.CASE_INSENSITIVE);

	public static boolean validate(String emailStr) {
		Matcher matcher = VALID_EMAIL_ADDRESS_REGEX.matcher(emailStr);
		return matcher.find();
	}

	@RequestMapping(value = "/forgot", method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String,String>> processForgotPassword(@RequestBody ForgotPasswordInput passwordInput, HttpServletRequest request) throws InvalidInputException {
		
		if(passwordInput.getEmail() == null || !validate(passwordInput.getEmail()))
		{
			logHelper.getLogger().error("Email is not valid");
			throw new InvalidInputException("Email is not valid");
		}

		<#if AuthenticationFields??>
		<#list AuthenticationFields as authKey,authValue>
        <#if authKey == "EmailAddress">
		Find[=AuthenticationTable]By[=AuthenticationFields.UserName.fieldName?cap_first]Output found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]AppService.findBy[=authValue.fieldName?cap_first](passwordInput.getEmail());
	    if(found[=AuthenticationTable] == null) {
	    	throw new EntityNotFoundException(String.format("There does not exist a [=AuthenticationTable?uncap_first] with a email=%s", passwordInput.getEmail()));
	    }
	    </#if> 
	    </#list>
	    <#else>
	    FindUserByNameOutput foundUser = _userAppService.findByEmailAddress(passwordInput.getEmail());
	     if(foundUser == null) {
	    	throw new EntityNotFoundException(String.format("There does not exist a [=AuthenticationTable?uncap_first] with a email=%s", passwordInput.getEmail()));
	    }
		</#if>

<#--	TokenverificationEntity token= _tokenAppService.findBy[=AuthenticationTable]IdAndType(<#if (AuthenticationType!="none" && !UserInput??)>found[=AuthenticationTable].getId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>found[=AuthenticationTable].get[=key?cap_first](),<#else>found[=AuthenticationTable].get[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>, "password");
		if(token == null) { 
		} -->
		Tokenverification token = _tokenAppService.generateToken("password", <#if (AuthenticationType!="none" && !UserInput??)>found[=AuthenticationTable].getId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>found[=AuthenticationTable].get[=key?cap_first](),<#else>found[=AuthenticationTable].get[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>);
		
        
        String subject = "Password Reset Request";
		String emailText = "To reset your password, click the link below:\n" + passwordInput.getClientUrl()
		+ "/reset-password?token=" + token.getToken();
		_emailService.sendEmail(_emailService.buildEmail(passwordInput.getEmail(), subject, emailText));
		
		String msg = "A password reset link has been sent to " + passwordInput.getEmail();
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity<>(resultMap, HttpStatus.OK);
	}

	@RequestMapping(value = "/reset", method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String,String>> setNewPassword(@RequestBody ResetPasswordInput input) {
	
	    Tokenverification tokenEntity = _tokenAppService.findByTokenAndType(input.getToken(), "password");
	    if(tokenEntity == null) {
	    	throw new EntityNotFoundException("Invalid password reset link.");
	    }
		
		Find[=AuthenticationTable]WithAllFieldsByIdOutput output = _[=AuthenticationTable?uncap_first]AppService.findWithAllFieldsById(<#if (AuthenticationType!="none" && !UserInput??)>tokenEntity.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>tokenEntity.get[=AuthenticationTable][=key?cap_first](),<#else>tokenEntity.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>);
		if(output == null) {
	    	throw new EntityNotFoundException("Invalid password reset link.");
	    }
		
		if(new Date().after(tokenEntity.getExpirationTime()))
		{
			logHelper.getLogger().error("Token has expired, please request a new password reset");
			throw new EntityNotFoundException("Token has expired, please request a new password reset");
		}

       <#if UserInput??>
		output.set<#if AuthenticationFields??>[=AuthenticationFields.Password.fieldName?cap_first]</#if>(pEncoder.encode(input.getPassword()));
		_tokenAppService.deleteToken(tokenEntity);
		_[=AuthenticationTable?uncap_first]AppService.update[=AuthenticationTable]Data(output);
		_jwtAppService.deleteAllUserTokens(output.get<#if AuthenticationFields??>[=AuthenticationFields.UserName.fieldName?cap_first]</#if>()); 
		<#else>
		output.setPassword(pEncoder.encode(input.getPassword()));
		_tokenAppService.deleteToken(tokenEntity);
		_userAppService.updateUserData(output);
		_jwtAppService.deleteAllUserTokens(output.getUserName()); 
		</#if>
	
		String msg = "Password reset successfully !";
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity(resultMap, HttpStatus.OK);
	}

	@RequestMapping(value = "/update", method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String,String>> changePassword(@RequestBody UpdatePasswordInput input) throws InvalidInputException {
		[=AuthenticationTable?cap_first] loggedInUser =  _[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]();
		<#if UserInput??>
		if(!pEncoder.matches(input.getOldPassword(), loggedInUser.get<#if AuthenticationFields??>[=AuthenticationFields.Password.fieldName?cap_first]</#if>()))
		<#else>
		if(!pEncoder.matches(input.getOldPassword(), loggedInUser.getPassword()))
		</#if>
		{
			logHelper.getLogger().error("Invalid Old password");
			throw new InvalidInputException("Invalid Old password");
		}
		<#if UserInput??>
		if(pEncoder.matches(input.getNewPassword(), loggedInUser.get<#if AuthenticationFields??>[=AuthenticationFields.Password.fieldName?cap_first]</#if>()))
		<#else>
		if(pEncoder.matches(input.getNewPassword(), loggedInUser.getPassword()))
		</#if>
		{
			logHelper.getLogger().error("You cannot set prevoius password again");
			throw new InvalidInputException("You cannot set prevoius password again");
		}

        <#if UserInput??>
		loggedInUser.set<#if AuthenticationFields??>[=AuthenticationFields.Password.fieldName?cap_first]</#if>(pEncoder.encode(input.getNewPassword()));
		_[=AuthenticationTable?uncap_first]Repository.save(loggedInUser);
		_jwtAppService.deleteAllUserTokens(loggedInUser.get<#if AuthenticationFields??>[=AuthenticationFields.UserName.fieldName?cap_first]</#if>()); 
        <#else>
        loggedInUser.setPassword(pEncoder.encode(input.getNewPassword()));
		_[=AuthenticationTable?uncap_first]Repository.save(loggedInUser);
		_jwtAppService.deleteAllUserTokens(loggedInUser.getUserName()); 
        </#if>
        String msg = "Password updated successfully !";
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity<>(resultMap, HttpStatus.OK);
	}


}