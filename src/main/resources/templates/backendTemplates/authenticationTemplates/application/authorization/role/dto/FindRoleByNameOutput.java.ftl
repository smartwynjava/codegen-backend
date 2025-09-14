package [=PackageName].application.authorization.role.dto;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class FindRoleByNameOutput {

	private Long id;
    private String displayName;
    private String name;
    <#if (AuthenticationType == "oidc" && !UserOnly)>
    private String scimId;
    </#if>

}
