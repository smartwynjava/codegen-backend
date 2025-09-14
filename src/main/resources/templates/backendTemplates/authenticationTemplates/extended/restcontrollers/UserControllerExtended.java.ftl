package [=ExtendedPackageName].restcontrollers;

import [=PackageName].restcontrollers.UserController;
<#if AuthenticationType == "database">
import [=PackageName].application.authorization.userpermission.IUserpermissionAppService;
import [=PackageName].application.authorization.userrole.IUserroleAppService;
</#if>
import [=PackageName].application.authorization.user.IUserAppService;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
import [=CommonModulePackage].logging.LoggingHelper;
<#if AuthenticationType == "database">
import org.springframework.security.crypto.password.PasswordEncoder;
</#if>
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/user/extended")
public class UserControllerExtended extends UserController {

	public UserControllerExtended(IUserAppService userAppService,<#if AuthenticationType == "database"> PasswordEncoder pEncoder, IUserpermissionAppService userpermissionAppService,
			IUserroleAppService userroleAppService,</#if><#if AuthenticationType != "oidc"> JWTAppService jwtAppService,</#if> LoggingHelper logHelper) {
		super(userAppService,<#if AuthenticationType == "database">pEncoder,userpermissionAppService,userroleAppService,</#if><#if AuthenticationType != "oidc">jwtAppService,</#if>logHelper);
	}
}