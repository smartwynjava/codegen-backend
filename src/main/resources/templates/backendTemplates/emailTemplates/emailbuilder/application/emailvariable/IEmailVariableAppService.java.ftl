package [=PackageName].application.emailvariable;

import java.util.List;

import javax.validation.constraints.Positive;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import [=CommonModulePackage].search.SearchCriteria;
import [=PackageName].application.emailvariable.dto.*;
import [=PackageName].domain.model.EmailMergeFieldEntity;

@Service
public interface IEmailVariableAppService {

	CreateEmailVariableOutput create(CreateEmailVariableInput email);

    void delete(@Positive(message ="EmailId should be a positive value")Long eid);

    UpdateEmailVariableOutput update(@Positive(message ="EmailId should be a positive value") Long eid,UpdateEmailVariableInput email);

    FindEmailVariableByIdOutput findById(@Positive(message ="EmailId should be a positive value")Long eid);

    FindEmailVariableByNameOutput findByName(String name);
    
    List<FindEmailVariableByIdOutput> find(SearchCriteria search,Pageable pageable) throws Exception;
    
	List<EmailMergeFieldEntity> getMergeFieldsMapping(Long id);
}
