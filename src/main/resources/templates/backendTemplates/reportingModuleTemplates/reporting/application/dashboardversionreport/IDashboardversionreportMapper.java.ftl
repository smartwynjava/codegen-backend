package [=PackageName].application.dashboardversionreport;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;

import [=PackageName].application.dashboardversionreport.dto.*;
import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.report.Report;
import [=PackageName].domain.dashboardversionreport.Dashboardversionreport;

@Mapper(componentModel = "spring")
public interface IDashboardversionreportMapper {

   Dashboardversionreport createReportdashboardInputToDashboardversionreport(CreateDashboardversionreportInput reportdashboardDto);
   
   @Mappings({ 
   @Mapping(source = "dashboardId", target = "dashboardId"),
   @Mapping(source = "reportId", target = "reportId")                 
   }) 
   CreateDashboardversionreportOutput reportdashboardToCreateReportdashboardOutput(Dashboardversionreport entity);

   Dashboardversionreport updateReportdashboardInputToDashboardversionreport(UpdateDashboardversionreportInput reportdashboardDto);

   @Mappings({ 
   @Mapping(source = "dashboardId", target = "dashboardId"),
   @Mapping(source = "reportId", target = "reportId")                   
   }) 
   UpdateDashboardversionreportOutput reportdashboardToUpdateReportdashboardOutput(Dashboardversionreport entity);


   FindDashboardversionreportByIdOutput reportdashboardToFindReportdashboardByIdOutput(Dashboardversionreport entity);


   @Mappings({
   @Mapping(source = "reportdashboard.dashboardId", target = "reportdashboardDashboardId"),
   @Mapping(source = "reportdashboard.reportId", target = "reportdashboardReportId"),
   })
   GetDashboardversionOutput dashboardversionToGetDashboardversionOutput(Dashboardversion dashboardversion, Dashboardversionreport reportdashboard);

   @Mappings({
   @Mapping(source = "reportdashboard.dashboardId", target = "reportdashboardDashboardId"),
   @Mapping(source = "reportdashboard.reportId", target = "reportdashboardReportId"),
   })
   GetReportOutput reportToGetReportOutput(Report report, Dashboardversionreport reportdashboard);

}
