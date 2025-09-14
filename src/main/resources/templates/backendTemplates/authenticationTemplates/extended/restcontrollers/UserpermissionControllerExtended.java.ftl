package [=ExtendedPackageName].restcontrollers;

import [=PackageName].restcontrollers.[=AuthenticationTable]permissionController;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppService;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.I[=AuthenticationTable]permissionAppService;
import [=CommonModulePackage].logging.LoggingHelper;

@RestController
@RequestMapping("/[=AuthenticationTable?uncap_first]permission/extended")
public class [=AuthenticationTable]permissionControllerExtended extends [=AuthenticationTable]permissionController {
	
	public [=AuthenticationTable]permissionControllerExtended(I[=AuthenticationTable]permissionAppService [=AuthenticationTable?uncap_first]permissionAppService, I[=AuthenticationTable]AppService [=AuthenticationTable?uncap_first]AppService,
			<#if AuthenticationType != "oidc">JWTAppService jwtAppService,</#if> LoggingHelper helper) {
	
		super([=AuthenticationTable?uncap_first]permissionAppService,[=AuthenticationTable?uncap_first]AppService,<#if AuthenticationType != "oidc">jwtAppService,</#if>helper);
	}
  
}

