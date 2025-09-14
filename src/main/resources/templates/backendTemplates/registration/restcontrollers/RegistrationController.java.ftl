package [=PackageName].addons.registration.restcontrollers;

import java.util.Date;
import java.util.HashMap;
import java.util.Optional;

import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;
import javax.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PathVariable;

<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(ClassName)>
import [=PackageName].domain.core<#if AuthenticationType != "none"  && (ClassName == AuthenticationTable)>.authorization</#if>.[=AuthenticationTable?lower_case].[=IdClass];
</#if>
</#if>
import [=PackageName].application.core.authorization.tokenverification.ITokenVerificationAppService;
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppService;
import [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case].dto.*;
import [=CommonModulePackage].logging.LoggingHelper;
import [=PackageName].domain.core.authorization.tokenverification.Tokenverification;
import [=PackageName].addons.email.application.mail.IEmailService;

@RestController
@RequestMapping("/register")
public class RegistrationController {

	@Autowired
	private PasswordEncoder pEncoder;

	@Autowired 
	private ITokenVerificationAppService _tokenAppService;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppService")
	private I[=AuthenticationTable]AppService _[=AuthenticationTable?lower_case]AppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private IEmailService _emailService;

	public static final long ACCOUNT_VERIFICATION_TOKEN_EXPIRATION_TIME = 86_400_000;

