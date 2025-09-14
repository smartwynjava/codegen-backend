package [=PackageName].application.core.authorization.[=AuthenticationTable?lower_case].dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ForgotPasswordInput {
	private String email;
	private String clientUrl;
}