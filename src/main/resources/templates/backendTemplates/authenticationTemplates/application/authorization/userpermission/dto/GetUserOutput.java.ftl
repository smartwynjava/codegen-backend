package [=PackageName].application.authorization.[=AuthenticationTable?lower_case]permission.dto;

import java.util.Date;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Get[=AuthenticationTable]Output {

  private Integer accessFailedCount;
  private String authenticationSource;
  private String emailAddress;
  private String emailConfirmationCode;
  private String firstName;
  private Long id;
  private Boolean isActive;
  private Boolean isEmailConfirmed;
  private Boolean isLockoutEnabled;
  private String isPhoneNumberConfirmed;
  private Date lastLoginTime;
  private String lastName;
  private Date lockoutEndDateUtc;
  private String password;
  private String passwordResetCode;
  private String phoneNumber;
  private Long profilePictureId;
  private Boolean twoFactorEnabled;
  private String userName;
  private Long [=AuthenticationTable]permissionPermissionId;
  private Long [=AuthenticationTable]permission[=AuthenticationTable]Id;
  
  
}
