package [=PackageName].restcontrollers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestMapping;

import [=PackageName].application.emailvariable.IEmailVariableTypeAppService;
import [=PackageName].domain.model.EmailVariableTypeEntity;
<#if AuthenticationType != "none">
import org.springframework.security.access.prepost.PreAuthorize;
</#if>

@RestController
@RequestMapping("/emailbuilder/emailvariabletypes")
public class EmailVariableTypeController {

	@Autowired
	IEmailVariableTypeAppService emailVariableTypeAppService;
	
	<#if AuthenticationType != "none">
	@PreAuthorize("hasAnyAuthority('EMAILVARIABLETYPES_READ')")
	</#if>
	@GetMapping("/variable-types")
	ResponseEntity<EmailVariableTypeEntity> getAll() throws Exception{
		return new ResponseEntity(emailVariableTypeAppService.getAllTypes(), HttpStatus.OK);
	}

}