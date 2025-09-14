package [=PackageName].application.permalink;

import java.util.List;
import java.util.UUID;
import java.net.MalformedURLException;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import [=CommonModulePackage].search.SearchCriteria;
import com.querydsl.core.BooleanBuilder;
import [=PackageName].application.permalink.dto.*;

@Service
public interface IPermalinkAppService {

	public CreatePermalinkOutput create(CreatePermalinkInput permalink);

    public void delete(UUID id);

    public UpdatePermalinkOutput update(UUID id, UpdatePermalinkInput input);

    public FindPermalinkByIdOutput findById(UUID id);

    public List<FindPermalinkByIdOutput> find(SearchCriteria search, Pageable pageable) throws MalformedURLException;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;

}
