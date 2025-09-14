package [=PackageName].application.resourceviewer;

import [=EntityPackage].application.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppServiceExtended;
import [=PackageName].application.dashboard.IDashboardAppService;
import [=PackageName].application.dashboard.dto.FindDashboardByIdOutput;
import [=PackageName].application.permalink.dto.*;
import [=PackageName].application.report.IReportAppService;
import [=PackageName].application.report.dto.FindReportByIdOutput;
import [=PackageName].application.resourceviewer.dto.ResourceOutput;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Qualifier;

@Service
@Validated
public class ResourceViewerAppService implements IResourceViewerAppService {

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppServiceExtended")
	private I[=AuthenticationTable]AppServiceExtended _[=AuthenticationTable?uncap_first]AppService;

	@Autowired
	private PasswordEncoder pEncoder;

	@Autowired
	@Qualifier("reportAppService")
	private IReportAppService _reportAppService;

	@Autowired
	@Qualifier("dashboardAppService")
	private IDashboardAppService _dashboardAppService;

	public ResourceOutput getData(FindPermalinkByIdOutput permalink){
		ResourceOutput data = new ResourceOutput();
		data.setResourceInfo(permalink);

		if(permalink.getResource().equals("report")) {
			FindReportByIdOutput report = _reportAppService.findById(permalink.getResourceId());
			if(report == null) {
				return null;
			}
			data.setData(report);
		}
		else if(permalink.getResource().equals("dashboard")) {
			FindDashboardByIdOutput dashboard = _dashboardAppService.findById(permalink.getResourceId());
			if(dashboard == null) {
				return null;
			}
			dashboard.setReportDetails(_dashboardAppService.setReportsList(permalink.getResourceId(),<#if (AuthenticationType!="none" && !UserInput??)>permalink.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>permalink.getUser[=key?cap_first]() <#sep>,</#list></#if>, "published"));
			data.setData(dashboard);
		}
		return data;
	}

	public boolean isAuthorized(FindPermalinkByIdOutput output, String password) {
		if(output.getAuthentication() == "login") {
			if(_[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable]() == null) {
				return false;
			}
		}

		else if (output.getAuthentication() == "password") {
			if(!pEncoder.matches(password, output.getPassword())) {
				return false;
			}
		}

		return true;
	}

}



