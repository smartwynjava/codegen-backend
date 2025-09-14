package [=PackageName].application.dashboard;

import java.util.List;
import java.util.Map;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import org.springframework.data.domain.Pageable;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
<#if IncludeSharing>
import [=PackageName].domain.dashboarduser.Dashboarduser;
import [=PackageName].application.report.dto.ShareReportInputByRole;
import [=PackageName].application.report.dto.ShareReportInputByUser;
</#if>
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.dashboard.QDashboard;
import com.querydsl.core.BooleanBuilder;
import [=PackageName].application.dashboard.dto.*;
import [=PackageName].application.report.dto.FindReportByIdOutput;
import java.net.MalformedURLException;

public interface IDashboardAppService {

	CreateDashboardOutput create(CreateDashboardInput dashboard);

    void delete(Long id, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>);
    
    void deleteReportFromDashboard(Long dashboardId, Long reportId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>);

    UpdateDashboardOutput update(Long id, UpdateDashboardInput input);

    FindDashboardByIdOutput findById(Long id);

    List<FindDashboardByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;

    List<FindReportByIdOutput> setReportsList(Long dashboardId,<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, String version);
    
    FindDashboardByIdOutput findByDashboardIdAnd[=AuthenticationTable]Id(Long dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, String version);
    <#if IncludeSharing>
    
    List<Get[=AuthenticationTable]Output> get[=AuthenticationTable]sAssociatedWithDashboard(Long dashboardId, String search, Pageable pageable);
    
    List<Get[=AuthenticationTable]Output> getAvailable[=AuthenticationTable]s(Long dashboardId, String search, Pageable pageable);
    
    List<GetRoleOutput> getRolesAssociatedWithDashboard(Long dashboardId, String search, Pageable pageable);
    
    List<GetRoleOutput> getAvailableRoles(Long dashboardId, String search, Pageable pageable);
    
    Get[=AuthenticationTable]Output get[=AuthenticationTable](Long dashboardid);
    
    DashboardDetailsOutput shareDashboard(Long dashboardId, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList);

    DashboardDetailsOutput editDashboardAccess(Long dashboardId, List<ShareReportInputByUser> usersList, List<ShareReportInputByRole> rolesList);
    
    void createDashboarduserAndDashboardVersion(Dashboardversion ownerReportversion, <#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Boolean editable, Boolean isAssigByRole);
    
    void shareDashboardWith[=AuthenticationTable](Dashboarduser dashboarduser, Dashboardversion ownerPublishedVersion, Boolean editable);
    
    List<DashboardDetailsOutput> getSharedDashboards(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable) throws MalformedURLException;
    
    DashboardDetailsOutput updateRecipientSharingStatus (<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId, Boolean status);
    
    FindDashboardByIdOutput resetDashboard(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId);
    
    DashboardDetailsOutput changeOwner(<#if (AuthenticationType!="none" && !UserInput??)>Long ownerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] owner[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId, <#if (AuthenticationType!="none" && !UserInput??)>Long newOwnerId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] newOwner[=key?cap_first]<#sep>,</#list></#if>);
    
    </#if>
    
    List<DashboardDetailsOutput> getDashboards(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>,String search, Pageable pageable) throws MalformedURLException;
    
    List<DashboardDetailsOutput> getAvailableDashboards(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long reportId, String search, Pageable pageable) throws MalformedURLException;
    
    FindDashboardByIdOutput publishDashboard(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId);
    
    FindDashboardByIdOutput refreshDashboard(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>, Long dashboardId);
    
    FindDashboardByIdOutput addNewReportsToNewDashboard(AddNewReportToNewDashboardInput input);
    
    FindDashboardByIdOutput addNewReportsToExistingDashboard(AddNewReportToExistingDashboardInput input);
    
    FindDashboardByIdOutput addExistingReportsToNewDashboard(AddExistingReportToNewDashboardInput input);
    
    FindDashboardByIdOutput addExistingReportsToExistingDashboard(AddExistingReportToExistingDashboardInput input);
  
    Map<String,String> parseReportdashboardJoinColumn(String keysString);
    
}
