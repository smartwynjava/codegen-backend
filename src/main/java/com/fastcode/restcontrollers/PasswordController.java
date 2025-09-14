package com.fastcode.restcontrollers;

import java.util.Date;
import java.util.HashMap;
import java.util.Optional;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import javax.persistence.EntityNotFoundException;
import javax.servlet.http.HttpServletRequest;

import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.fastcode.application.authorization.tokenverification.ITokenVerificationAppService;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.FindUserByNameOutput;
import com.fastcode.application.authorization.user.dto.FindUserWithAllFieldsByIdOutput;
import com.fastcode.application.authorization.user.dto.ResetPasswordInput;
import com.fastcode.application.authorization.user.dto.UpdatePasswordInput;
import com.fastcode.application.email.IEmailAppService;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.authorization.user.IUserManager;
import com.fastcode.domain.model.TokenverificationEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.security.JWTAppService;

@RestController
@RequestMapping("/password")
@SuppressWarnings({ "rawtypes", "unchecked" })
public class PasswordController {

	@Autowired
	private IUserAppService _userAppService;
	
	@Autowired
	private ITokenVerificationAppService _tokenAppService;

	@Autowired
	private IUserManager _userManager;

	@Autowired
	private IEmailAppService _emailService;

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

	@RequestMapping(value = "/forgot", method = RequestMethod.POST)
	public ResponseEntity<HashMap<String,String>> processForgotPassword(@RequestParam("email") final String email,@RequestParam("clientUrl") final String clientUrl, HttpServletRequest request) throws InvalidInputException {
		
		if(email == null || !validate(email))
		{
			logHelper.getLogger().error("Email is not valid");
			throw new InvalidInputException("Email is not valid");
		}

		FindUserByNameOutput foundUser = _userAppService.findByEmailAddress(email);
	
		Optional.ofNullable(foundUser).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a user with a email=%s", email)));
		
//		String appUrl = request.getScheme() + "://" + request.getServerName();
//		System.out.println("App url " + appUrl);
		
//		TokenverificationEntity existingToken = _tokenAppService.findByUserIdAndType(foundUser.getId(), "password");
//		if(existingToken != null)
//		{
//			_emailService.sendEmail(_emailService.buildEmail(email, clientUrl, existingToken.getToken()));
//		}
//		else {
			TokenverificationEntity tokenEntity = _tokenAppService.generateToken("password", foundUser.getId());
			_emailService.sendEmail(_emailService.buildEmail(email, clientUrl, tokenEntity.getToken()));
//		}
		
		String msg = "A password reset link has been sent to " + email;
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity(resultMap, HttpStatus.OK);
	}

	@RequestMapping(value = "/reset", method = RequestMethod.POST)
	public ResponseEntity<HashMap<String,String>> setNewPassword(@RequestBody ResetPasswordInput input) {
		
		TokenverificationEntity tokenEntity = _tokenAppService.findByTokenAndType(input.getToken(), "password");
		Optional.ofNullable(tokenEntity).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid password reset link.")));
		
		FindUserWithAllFieldsByIdOutput output = _userAppService.findWithAllFieldsById(tokenEntity.getId());
		Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("Invalid password reset link.")));
		
		if(new Date().after(tokenEntity.getExpirationTime()))
		{
			logHelper.getLogger().error("Token has expired, please request a new password reset");
			throw new EntityNotFoundException(
					String.format("Token has expired, please request a new password reset"));
		}

		output.setPassword(pEncoder.encode(input.getPassword()));
		_tokenAppService.deleteToken(tokenEntity);
	//	tokenEntity.setToken(null);
		
		_userAppService.updateUserData(output);
		_jwtAppService.deleteAllUserTokens(output.getUserName(),output.getTenantId());
		
		String msg = "Password reset successfully !";
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity(resultMap, HttpStatus.OK);

	}

	@RequestMapping(value = "/update", method = RequestMethod.POST)
	public ResponseEntity<HashMap<String,String>> changePassword(@RequestBody UpdatePasswordInput input) throws InvalidInputException {
		UserEntity loggedInUser =  _userAppService.getUser();
		if(!pEncoder.matches(input.getOldPassword(), loggedInUser.getPassword()))
		{
			logHelper.getLogger().error("Invalid Old password");
			throw new InvalidInputException(
					String.format("Invalid Old password"));
		}
		
		if(pEncoder.matches(input.getNewPassword(), loggedInUser.getPassword()))
		{
			logHelper.getLogger().error("You cannot set prevoius password again");
			throw new InvalidInputException(
					String.format("You cannot set prevoius password again"));
		}

		loggedInUser.setPassword(pEncoder.encode(input.getNewPassword()));
		_userManager.update(loggedInUser);
		_jwtAppService.deleteAllUserTokens(loggedInUser.getUserName(), loggedInUser.getOrganization().getId()); 

		String msg = "Password updated successfully !";
		HashMap resultMap = new HashMap<String,String>();
		resultMap.put("message", msg);
		return new ResponseEntity(resultMap, HttpStatus.OK);
	}

}
