package [=PackageName].application.report.dto;

import lombok.Getter;
import lombok.Setter;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

@Getter @Setter
public class ShareReportInputByUser {

    <#if (AuthenticationType!="none" && !UserInput??)>
  	private Long id;
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] [=key?uncap_first]; 
	</#list>
	</#if>
	private Boolean editable;
	
}