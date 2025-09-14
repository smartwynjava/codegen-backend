package [=PackageName].application.reportversion;

import java.util.List;
import java.util.Map;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.net.MalformedURLException;

import org.springframework.data.domain.Pageable;

import [=PackageName].application.reportversion.dto.*;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=PackageName].domain.reportversion.QReportversion;
import [=PackageName].domain.reportversion.ReportversionId;
import com.querydsl.core.BooleanBuilder;

public interface IReportversionAppService {
	
	CreateReportversionOutput create(CreateReportversionInput report);

    void delete(ReportversionId id);

    UpdateReportversionOutput update(ReportversionId id, UpdateReportversionInput input);

    FindReportversionByIdOutput findById(ReportversionId id);

    List<FindReportversionByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;
  
    Get[=AuthenticationTable]Output get[=AuthenticationTable](ReportversionId reportid);
    
    List<FindReportversionByIdOutput> findBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>);
  
    Map<String,String> parsedashboardversionreportJoinColumn(String keysString);

}
