package [=PackageName].domain.emailtemplate;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import [=PackageName].domain.irepository.IEmailTemplateRepositoryHistory;
import [=PackageName].domain.model.EmailtemplateEntityHistory;

@Repository
public class EmailTemplateManagerHistory implements IEmailTemplateManagerHistory {

	@Autowired
	IEmailTemplateRepositoryHistory  _emailTemplateRepositoryHistory;

	public EmailtemplateEntityHistory create(EmailtemplateEntityHistory email) {
		return _emailTemplateRepositoryHistory.save(email);
	}

	public void delete(EmailtemplateEntityHistory email) {
		_emailTemplateRepositoryHistory.delete(email);
	}

	@Override
	public EmailtemplateEntityHistory findById(Long emailId) {
		return _emailTemplateRepositoryHistory.findById(emailId.longValue());
	}

	@Override
	public EmailtemplateEntityHistory findByName(String name) {
		return _emailTemplateRepositoryHistory.findByEmailName(name);
	}

}