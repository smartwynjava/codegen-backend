package [=PackageName].domain.model; 
 
import org.hibernate.validator.constraints.Length; 
import javax.persistence.*; 
import javax.validation.constraints.Email; 
import javax.validation.constraints.NotNull; 
import java.io.Serializable; 
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;

@Entity
@Table(name = "jwt_entity")
@Getter @Setter
@NoArgsConstructor
public class JwtEntity implements Serializable { 

    private static final long serialVersionUID = 1L;
    
    @Id 
    @Column(name = "id", nullable = false) 
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id; 
    
    @Basic 
    @Column(name = "user_name", nullable = false, length = 32) 
    @NotNull 
    @Length(max = 32, message = "Username must be less than 32 characters")
    private String userName; 
   
    @Basic 
    @Column(<#if dbName == "mysql">columnDefinition = "LONGTEXT",<#elseif dbName == "oracle">columnDefinition = "LONG",<#elseif dbName == "sqlserver" || dbName == "postgresql">columnDefinition = "TEXT",</#if>name = "authorization_token", nullable = false) 
    @NotNull 
 //   @Length(max = 10485760, message = "AuthorizationToken must be less than 10485760 characters")
    private String authorizationToken; 
    
    @Basic 
	@Column(<#if dbName == "mysql">columnDefinition = "LONGTEXT",<#elseif dbName == "oracle">columnDefinition = "LONG",<#elseif dbName == "sqlserver" || dbName == "postgresql">columnDefinition = "TEXT",</#if>name = "authentication_token", nullable = false) 
	@NotNull
	private String authenticationToken;
 
} 