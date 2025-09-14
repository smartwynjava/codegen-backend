package [=PackageName].application.reportversion.dto;

import org.json.simple.JSONObject;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateReportversionOutput {

	private String ctype;
	private String description;
	private JSONObject query;
	private String reportType;
	private String title;
	private String versiono;
	private Boolean isRefreshed;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private String userDescriptiveField;
	private String reportWidth;
	private Long reportId;
	<#if IncludeSharing>
	private Boolean isAssignedByDashboard;
	</#if>

}
