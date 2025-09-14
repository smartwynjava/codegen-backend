package [=ExtendedPackageName].restcontrollers;

import org.springframework.beans.factory.annotation.Qualifier;
import [=PackageName].application.authorization.rolepermission.IRolepermissionAppService;
<#if (AuthenticationType == "database" || UserOnly)>
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]role.I[=AuthenticationTable]roleAppService;
</#if>
import [=PackageName].application.authorization.role.IRoleAppService;
import [=PackageName].restcontrollers.RoleController;
import [=CommonModulePackage].logging.LoggingHelper;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/role/extended")
public class RoleControllerExtended extends RoleController {

	public RoleControllerExtended(@Qualifier("roleAppService")IRoleAppService appService, LoggingHelper helper,<#if (AuthenticationType == "database" || UserOnly)>I[=AuthenticationTable]roleAppService [=AuthenticationTable?uncap_first]roleAppService,</#if>IRolepermissionAppService rolepermissionAppService) {
		super(appService,helper,<#if (AuthenticationType == "database" || UserOnly)>[=AuthenticationTable?uncap_first]roleAppService,</#if>rolepermissionAppService);
	}
	
	//Add your custom code here
}