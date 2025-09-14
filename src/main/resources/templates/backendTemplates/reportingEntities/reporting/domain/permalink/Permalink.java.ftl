package [=PackageName].domain.permalink;

import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import [=EntityPackage].domain.core.authorization.[=AuthenticationTable?lower_case].[=AuthenticationTable];
import javax.persistence.*;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import java.util.UUID;

@Getter @Setter
@NoArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@Entity
@Table(name = "permalink")
public class Permalink extends AbstractEntity {

//    @Id
//    @GeneratedValue(generator = "uuid2")
//    @GenericGenerator(name = "uuid2", strategy = "org.hibernate.id.PostgresUUIDType")
//    @Column(name = "id", columnDefinition = "VARCHAR(255)")
//    private UUID id;

	private static final long serialVersionUID = 1L;
	
    @Id
    @EqualsAndHashCode.Include()
    @Column(name = "id", nullable = false, length =256)
  	private UUID id;
    
    @Basic
  	@Column(name = "authentication", nullable = true, length =30)
  	private String authentication;
  	
    @Basic
  	@Column(name = "description", nullable = true)
  	private Boolean description;
	
    @Basic
  	@Column(name = "refresh_rate", nullable = true)
    private Long refreshRate;
  	
    @Basic
  	@Column(name = "rendering", nullable = false, length =30)
  	private String rendering;
  	
    @Basic
  	@Column(name = "resource", nullable = false, length =30)
  	private String resource;
  	
    @Basic
  	@Column(name = "password", nullable = true, length =256)
    private String password;
    
    @Basic
  	@Column(name = "resource_id", nullable = true)
	private Long resourceId;

    @Basic
  	@Column(name = "toolbar", nullable = true)
  	private Boolean toolbar;

	<#if (AuthenticationType!="none" && !UserInput??)>
  	@Column(name = "user_id", nullable = false)
  	private Long userId; 
  	
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
  	@Column(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", nullable = false)
  	private [=value] user[=key?cap_first]; 
  	
	</#list>
	</#if>
	
	<#if (AuthenticationType!="none" && !UserInput??)>
    @ManyToOne
	@JoinColumn(name = "user_id",referencedColumnName="id", insertable=false, updatable=false)
	<#elseif AuthenticationType!="none" && UserInput??>
	<#assign i = PrimaryKeys?size>
	<#if CompositeKeyClasses?? && CompositeKeyClasses?seq_contains(AuthenticationTable)>
	<#if i ==1>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>",referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)
	<#break>
	</#list>
	<#else>
	@ManyToOne(fetch=FetchType.LAZY, cascade=CascadeType.MERGE)
  	@JoinColumns({
	<#list PrimaryKeys as key,value>
	@JoinColumn(name="user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", columnDefinition="[=value]", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)<#sep>,
	</#list>})
	</#if>
	<#else>
	@ManyToOne
	<#list PrimaryKeys as key,value>
	@JoinColumn(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>",referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)
	<#break>
	</#list>
	</#if>
	</#if>
    private [=AuthenticationTable?cap_first] [=AuthenticationTable?cap_first?uncap_first];
}

  
      


