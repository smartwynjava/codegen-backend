package [=PackageName].application.authorization.role.dto;

import javax.validation.constraints.NotNull;
import org.hibernate.validator.constraints.Length;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateRoleInput {
  
	@NotNull(message = "Display Name Should not be null")
    @Length(max = 128, message = "Display Name must be less than 128 characters")
    private String displayName;
    
    <#if (AuthenticationType == "oidc" && !UserOnly)>
    @NotNull(message = "ScimId Should not be null")
    @Length(max = 36, message = "ScimId must be less than 36 characters")
    private String scimId;
    
    </#if>
	@NotNull(message = "Name Should not be null")
	@Length(max = 128, message = "Name must be less than 128 characters")
    private String name;

}
