package [=PackageName].application.mail;

import org.springframework.mail.SimpleMailMessage;
import org.springframework.stereotype.Service;

public interface IEmailService {

	SimpleMailMessage buildEmail(String email, String subject, String emailText);
	
	void sendEmail(SimpleMailMessage email);
	
}
