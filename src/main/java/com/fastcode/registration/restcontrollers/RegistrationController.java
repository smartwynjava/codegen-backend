package com.fastcode.registration.restcontrollers;

import com.fastcode.application.authorization.tokenverification.ITokenVerificationAppService;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.application.authorization.user.dto.*;
import com.fastcode.application.coder.ICoderService;
import com.fastcode.application.coder.dto.CoderOrganizationCreateOutput;
import com.fastcode.application.registration.IRegistrationAppService;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.OrganizationEntity;
import com.fastcode.domain.model.TokenverificationEntity;
import com.fastcode.domain.organization.IOrganizationManager;

import java.util.Date;
import java.util.HashMap;
import java.util.Optional;
import javax.persistence.EntityExistsException;
import javax.persistence.EntityNotFoundException;

import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/register")
public class RegistrationController {

    @Autowired
    private PasswordEncoder pEncoder;

    @Autowired
    private IRegistrationAppService _registrationAppService;

    @Autowired
    private ITokenVerificationAppService _tokenAppService;

    @Autowired
    private IUserAppService _userAppService;
    
    @Autowired
    private IOrganizationManager _organizationManager;
    
    @Autowired
    private ICoderService coderService;

    @Autowired
    private LoggingHelper logHelper;

    public static final long ACCOUNT_VERIFICATION_TOKEN_EXPIRATION_TIME = 86_400_000;

    @RequestMapping(method = RequestMethod.POST)
    public ResponseEntity<HashMap<String, String>> registerUserAccount(
        @RequestBody CreateUserInput user,
        @RequestParam("clientUrl") final String clientUrl
    ) throws Exception {
    	
//    	if(user.getTenant() == null) {
//    		throw new InvalidInputException("Tenant should not be null");
//    	}
    	
        FindUserByNameOutput foundUser = _userAppService.findByUserName(user.getUserName());

		if (foundUser != null) {
			logHelper.getLogger().error("There already exists a user with a name=%s", user.getUserName());
			throw new EntityExistsException(
					String.format("There already exists a user with a name=%s", user.getUserName()));
		}

        foundUser = _userAppService.findByEmailAddress(user.getEmailAddress());
        if (foundUser != null) {
            logHelper.getLogger().error("There already exists a user with a email=%s", user.getEmailAddress());
            throw new EntityExistsException(
                String.format("There already exists a user with a email=%s", user.getEmailAddress())
            );
        }

//        CoderOrganizationCreateOutput corg = coderService.createOrganization(user.getUserName());
//        coderService.createImage(corg.getId());

        OrganizationEntity org = _registrationAppService.createOrganizationEntity(user.getUserName());
        user.setIsActive(true);
        user.setIsEmailConfirmed(false);
        user.setPassword(pEncoder.encode(user.getPassword()));
        user.setTenant(org.getName());

        _registrationAppService.createDefaultWorkspace(org.getId());
        _registrationAppService.createDefaultCoderWorkspaceConfig(org.getId());
        CreateUserOutput output = _userAppService.create(user, null);
        _registrationAppService.createAndAssignRolesAndPermissions(output, org.getId());
        Optional.ofNullable(output).orElseThrow(() -> new EntityNotFoundException(String.format("No record found")));

        _registrationAppService.sendVerificationEmail(clientUrl, output.getEmailAddress(), output.getId());
        String msg = "fastCode Registration link has been sent to " + user.getEmailAddress();
        HashMap<String,String> resultMap = new HashMap();
        resultMap.put("message", msg);

        return new ResponseEntity(resultMap, HttpStatus.OK);
    }

    @RequestMapping(value = "/verifyEmail", method = RequestMethod.POST)
    public ResponseEntity<HashMap<String, String>> verifyEmail(@RequestParam("token") final String token) {
        TokenverificationEntity tokenEntity = _tokenAppService.findByTokenAndType(token, "registration");

        Optional
            .ofNullable(tokenEntity)
            .orElseThrow(() -> new EntityNotFoundException(String.format("Invalid verification link.")));

        FindUserWithAllFieldsByIdOutput output = _userAppService.findWithAllFieldsById(tokenEntity.getId());
        Optional
            .ofNullable(output)
            .orElseThrow(() -> new EntityNotFoundException(String.format("Invalid verification link.")));

        if (new Date().after(tokenEntity.getExpirationTime())) {
            _tokenAppService.deleteToken(tokenEntity);
//            _userAppService.delete(tokenEntity.getUserId());

            logHelper.getLogger().error("Token has expired, please register again");
            throw new EntityNotFoundException(String.format("Token has expired, please register again"));
        }

        output.setIsEmailConfirmed(true);
        _userAppService.updateUserData(output);
        _tokenAppService.deleteToken(tokenEntity);

        String msg = "User Verified!";
        HashMap<String,String> resultMap = new HashMap();
        resultMap.put("message", msg);
        return new ResponseEntity(resultMap, HttpStatus.OK);
    }

    @RequestMapping(value = "/resendVerificationEmail/{username}", method = RequestMethod.POST)
    public ResponseEntity<HashMap<String, String>> resendVerificationEmail(
        @PathVariable final String username,
        @RequestParam("clientUrl") final String clientUrl
    ) {
        FindUserByNameOutput foundUser = _userAppService.findByUserName(username);

        if (foundUser == null) {
            logHelper.getLogger().error("User does not exist with username=%s", username);
            throw new EntityExistsException(String.format("User does not exist with username=%s", username));
        }

        if (foundUser != null && Boolean.TRUE.equals(foundUser.getIsEmailConfirmed())) {
            logHelper.getLogger().error("User with username=%s is already verified.", username);
            throw new EntityExistsException(String.format("User with username=%s is already verified.", username));
        }

        _registrationAppService.sendVerificationEmail(clientUrl, foundUser.getEmailAddress(), foundUser.getId());

        String msg = "Account verfication link has been resent to " + foundUser.getEmailAddress();

        HashMap<String, String> resultMap = new HashMap<String, String>();
        resultMap.put("message", msg);
        return new ResponseEntity(resultMap, HttpStatus.OK);
    }

}
