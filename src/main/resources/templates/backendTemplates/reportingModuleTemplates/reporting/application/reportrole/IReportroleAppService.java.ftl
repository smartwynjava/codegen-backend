package [=PackageName].application.reportrole;

import java.util.List;
import java.util.Map;
import java.net.MalformedURLException;

import [=PackageName].domain.reportrole.QReportrole;
import [=PackageName].domain.report.Report;
import [=PackageName].domain.reportrole.ReportroleId;
import [=EntityPackage].domain.core.authorization.role.Role;
import com.querydsl.core.BooleanBuilder;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=PackageName].application.reportrole.dto.*;

@Service
public interface IReportroleAppService {

	public CreateReportroleOutput create(CreateReportroleInput reportrole);

    public void delete(ReportroleId reportroleId);
    
    public Boolean addReportsToRole(Role role, List<Report> reportsList);

    public UpdateReportroleOutput update(ReportroleId reportroleId, UpdateReportroleInput input);

    public FindReportroleByIdOutput findById(ReportroleId reportroleId);

    public List<FindReportroleByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;
    
    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QReportrole reportrole, Map<String,SearchFields> map,Map<String,String> joinColumns);

	public ReportroleId parseReportroleKey(String keysString);
    
    //Report
    public GetReportOutput getReport(ReportroleId reportroleId);
}
