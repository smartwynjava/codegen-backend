package [=PackageName].application.report;

import java.util.List;
import java.util.Map;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.net.MalformedURLException;

import org.springframework.data.domain.Pageable;
import [=CommonModulePackage].search.SearchCriteria;
import [=PackageName].domain.reportversion.Reportversion;
import [=PackageName].application.report.dto.*;

public interface IReportAppService {

	CreateReportOutput create(CreateReportInput report);

    void delete(Long id, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>);

    UpdateReportOutput update(Long id, UpdateReportInput input);

    FindReportByIdOutput findById(Long id);

    List<FindReportByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;
     
    <#if IncludeSharing>
    List<Get[=AuthenticationTable]Output> get[=AuthenticationTable]sAssociatedWithReport(Long reportId, String search, Pageable pageable);
    
    List<Get[=AuthenticationTable]Output> getAvailable[=AuthenticationTable]s(Long reportId, String search, Pageable pageable);
    
    List<GetRoleOutput> getRolesAssociatedWithReport(Long reportId, String search, Pageable pageable);
    
    List<GetRoleOutput> getAvailableRoles(Long reportId, String search, Pageable pageable);
    
    ReportDetailsOutput updateRecipientSharingStatus (<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId, Boolean status);
    
    ReportDetailsOutput resetReport(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId);
    
    ReportDetailsOutput editReportAccess(Long reportId, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList);
    
    ReportDetailsOutput shareReport(Long reportId, Boolean isAssignedByDashboard, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList);
    
    void createReportuserAndReportVersion(Reportversion ownerReportversion,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Boolean editable, Boolean isAssigByRole, Boolean isAssignedByDashboard);
    
    List<ReportDetailsOutput> getSharedReports(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable);
    
    //[=AuthenticationTable]
    Get[=AuthenticationTable]Output get[=AuthenticationTable](Long reportid);
    
    ReportDetailsOutput changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>Long ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] owner[=key?cap_first]<#sep>,</#list></#if>, Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] newOwner[=key?cap_first]<#sep>,</#list></#if>);
    
    </#if>
    List<ReportDetailsOutput> getReports(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable);

    FindReportByIdOutput findByReportIdAnd[=AuthenticationTable]Id(Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, String version);

    ReportDetailsOutput publishReport(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId);
    
    ReportDetailsOutput refreshReport(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId);
    
    Map<String,String> parseReportdashboardJoinColumn(String keysString);
    
}
