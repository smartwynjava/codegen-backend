package [=PackageName].application.permalink;

import [=EntityPackage].application.extended.authorization.[=AuthenticationTable?lower_case].I[=AuthenticationTable]AppServiceExtended;
import [=PackageName].application.permalink.dto.*;
import [=PackageName].domain.permalink.IPermalinkRepository;
import [=PackageName].domain.permalink.QPermalink;
import [=PackageName].domain.permalink.Permalink;
import [=CommonModulePackage].search.*;
import com.querydsl.core.BooleanBuilder;

import java.util.*;
import java.net.MalformedURLException;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.validation.annotation.Validated;
import org.springframework.data.domain.Page; 
import org.springframework.data.domain.Pageable; 
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.apache.commons.lang3.StringUtils;

@Service
@Validated
public class PermalinkAppService implements IPermalinkAppService {

    static final int case1=1;
	static final int case2=2;
	static final int case3=3;
	
	@Autowired
	@Qualifier("permalinkRepository")
	private IPermalinkRepository _permalinkRepository;

	@Autowired
	@Qualifier("IPermalinkMapperImpl")
	private IPermalinkMapper mapper;
	
	@Autowired
	@Qualifier("[=AuthenticationTable?uncap_first]AppServiceExtended")
	private I[=AuthenticationTable]AppServiceExtended _[=AuthenticationTable?uncap_first]AppService;

