package [=PackageName].application.reportversion;

import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.net.MalformedURLException;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.annotation.Validated;

import [=PackageName].application.reportversion.IReportversionAppService;
import [=PackageName].application.reportversion.IReportversionMapper;
import [=PackageName].application.reportversion.dto.CreateReportversionInput;
import [=PackageName].application.reportversion.dto.CreateReportversionOutput;
import [=PackageName].application.reportversion.dto.FindReportversionByIdOutput;
import [=PackageName].application.reportversion.dto.Get[=AuthenticationTable]Output;
import [=PackageName].application.reportversion.dto.UpdateReportversionInput;
import [=PackageName].application.reportversion.dto.UpdateReportversionOutput;
import [=CommonModulePackage].logging.LoggingHelper;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import [=EntityPackage].domain.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]RepositoryExtended;
import [=PackageName].domain.reportversion.QReportversion;
import [=PackageName].domain.report.Report;
import [=PackageName].domain.reportversion.Reportversion;
import [=PackageName].domain.reportversion.ReportversionId;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import [=PackageName].domain.report.IReportRepository;
import [=PackageName].domain.reportversion.IReportversionRepository;
<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable]Id;
</#if>
import com.querydsl.core.BooleanBuilder;
import javax.persistence.EntityNotFoundException;

@Service("reportversionAppService")
public class ReportversionAppService implements IReportversionAppService {

	static final int case1=1;
	static final int case2=2;
	static final int case3=3;

