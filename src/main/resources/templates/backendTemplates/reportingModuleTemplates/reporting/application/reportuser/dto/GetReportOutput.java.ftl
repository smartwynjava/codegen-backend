package [=PackageName].application.reportuser.dto;

import org.json.simple.JSONObject;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class GetReportOutput {

	private String ctype;
	private String description;
	private Long id;
	private JSONObject query;
	private String reportType;
	private String title;
	private String reportWidth;
	private Long reportuserReportId;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long reportuserUserId;
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] reportuserUser[=key?cap_first]; 
	</#list>
	</#if>

}
