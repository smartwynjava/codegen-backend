package [=PackageName].application.dashboardversionreport;

import java.util.List;
import java.util.Map;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.net.MalformedURLException;

import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.dashboardversionreport.DashboardversionreportId;
import [=PackageName].domain.dashboardversionreport.QDashboardversionreport;
import [=PackageName].domain.report.Report;
import com.querydsl.core.BooleanBuilder;

import org.springframework.data.domain.Pageable;

import [=PackageName].application.dashboard.dto.CreateDashboardOutput;
import [=PackageName].application.dashboardversionreport.dto.*;
import [=PackageName].application.report.dto.CreateReportOutput;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;

public interface IDashboardversionreportAppService {

	CreateDashboardversionreportOutput create(CreateDashboardversionreportInput reportdashboard);

    void delete(DashboardversionreportId reportdashboardId);
    
    Boolean addReportsToDashboard(Dashboard dashboard, List<Report> reportsList);

    UpdateDashboardversionreportOutput update(DashboardversionreportId reportdashboardId, UpdateDashboardversionreportInput input);

    FindDashboardversionreportByIdOutput findById(DashboardversionreportId reportdashboardId);
    
    Boolean addReportsToDashboardRunningversion(CreateDashboardOutput dashboard, List<CreateReportOutput> reportsList);

    Boolean addReportsToDashboardPublishedversion(CreateDashboardOutput dashboard, List<CreateReportOutput> reportsList);
    
    List<FindDashboardversionreportByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;

	DashboardversionreportId parseReportdashboardKey(String keysString);
    
    //Dashboard
    GetDashboardversionOutput getDashboard(DashboardversionreportId reportdashboardId);
    
    //Report
    GetReportOutput getReport(DashboardversionreportId reportdashboardId);
}
