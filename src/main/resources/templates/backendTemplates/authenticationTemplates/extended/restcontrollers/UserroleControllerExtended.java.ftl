package [=ExtendedPackageName].restcontrollers;

import [=PackageName].restcontrollers.[=AuthenticationTable]roleController;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
<#if AuthenticationType != "oidc">
import [=PackageName].security.JWTAppService;
</#if>
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleAppService;
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppService;
import [=CommonModulePackage].logging.LoggingHelper;

@RestController
@RequestMapping("/[=AuthenticationTable?uncap_first]role/extended")
public class [=AuthenticationTable]roleControllerExtended extends [=AuthenticationTable]roleController {
	
	 public [=AuthenticationTable]roleControllerExtended(I[=AuthenticationTable]roleAppService [=AuthenticationTable?uncap_first]roleAppService, I[=AuthenticationTable]AppService [=AuthenticationTable?uncap_first]AppService,
			 <#if AuthenticationType != "oidc">JWTAppService jwtAppService,</#if> LoggingHelper helper) {
		super([=AuthenticationTable?uncap_first]roleAppService,[=AuthenticationTable?uncap_first]AppService,<#if AuthenticationType != "oidc">jwtAppService,</#if>helper);
	}

}

