package [=PackageName].domain.reportversion;

import java.io.Serializable;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

@Getter @Setter
@NoArgsConstructor
public class ReportversionId implements Serializable {

	private static final long serialVersionUID = 1L;
    <#if (AuthenticationType!="none" && !UserInput??)>
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	private [=value] user[=key?cap_first]; 
	</#list>
	</#if>
    private Long reportId;
    private String reportVersion;
    
    public ReportversionId(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first] <#sep>,</#list></#if>, Long reportId, String reportVersion) {
		super();
		<#if (AuthenticationType!="none" && !UserInput??)>
  	    this.userId = userId; 
	    <#elseif AuthenticationType!="none" && UserInput??>
	    <#list PrimaryKeys as key,value>
	    this.user[=key?cap_first] = user[=key?cap_first];
  	    </#list>
	    </#if>
		this.reportId = reportId;
		this.reportVersion = reportVersion;
	}
    
}
