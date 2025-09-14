package [=PackageName].restcontrollers;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import [=PackageName].application.emailtemplate.EmailTemplateAppService;
import [=PackageName].application.emailvariable.EmailCategoryService;
import [=PackageName].application.emailvariable.IEmailVariableTypeAppService;
import [=PackageName].domain.model.EmailVariableTypeEntity;

<#if AuthenticationType != "none">
import org.springframework.security.access.prepost.PreAuthorize;
</#if>

@RestController
@RequestMapping(value = "/emailbuilder")
public class EmailCategoryController {

	@Autowired
	private EmailCategoryService emailCategoryService;

    <#if AuthenticationType != "none">
	@PreAuthorize("hasAnyAuthority('EMAILCATEGORIES_READ')")
	</#if>
	@GetMapping("/email/categories")
	ResponseEntity<String> getAll() throws Exception {
		return new ResponseEntity(emailCategoryService.getAllCategories(), HttpStatus.OK);
	}

}