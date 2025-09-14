package [=PackageName].application.dashboardversion;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.util.List;
import java.util.Map;
import java.net.MalformedURLException;

import org.springframework.data.domain.Pageable;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=PackageName].domain.dashboardversion.DashboardversionId;
import [=PackageName].domain.dashboardversion.QDashboardversion;
import com.querydsl.core.BooleanBuilder;
import [=PackageName].application.dashboardversion.dto.*;

public interface IDashboardversionAppService {

	CreateDashboardversionOutput create(CreateDashboardversionInput dashboardversion);

    void delete(DashboardversionId id);

    UpdateDashboardversionOutput update(DashboardversionId id, UpdateDashboardversionInput input);

    FindDashboardversionByIdOutput findById(DashboardversionId id);

    List<FindDashboardversionByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;

    Map<String,String> parseReportdashboardJoinColumn(String keysString);
    
    //User
    Get[=AuthenticationTable]Output get[=AuthenticationTable](DashboardversionId dashboardversionid);
}