	@Autowired
	@Qualifier("reportversionRepository")
	protected IReportversionRepository _reportversionRepository;

	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]RepositoryExtended")
	protected I[=AuthenticationTable]RepositoryExtended _[=AuthenticationTable?uncap_first]Repository;

	@Autowired
	@Qualifier("reportRepository")
	protected IReportRepository _reportRepository;

	@Autowired
	@Qualifier("IReportversionMapperImpl")
	protected IReportversionMapper mapper;

	@Autowired
	protected LoggingHelper logHelper;

	@Transactional(propagation = Propagation.REQUIRED)
	public CreateReportversionOutput create(CreateReportversionInput input) {

		Reportversion reportversion = mapper.createReportversionInputToReportversion(input);
		if(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first]()!=null && <#else>input.getUser[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
			found[=AuthenticationTable].addReportversions(reportversion);
			<#-- reportversion.set[=AuthenticationTable](found[=AuthenticationTable]); -->
		}

		if(input.getReportId()!=null) {
			Report foundReport = _reportRepository.findById(input.getReportId()).orElseThrow(() -> new EntityNotFoundException("Report not found"));
			foundReport.addReportversion(reportversion);
			<#--reportversion.setReport(foundReport);-->
		}

		reportversion.setReportVersion("running");
		reportversion.setIsRefreshed(true);
		Reportversion createdRunningReportversion = _reportversionRepository.save(reportversion);

		reportversion = mapper.createReportversionInputToReportversion(input);
		reportversion.setReportVersion("published");
		
		Reportversion createdPublishedReportversion = _reportversionRepository.save(reportversion);

		return mapper.reportversionToCreateReportversionOutput(createdRunningReportversion);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public UpdateReportversionOutput update(ReportversionId reportversionId, UpdateReportversionInput input) {

		Reportversion reportversion = mapper.updateReportversionInputToReportversion(input);

		if(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()!=null<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first]()!=null && <#else>input.getUser[=key?cap_first]()!=null</#if></#list></#if>)
	  	{
			[=AuthenticationTable] found[=AuthenticationTable] = _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>input.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>input.getUser[=key?cap_first](),<#else>input.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
			found[=AuthenticationTable].addReportversions(reportversion);
			<#-- reportversion.set[=AuthenticationTable](found[=AuthenticationTable]); -->
		}

		if(input.getReportId()!=null) {
			Report foundReport = _reportRepository.findById(input.getReportId()).orElseThrow(() -> new EntityNotFoundException("Report not found"));
			foundReport.addReportversion(reportversion);
			<#-- reportversion.setReport(foundReport); -->
		}

		reportversion.setReportVersion(reportversionId.getReportVersion());
		Reportversion updatedReportversion = _reportversionRepository.save(reportversion);

		return mapper.reportversionToUpdateReportversionOutput(updatedReportversion);
	}

	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(ReportversionId reportversionId) {

		Reportversion existing = _reportversionRepository.findById(reportversionId).orElseThrow(() -> new EntityNotFoundException("Report version not found")); 
		
		Report report = _reportRepository.findById(reportversionId.getReportId()).orElseThrow(() -> new EntityNotFoundException("Report not found"));
		report.removeReportversion(existing);
		
		[=AuthenticationTable] [=AuthenticationTable?uncap_first]= _[=AuthenticationTable?uncap_first]Repository.findById(<#if (AuthenticationType!="none" && !UserInput??)>reportversionId.getUserId()<#elseif AuthenticationType!="none" && UserInput??><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>new [=AuthenticationTable]Id(</#if></#if><#list PrimaryKeys as key,value><#if key_has_next>reportversionId.getUser[=key?cap_first](),<#else>reportversionId.getUser[=key?cap_first]()</#if></#list></#if><#if CompositeKeyClasses??><#if CompositeKeyClasses?seq_contains(ClassName)>)</#if></#if>).orElseThrow(() -> new EntityNotFoundException("[=AuthenticationTable] not found"));
		[=AuthenticationTable?uncap_first].removeReportversions(existing);
		
		_reportversionRepository.delete(existing);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindReportversionByIdOutput findById(ReportversionId reportversionId) {

		Reportversion foundReportversion = _reportversionRepository.findById(reportversionId).orElse(null);
		if (foundReportversion == null)  
			return null ; 

		FindReportversionByIdOutput output=mapper.reportversionToFindReportversionByIdOutput(foundReportversion); 
		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public Get[=AuthenticationTable]Output get[=AuthenticationTable](ReportversionId reportversionId) {

		Reportversion foundReportversion = _reportversionRepository.findById(reportversionId).orElse(null);
		if (foundReportversion == null) {
			logHelper.getLogger().error("There does not exist a reportversion wth a id='{}'", reportversionId);
			return null;
		}
		[=AuthenticationTable] re = foundReportversion.get[=AuthenticationTable]();
		return mapper.[=AuthenticationTable?uncap_first]ToGet[=AuthenticationTable]Output(re, foundReportversion);
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindReportversionByIdOutput> findBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>Long userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value> [=value] user[=key?cap_first]<#sep>,</#list></#if>) {

		List<Reportversion> reportList = _reportversionRepository.findBy[=AuthenticationTable]Id(<#if (AuthenticationType!="none" && !UserInput??)>userId<#elseif AuthenticationType!="none" && UserInput??><#list PrimaryKeys as key,value>user[=key?cap_first]<#sep>,</#list></#if>);
		if (reportList == null)  
			return null ; 

		Iterator<Reportversion> reportIterator = reportList.iterator(); 
		List<FindReportversionByIdOutput> output = new ArrayList<>();

		while (reportIterator.hasNext()) {
			output.add(mapper.reportversionToFindReportversionByIdOutput(reportIterator.next()));
		}

		return output;
	}

	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindReportversionByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Reportversion> foundReportversion = _reportversionRepository.findAll(search(search), pageable);
		List<Reportversion> reportList = foundReportversion.getContent();
		Iterator<Reportversion> reportIterator = reportList.iterator(); 
		List<FindReportversionByIdOutput> output = new ArrayList<>();

		while (reportIterator.hasNext()) {
			output.add(mapper.reportversionToFindReportversionByIdOutput(reportIterator.next()));
		}
		return output;
	}

	protected BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QReportversion reportversion= QReportversion.reportversion;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(reportversion, map,search.getJoinColumns());
		}
		return null;
	}

	protected void checkProperties(List<String> list) throws MalformedURLException  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
					<#if (AuthenticationType!="none" && !UserInput??)>
				list.get(i).replace("%20","").trim().equals("userId") ||
				list.get(i).replace("%20","").trim().equals("user") ||
			<#elseif AuthenticationType!="none" && UserInput??>
				list.get(i).replace("%20","").trim().equals("[=AuthenticationTable?uncap_first]") ||
			<#list PrimaryKeys as key,value>
				list.get(i).replace("%20","").trim().equals("user[=key?cap_first]") ||
			</#list>
			</#if>
				list.get(i).replace("%20","").trim().equals("ctype") ||
				list.get(i).replace("%20","").trim().equals("description") ||
				list.get(i).replace("%20","").trim().equals("id") ||
				list.get(i).replace("%20","").trim().equals("query") ||
				list.get(i).replace("%20","").trim().equals("reportType") ||
				list.get(i).replace("%20","").trim().equals("reportdashboard") ||
				list.get(i).replace("%20","").trim().equals("title") 
				)) 
			{
				throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}

	protected BooleanBuilder searchKeyValuePair(QReportversion reportversion, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();

		Iterator<Map.Entry<String, SearchFields>> iterator = map.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, SearchFields> details = iterator.next();

			if(details.getKey().replace("%20","").trim().equals("ctype")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(reportversion.ctype.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(reportversion.ctype.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(reportversion.ctype.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("description")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(reportversion.description.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(reportversion.description.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(reportversion.description.ne(details.getValue().getSearchValue()));
			}

			if(details.getKey().replace("%20","").trim().equals("reportType")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(reportversion.reportType.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(reportversion.reportType.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(reportversion.reportType.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("title")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(reportversion.title.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(reportversion.title.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(reportversion.title.ne(details.getValue().getSearchValue()));
			}
		}
		
		<#if (AuthenticationType!="none" && !UserInput??)>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
			if(joinCol != null && joinCol.getKey().equals("userId")) {
				builder.and(reportversion.user.id.eq(Long.parseLong(joinCol.getValue())));
			}
		}
		<#elseif AuthenticationType!="none" && UserInput??>
		for (Map.Entry<String, String> joinCol : joinColumns.entrySet()) {
		<#list PrimaryKeys as key,value>
		<#if value == "String">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(joinCol.getValue()));
		}
		<#elseif value == "Long" ||value == "Double" || value == "Float" || value == "Boolean" || value == "Short">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq([=value].parse[=value](joinCol.getValue())));
		}
		<#elseif value == "Integer">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(Integer.parseInt(joinCol.getValue())));
		}
		<#elseif value == "Date">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToDate(joinCol.getValue())));
		}
		<#elseif value == "java.sql.Time">
		if(joinCol != null && joinCol.getKey().equals("user[=key?cap_first]")) {
		    builder.and(reportversion.[=AuthenticationTable?uncap_first].[=key?uncap_first].eq(SearchUtils.stringToTime(joinCol.getValue())));
		}
		</#if>
		</#list>
		}
		</#if>
		return builder;
	}


	public Map<String,String> parsedashboardversionreportJoinColumn(String keysString) {

		Map<String,String> joinColumnMap = new HashMap<String,String>();
		joinColumnMap.put("reportId", keysString);
		return joinColumnMap;
	}


}
