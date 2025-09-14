package [=PackageName].application.dashboardrole;

import java.util.List;
import java.util.Map;
import java.net.MalformedURLException;

import [=PackageName].domain.dashboard.Dashboard;
import [=PackageName].domain.dashboardrole.DashboardroleId;
import [=PackageName].domain.dashboardrole.QDashboardrole;
import [=EntityPackage].domain.core.authorization.role.Role;
import com.querydsl.core.BooleanBuilder;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=PackageName].application.dashboardrole.dto.*;

@Service
public interface IDashboardroleAppService {

	public CreateDashboardroleOutput create(CreateDashboardroleInput dashboardrole);
	
	public Boolean addDashboardsToRole(Role role, List<Dashboard> dashboardsList);
	
    public void delete(DashboardroleId dashboardroleId);

    public UpdateDashboardroleOutput update(DashboardroleId dashboardroleId, UpdateDashboardroleInput input);

    public FindDashboardroleByIdOutput findById(DashboardroleId dashboardroleId);

    public List<FindDashboardroleByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;

    public BooleanBuilder search(SearchCriteria search) throws MalformedURLException;
    
    public void checkProperties(List<String> list) throws MalformedURLException;
    
    public BooleanBuilder searchKeyValuePair(QDashboardrole dashboardrole, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
	public DashboardroleId parseDashboardroleKey(String keysString);
    
    //Dashboard
    public GetDashboardOutput getDashboard(DashboardroleId dashboardroleId);
}
