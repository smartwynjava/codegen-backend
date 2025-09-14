package [=PackageName].application.reportversion.dto;

import org.hibernate.validator.constraints.Length;
import org.json.simple.JSONObject;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateReportversionInput {

	private String ctype;
	private String description;
	private JSONObject query;
	@Length(max = 255, message = "reportType must be less than 255 characters")
	private String reportType;
	private String title;
	<#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
	private String reportWidth;
	private Long reportId;
	private Boolean isAssignedByDashboard;

}
