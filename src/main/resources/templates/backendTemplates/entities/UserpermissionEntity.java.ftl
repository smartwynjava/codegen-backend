package [=PackageName].domain.model;

import java.io.Serializable;

import javax.persistence.*;
import java.util.HashSet;
import java.util.Set;
import java.util.Date;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.EqualsAndHashCode;

@Entity
@Table(name = "[=AuthenticationTable]permission")
@IdClass([=AuthenticationTable]permissionId.class)
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class [=AuthenticationTable]permissionEntity extends AbstractEntity {

	@Basic
  	@Column(name = "revoked", nullable = true)
	private Boolean revoked;
	
	@Id
	@EqualsAndHashCode.Include()
  	@Column(name = "permission_id", nullable = false)
    private Long permissionId;
    
  	<#if (AuthenticationType!="none" && !UserInput??)>
  	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "user_id", nullable = false)
  	private Long userId;
 	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#list PrimaryKeys as key,value>
  	<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
  	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", nullable = false)
  	private [=value] [=AuthenticationTable?uncap_first][=key?cap_first];
  	</#if> 
  	</#list>
  	</#if>
  	</#if>

  	@ManyToOne
  	@JoinColumn(name = "permission_id", insertable=false, updatable=false)
  	private PermissionEntity permission;
  
  	@ManyToOne
  	<#if (AuthenticationType!="none" && !UserInput??)>
  	@JoinColumn(name = "[=AuthenticationTable?uncap_first]_id", insertable=false, updatable=false)
  	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#assign i=PrimaryKeys?size>
  	<#if i==1>
  	<#list PrimaryKeys as key,value>
  	@JoinColumn(name = "[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)
  	<#break>
  	</#list>
 	<#else>
  	@JoinColumns({<#list PrimaryKeys as key,value><#if key_has_next>@JoinColumn(name="[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", nullable=false, insertable=false, updatable=false),<#else>@JoinColumn(name="[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", nullable=false,insertable=false, updatable=false)</#if></#list>})
  	</#if>
  	</#if>
  	</#if> 
  	private [=AuthenticationTable]Entity [=AuthenticationTable?uncap_first];

}
