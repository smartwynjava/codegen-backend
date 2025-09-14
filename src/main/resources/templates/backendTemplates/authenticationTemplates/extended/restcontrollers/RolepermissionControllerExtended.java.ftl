package [=ExtendedPackageName].restcontrollers;

import [=PackageName].restcontrollers.RolepermissionController;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import [=CommonModulePackage].logging.LoggingHelper;
import [=PackageName].application.authorization.rolepermission.IRolepermissionAppService;

@RestController
@RequestMapping("/rolepermission/extended")
public class RolepermissionControllerExtended extends RolepermissionController {

	public RolepermissionControllerExtended(IRolepermissionAppService rolepermissionAppService, LoggingHelper helper) {
		super(rolepermissionAppService,helper);
	}
      
}

