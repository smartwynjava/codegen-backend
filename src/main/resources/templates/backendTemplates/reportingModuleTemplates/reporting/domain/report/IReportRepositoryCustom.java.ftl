package [=PackageName].domain.report;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import [=PackageName].application.report.dto.ReportDetailsOutput;

public interface IReportRepositoryCustom {
	
	Page<ReportDetailsOutput> getAllReportsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String search, Pageable pageable) throws org.springframework.expression.ParseException;

<#if IncludeSharing>
	Page<ReportDetailsOutput> getSharedReportsBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>[=value] user[=key?cap_first]<#sep>, </#list></#if>, String search, Pageable pageable) throws org.springframework.expression.ParseException;
</#if>		
}
