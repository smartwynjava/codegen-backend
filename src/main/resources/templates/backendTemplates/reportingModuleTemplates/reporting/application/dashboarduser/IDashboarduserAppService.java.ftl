package [=PackageName].application.dashboarduser;

import java.util.List;
import java.util.Map;
import java.net.MalformedURLException;

import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.dashboarduser.DashboarduserId;
import [=PackageName].domain.dashboarduser.QDashboarduser;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import com.querydsl.core.BooleanBuilder;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=PackageName].application.dashboarduser.dto.*;

@Service
public interface IDashboarduserAppService {

	public CreateDashboarduserOutput create(CreateDashboarduserInput dashboarduser);

    public void delete(DashboarduserId dashboarduserId);
    
    public Boolean addDashboardsTo[=AuthenticationTable]([=AuthenticationTable] [=AuthenticationTable?uncap_first], List<Dashboard> dashboardsList);

    public UpdateDashboarduserOutput update(DashboarduserId dashboarduserId, UpdateDashboarduserInput input);

    public FindDashboarduserByIdOutput findById(DashboarduserId dashboarduserId);

    public List<FindDashboarduserByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;

    public GetDashboardOutput getDashboard(DashboarduserId dashboarduserId);
    
    public BooleanBuilder search(SearchCriteria search) throws MalformedURLException;
    
    public void checkProperties(List<String> list) throws MalformedURLException;
    
    public BooleanBuilder searchKeyValuePair(QDashboarduser dashboarduser, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
	public DashboarduserId parseDashboarduserKey(String keysString);
    
}