    @Transactional(propagation = Propagation.REQUIRED)
	public CreatePermalinkOutput create(CreatePermalinkInput input) {
		
		Permalink permalink = mapper.createPermalinkInputToPermalink(input);
		permalink.setId(UUID.randomUUID());
		<#if (AuthenticationType!="none" && !UserInput??)>
		permalink.setUserId(_userAppService.getUser().getId());
		<#elseif AuthenticationType!="none" && UserInput??>
		<#list PrimaryKeys as key,value>
		permalink.setUser[=key?cap_first](_[=AuthenticationTable?uncap_first]AppService.get[=AuthenticationTable?cap_first]().get[=key?cap_first]());
		</#list>
		</#if>
		Permalink createdPermalink = _permalinkRepository.save(permalink);
		
		return mapper.permalinkToCreatePermalinkOutput(createdPermalink);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public UpdatePermalinkOutput update(UUID  permalinkId, UpdatePermalinkInput input) {

		Permalink permalink = mapper.updatePermalinkInputToPermalink(input);
		Permalink updatedPermalink = _permalinkRepository.save(permalink);
		
		return mapper.permalinkToUpdatePermalinkOutput(updatedPermalink);
	}
	
	@Transactional(propagation = Propagation.REQUIRED)
	public void delete(UUID permalinkId) {

		Permalink existing = _permalinkRepository.findById(permalinkId).orElse(null); 
		if(existing !=null) {
		_permalinkRepository.delete(existing);
	    }	
	}
	
	@Transactional(propagation = Propagation.NOT_SUPPORTED)
	public FindPermalinkByIdOutput findById(UUID permalinkId) {

		Permalink foundPermalink = _permalinkRepository.findById(permalinkId).orElse(null);
		if (foundPermalink == null)  
			return null ; 
 	   
 	    FindPermalinkByIdOutput output=mapper.permalinkToFindPermalinkByIdOutput(foundPermalink); 
		return output;
	}
    @Transactional(propagation = Propagation.NOT_SUPPORTED)
	public List<FindPermalinkByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException  {

		Page<Permalink> foundPermalink = _permalinkRepository.findAll(search(search), pageable);
		List<Permalink> permalinkList = foundPermalink.getContent();
		Iterator<Permalink> permalinkIterator = permalinkList.iterator(); 
		List<FindPermalinkByIdOutput> output = new ArrayList<>();

		while (permalinkIterator.hasNext()) {
			output.add(mapper.permalinkToFindPermalinkByIdOutput(permalinkIterator.next()));
		}
		return output;
	}
	
	public BooleanBuilder search(SearchCriteria search) throws MalformedURLException {

		QPermalink permalink= QPermalink.permalink;
		if(search != null) {
			Map<String,SearchFields> map = new HashMap<>();
			for(SearchFields fieldDetails: search.getFields())
			{
				map.put(fieldDetails.getFieldName(),fieldDetails);
			}
			List<String> keysList = new ArrayList<String>(map.keySet());
			checkProperties(keysList);
			return searchKeyValuePair(permalink, map,search.getJoinColumns());
		}
		return null;
	}
	
	public void checkProperties(List<String> list) throws MalformedURLException  {
		for (int i = 0; i < list.size(); i++) {
			if(!(
				list.get(i).replace("%20","").trim().equals("authentication") ||
				list.get(i).replace("%20","").trim().equals("description") ||
				list.get(i).replace("%20","").trim().equals("id") ||
				list.get(i).replace("%20","").trim().equals("refreshRate") ||
				list.get(i).replace("%20","").trim().equals("rendering") ||
				list.get(i).replace("%20","").trim().equals("resource") ||
				list.get(i).replace("%20","").trim().equals("resourceId") ||
				list.get(i).replace("%20","").trim().equals("toolbar")
			)) 
			{
			 throw new MalformedURLException("Wrong URL Format: Property " + list.get(i) + " not found!" );
			}
		}
	}
	
	public BooleanBuilder searchKeyValuePair(QPermalink permalink, Map<String,SearchFields> map,Map<String,String> joinColumns) {
		BooleanBuilder builder = new BooleanBuilder();
        
		Iterator<Map.Entry<String, SearchFields>> iterator = map.entrySet().iterator();
        while (iterator.hasNext()) {
            Map.Entry<String, SearchFields> details = iterator.next();

            if(details.getKey().replace("%20","").trim().equals("authentication")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(permalink.authentication.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(permalink.authentication.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(permalink.authentication.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("description")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(permalink.description.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(permalink.description.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
			if(details.getKey().replace("%20","").trim().equals("refreshRate")) {
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(permalink.refreshRate.eq(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(permalink.refreshRate.ne(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and(permalink.refreshRate.between(Long.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and(permalink.refreshRate.goe(Long.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and(permalink.refreshRate.loe(Long.valueOf(details.getValue().getEndingValue())));
				}
			}
            if(details.getKey().replace("%20","").trim().equals("rendering")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(permalink.rendering.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(permalink.rendering.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(permalink.rendering.ne(details.getValue().getSearchValue()));
			}
            if(details.getKey().replace("%20","").trim().equals("resource")) {
				if(details.getValue().getOperator().equals("contains"))
					builder.and(permalink.resource.likeIgnoreCase("%"+ details.getValue().getSearchValue() + "%"));
				else if(details.getValue().getOperator().equals("equals"))
					builder.and(permalink.resource.eq(details.getValue().getSearchValue()));
				else if(details.getValue().getOperator().equals("notEqual"))
					builder.and(permalink.resource.ne(details.getValue().getSearchValue()));
			}
			if(details.getKey().replace("%20","").trim().equals("resourceId")) {
				if(details.getValue().getOperator().equals("equals") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(permalink.resourceId.eq(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && StringUtils.isNumeric(details.getValue().getSearchValue()))
					builder.and(permalink.resourceId.ne(Long.valueOf(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("range"))
				{
				   if(StringUtils.isNumeric(details.getValue().getStartingValue()) && StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and(permalink.resourceId.between(Long.valueOf(details.getValue().getStartingValue()), Long.valueOf(details.getValue().getEndingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getStartingValue()))
                	   builder.and(permalink.resourceId.goe(Long.valueOf(details.getValue().getStartingValue())));
                   else if(StringUtils.isNumeric(details.getValue().getEndingValue()))
                	   builder.and(permalink.resourceId.loe(Long.valueOf(details.getValue().getEndingValue())));
				}
			}
			if(details.getKey().replace("%20","").trim().equals("toolbar")) {
				if(details.getValue().getOperator().equals("equals") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(permalink.toolbar.eq(Boolean.parseBoolean(details.getValue().getSearchValue())));
				else if(details.getValue().getOperator().equals("notEqual") && (details.getValue().getSearchValue().equalsIgnoreCase("true") || details.getValue().getSearchValue().equalsIgnoreCase("false")))
					builder.and(permalink.toolbar.ne(Boolean.parseBoolean(details.getValue().getSearchValue())));
			}
		}
		return builder;
	}
	
	
    
	
}


