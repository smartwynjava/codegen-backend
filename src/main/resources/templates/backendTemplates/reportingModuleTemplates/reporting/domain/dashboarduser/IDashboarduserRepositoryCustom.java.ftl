package [=PackageName].domain.dashboarduser;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];

public interface IDashboarduserRepositoryCustom {

	Page<[=AuthenticationTable]> getAvailableDashboardusersList(Long dashboardId, String search, Pageable pageable);

	Page<[=AuthenticationTable]> getDashboardusersList(Long dashboardId, String search, Pageable pageable);

}
