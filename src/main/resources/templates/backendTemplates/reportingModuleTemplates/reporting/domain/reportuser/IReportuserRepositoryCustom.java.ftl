package [=PackageName].domain.reportuser;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];


public interface IReportuserRepositoryCustom {

	Page<[=AuthenticationTable]> getAvailableReportusersList(Long reportId, String search, Pageable pageable);
	
	Page<[=AuthenticationTable]> getReportusersList(Long reportId, String search, Pageable pageable);
	
}
