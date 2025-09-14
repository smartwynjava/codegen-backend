package [=PackageName].application.emailvariable;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.validation.annotation.Validated;

import [=PackageName].domain.irepository.IEmailTemplateRepository;
import [=PackageName].domain.irepository.IEmailVariableTypeRepository;
import [=PackageName].domain.model.EmailVariableTypeEntity;

@Service
@Validated
public class EmailCategoryService implements IEmailCategoryService {
	
	@Autowired
	IEmailTemplateRepository emailTemplateRepository;

	@Override
	public List<String> getAllCategories() throws Exception {
		return emailTemplateRepository.findAllDistinctCategories();
	}

}