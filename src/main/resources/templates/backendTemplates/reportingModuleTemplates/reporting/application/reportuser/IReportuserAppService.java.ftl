package [=PackageName].application.reportuser;

import java.util.List;
import java.util.Map;
import java.net.MalformedURLException;

import [=PackageName].domain.reportuser.QReportuser;
import [=PackageName].domain.report.Report;
import [=PackageName].domain.reportuser.ReportuserId;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import com.querydsl.core.BooleanBuilder;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=PackageName].application.reportuser.dto.*;

@Service
public interface IReportuserAppService {

	public CreateReportuserOutput create(CreateReportuserInput reportuser);
	
	public Boolean addReportsTo[=AuthenticationTable]([=AuthenticationTable] [=AuthenticationTable?uncap_first], List<Report> reportsList);

    public void delete(ReportuserId reportuserId);

    public UpdateReportuserOutput update(ReportuserId reportuserId, UpdateReportuserInput input);

    public FindReportuserByIdOutput findById(ReportuserId reportuserId);

    public List<FindReportuserByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;

    public GetReportOutput getReport(ReportuserId reportuserId);
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QReportuser reportuser, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public ReportuserId parseReportuserKey(String keysString);
}
