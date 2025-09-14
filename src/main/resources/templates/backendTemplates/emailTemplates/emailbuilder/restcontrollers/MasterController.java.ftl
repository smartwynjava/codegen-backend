package [=PackageName].restcontrollers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import [=PackageName].application.emailvariable.IMasterEntityService;
<#if AuthenticationType != "none">
import org.springframework.security.access.prepost.PreAuthorize;
</#if>

@RestController
@RequestMapping("/emailbuilder/master")
public class MasterController {

	@Autowired
	private IMasterEntityService masterEntityService;

    <#if AuthenticationType != "none">
	@PreAuthorize("hasAnyAuthority('MASTERENTITY_READ')")
	</#if>
	@GetMapping("/getMastersByMasterName")
	ResponseEntity<String> getMastersByMasterName(@RequestParam(value="name") String name) throws Exception {
		return new ResponseEntity(masterEntityService.getMastersByMasterName(name), HttpStatus.OK);
	}
}