	@RequestMapping(method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String,String>> registerUserAccount(
		@RequestBody Create[=AuthenticationTable]Input [=AuthenticationTable?uncap_first],
		@RequestParam("clientUrl") final String clientUrl) {

		<#if AuthenticationFields??>
		<#list AuthenticationFields as authKey,authValue>
        <#if authKey== "UserName">
		Find[=AuthenticationTable]By[=authValue.fieldName?cap_first]Output found[=AuthenticationTable] = _[=AuthenticationTable?lower_case]AppService.findBy[=authValue.fieldName?cap_first]([=AuthenticationTable?uncap_first].get[=authValue.fieldName?cap_first]());

	        if (found[=AuthenticationTable] != null) {
	            logHelper.getLogger().error("There already exists a [=AuthenticationTable?uncap_first] with a [=authValue.fieldName?cap_first]={}", [=AuthenticationTable?uncap_first].get[=authValue.fieldName?cap_first]());
	            throw new EntityExistsException(
	                    String.format("There already exists a [=AuthenticationTable?uncap_first] with [=authValue.fieldName?cap_first] =%s", [=AuthenticationTable?uncap_first].get[=authValue.fieldName?cap_first]()));
	        }
	    </#if> 
	    </#list>
	    found[=AuthenticationTable] = _[=AuthenticationTable?lower_case]AppService.findBy[=AuthenticationFields.EmailAddress.fieldName?cap_first]([=AuthenticationTable?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]());

	        if (found[=AuthenticationTable] != null) {
	            logHelper.getLogger().error("There already exists a [=AuthenticationTable?uncap_first] with a email = {}", [=AuthenticationTable?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]());
	            throw new EntityExistsException(
	                    String.format("There already exists a [=AuthenticationTable?uncap_first] with email =%s", [=AuthenticationTable?uncap_first].get[=AuthenticationFields.EmailAddress.fieldName?cap_first]()));
	        }
	        
	    [=AuthenticationTable?uncap_first].set[=AuthenticationFields.Password.fieldName?cap_first](pEncoder.encode([=AuthenticationTable?uncap_first].get[=AuthenticationFields.Password.fieldName?cap_first]()));
	    [=AuthenticationTable?uncap_first].set[=AuthenticationFields.IsActive.fieldName?cap_first](true);
	    [=AuthenticationTable?uncap_first].set[=AuthenticationFields.IsEmailConfirmed.fieldName?cap_first](false);
	    
	    <#else>
	    FindUserByNameOutput foundUser = _userAppService.findByUserName(user.getUserName());

		if (foundUser != null) {
			logHelper.getLogger().error("There already exists a user with a name=%s", user.getUserName());
			throw new EntityExistsException(
					String.format("There already exists a user with a name=%s", user.getUserName()));
		}

		foundUser = _userAppService.findByEmailAddress(user.getEmailAddress());
		if (foundUser != null) {
			logHelper.getLogger().error("There already exists a user with a email= {}", user.getEmailAddress());
			throw new EntityExistsException(
					String.format("There already exists a user with a email=%s", user.getEmailAddress()));
		}
	    
	    user.setIsActive(true);
	    user.setIsEmailConfirmed(false);
		user.setPassword(pEncoder.encode(user.getPassword()));
        </#if>

		Create[=AuthenticationTable]Output output =_[=AuthenticationTable?lower_case]AppService.create([=AuthenticationTable?uncap_first]);
		if(output == null) {
			throw new EntityNotFoundException("No record found");
		}
		
		sendVerificationEmail(clientUrl, output.get<#if AuthenticationFields??>[=AuthenticationFields.EmailAddress.fieldName?cap_first]<#else>EmailAddress</#if>(), <#if (AuthenticationType!="none" && !UserInput??)>output.getId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>output.get[=key?cap_first](),<#else>output.get[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		<#if UserInput??>
		String msg = "Account verfication link has been sent to " + [=AuthenticationTable?uncap_first].get<#if AuthenticationFields??>[=AuthenticationFields.EmailAddress.fieldName?cap_first]<#else>EmailAddress</#if>();
		<#else>
		String msg = "Account verfication link has been sent to " + user.getEmailAddress();
        </#if>
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);

		return new ResponseEntity<>(resultMap, HttpStatus.OK);

	}

	@RequestMapping(value = "/verifyEmail", method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String,String>> verifyEmail(@RequestParam("token") final String token) {

		Tokenverification tokenEntity = _tokenAppService.findByTokenAndType(token, "registration");
		if(tokenEntity == null) {
			throw new EntityNotFoundException("Invalid verification link.");
		}
		
		Find[=AuthenticationTable]WithAllFieldsByIdOutput output = _[=AuthenticationTable?lower_case]AppService.findWithAllFieldsById(<#if (AuthenticationType!="none" && !UserInput??)>tokenEntity.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>tokenEntity.get[=AuthenticationTable][=key?cap_first](),<#else>tokenEntity.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
		if(output == null) {
			throw new EntityNotFoundException("Invalid verification link.");
		}
		
		if(new Date().after(tokenEntity.getExpirationTime()))
		{
			_tokenAppService.deleteToken(tokenEntity);
			_[=AuthenticationTable?lower_case]AppService.delete(<#if (AuthenticationType!="none" && !UserInput??)>tokenEntity.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>tokenEntity.get[=AuthenticationTable][=key?cap_first](),<#else>tokenEntity.get[=AuthenticationTable][=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>);
    		
			logHelper.getLogger().error("Token has expired, please register again");
			throw new EntityNotFoundException("Token has expired, please register again");
		}

       <#if UserInput??>
		output.set[=AuthenticationFields.IsEmailConfirmed.fieldName?cap_first](true);
		<#else>
		output.setIsEmailConfirmed(true);
		</#if>
		_[=AuthenticationTable?lower_case]AppService.update[=AuthenticationTable]Data(output);
		_tokenAppService.deleteToken(tokenEntity);

		String msg = "[=AuthenticationTable] Verified!";
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity<>(resultMap, HttpStatus.OK);

	}
	
	@RequestMapping(value = "/resendVerificationEmail/{<#if UserInput??>[=AuthenticationFields.UserName.fieldName?uncap_first]<#else>username</#if>}", method = RequestMethod.POST, consumes = {"application/json"}, produces = {"application/json"})
	public ResponseEntity<HashMap<String, String>> resendVerificationEmail(
		@PathVariable final String <#if UserInput??>[=AuthenticationFields.UserName.fieldName?uncap_first]<#else>username</#if>,
		@RequestParam("clientUrl") final String clientUrl) {
			
			
		<#if AuthenticationFields??>
		<#assign authValue = AuthenticationFields.UserName>
		Find[=AuthenticationTable]By[=authValue.fieldName?cap_first]Output found[=AuthenticationTable] = _[=AuthenticationTable?lower_case]AppService.findBy[=authValue.fieldName?cap_first]([=authValue.fieldName?uncap_first]);

        if (found[=AuthenticationTable] == null) {
            logHelper.getLogger().error("There does not exist a [=AuthenticationTable?uncap_first] with [=authValue.fieldName?cap_first]= '{}'", found[=AuthenticationTable].get[=authValue.fieldName?cap_first]());
            throw new EntityExistsException(
                    String.format("There does not exist a [=AuthenticationTable?uncap_first] with [=authValue.fieldName?cap_first] =%s", found[=AuthenticationTable].get[=authValue.fieldName?cap_first]()));
        }
        
        if (found[=AuthenticationTable] != null && Boolean.TRUE.equals(found[=AuthenticationTable].get[=AuthenticationFields.IsEmailConfirmed.fieldName?cap_first]())) {
			logHelper.getLogger().error("[=AuthenticationTable] with [=authValue.fieldName?cap_first]= '{}' is already verified.", [=authValue.fieldName?uncap_first]);
			throw new EntityExistsException(
				String.format("[=AuthenticationTable] with [=authValue.fieldName?cap_first]=%s is already verified.", [=authValue.fieldName?uncap_first])
			);
		}
	    <#else>
	    FindUserByNameOutput foundUser = _userAppService.findByUserName(username);

		if (foundUser == null) {
			logHelper
				.getLogger()
				.error("User does not exist with username='{}'", username);
			throw new EntityExistsException(
				String.format("User does not exist with username=%s", username)
			);
		}

		if (foundUser != null && Boolean.TRUE.equals(foundUser.getIsEmailConfirmed())) {
			logHelper
			.getLogger()
			.error("User with username= '{}' is already verified.", username);
			throw new EntityExistsException(
				String.format("User with username=%s is already verified.", username)
			);
		}
        </#if>

		sendVerificationEmail(clientUrl, found[=AuthenticationTable].get<#if UserInput?? && AuthenticationFields??>[=AuthenticationFields.EmailAddress.fieldName?cap_first]<#else>EmailAddress</#if>(), <#if (AuthenticationType!="none" && !UserInput??)>found[=AuthenticationTable].getId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>found[=AuthenticationTable].get[=key?cap_first](),<#else>found[=AuthenticationTable].get[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(AuthenticationTable)>)</#if></#if>);
		
		String msg = "Account verfication link has been resent to " + found[=AuthenticationTable].get<#if UserInput?? && AuthenticationFields??>[=AuthenticationFields.EmailAddress.fieldName?cap_first]<#else>EmailAddress</#if>();

		HashMap<String, String> resultMap = new HashMap<String, String>();
		resultMap.put("message", msg);
		return new ResponseEntity<>(resultMap, HttpStatus.OK);
	}
	
	private void sendVerificationEmail(String clientUrl, String emailAddress, <#if UserInput??><#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(ClassName)>[=IdClass]<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list></#if> [=IdClass?uncap_first]<#else>Long userId</#if>) {
		
		Tokenverification tokenEntity = _tokenAppService.generateToken(
				"registration",
				<#if UserInput??>[=IdClass?uncap_first]<#else>userId</#if>
			);

		String subject = "Account Verfication";
		String emailText = "To verify your account, click the link below:\n" +
			clientUrl + "/verify-email?token=" + tokenEntity.getToken();
				
		_emailService.sendEmail(_emailService.buildEmail(emailAddress, subject, emailText));
	}

}
