package [=PackageName].application.emailvariable;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.validation.annotation.Validated;

import [=PackageName].domain.irepository.IEmailVariableTypeRepository;
import [=PackageName].domain.model.EmailVariableTypeEntity;

@Service
@Validated
public class EmailVariableTypeAppService implements IEmailVariableTypeAppService {
	
	@Autowired
	IEmailVariableTypeRepository emailVariableTypeRepository;

	@Override
	public List<EmailVariableTypeEntity> getAllTypes() throws Exception {
		return emailVariableTypeRepository.findAll();
	}

}