package [=PackageName].application.mail;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Service;
import [=CommonModulePackage].logging.LoggingHelper;

import java.util.List;

@Service
public class EmailService implements IEmailService {

	@Autowired
	public JavaMailSender emailSender;
	
	@Autowired
	public LoggingHelper logHelper;
	
	@Async
	public void sendEmail(SimpleMailMessage email) {
		try {
			emailSender.send(email);
		} catch (Exception e) {
			logHelper.getLogger().error(e.getMessage());
		}
	}
	
	public SimpleMailMessage buildEmail(String email, String subject, String emailText)
	{
		SimpleMailMessage emailMessage = new SimpleMailMessage();
		emailMessage.setTo(email);
		emailMessage.setSubject(subject);
		emailMessage.setText(emailText);
		
		return emailMessage;
	}
	
}
