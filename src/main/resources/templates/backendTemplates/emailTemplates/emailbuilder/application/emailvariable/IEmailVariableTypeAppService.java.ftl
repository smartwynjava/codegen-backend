package [=PackageName].application.emailvariable;

import java.util.List;

import javax.validation.constraints.Positive;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.autoconfigure.AutoConfigureOrder;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import [=CommonModulePackage].search.SearchCriteria;
import [=PackageName].application.emailvariable.dto.*;
import [=PackageName].domain.irepository.IEmailVariableTypeRepository;
import [=PackageName].domain.model.EmailVariableTypeEntity;

@Service
public interface IEmailVariableTypeAppService {



	List<EmailVariableTypeEntity> getAllTypes() throws Exception;

}