package [=PackageName].domain.dashboardversion;

import java.io.Serializable;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

@Getter @Setter
@NoArgsConstructor
public class DashboardversionId implements Serializable {

	private static final long serialVersionUID = 1L;
	
    private Long dashboardId;
    <#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
    private String dashboardVersion;
   
    public DashboardversionId(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first] <#sep>,</#list></#if>, Long dashboardId,  String dashboardVersion) {
		super();
		this.dashboardId = dashboardId;
		<#if (AuthenticationType!="none" && !UserInput??)>
  	    this.userId = userId; 
	    <#elseif AuthenticationType!="none" && UserInput??>
	    <#list PrimaryKeys as key,value>
	    this.user[=key?cap_first] = user[=key?cap_first];
  	    </#list>
	    </#if>
		this.dashboardVersion = dashboardVersion;
	}
    
}
