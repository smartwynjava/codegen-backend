package [=ExtendedPackageName].restcontrollers;

import org.springframework.beans.factory.annotation.Qualifier;
import [=PackageName].application.authorization.permission.IPermissionAppService;
import [=PackageName].application.authorization.rolepermission.IRolepermissionAppService;
<#if (AuthenticationType == "database" || UserOnly)>
import [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.I[=AuthenticationTable]permissionAppService;
</#if>
import [=PackageName].restcontrollers.PermissionController;
import [=CommonModulePackage].logging.LoggingHelper;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/permission/extended")
public class PermissionControllerExtended extends PermissionController {

	public PermissionControllerExtended(@Qualifier("permissionAppService")IPermissionAppService appService,LoggingHelper helper,<#if (AuthenticationType == "database" || UserOnly)>I[=AuthenticationTable]permissionAppService [=AuthenticationTable?uncap_first]permissionAppService,</#if>IRolepermissionAppService rolepermissionAppService) {
		super(appService,helper,<#if (AuthenticationType == "database" || UserOnly)>[=AuthenticationTable?uncap_first]permissionAppService,</#if>rolepermissionAppService);
	}

	
}