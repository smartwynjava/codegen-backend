package [=PackageName].domain.model;

import javax.persistence.*;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "[=AuthenticationTable?lower_case]preference")
<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(ClassName)>
@IdClass([=IdClass].class)
</#if>
</#if>
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class [=AuthenticationTable]preference extends AbstractEntity{
	
	private static final long serialVersionUID = 1L;

	@Basic
	@Column(name = "theme", nullable = false, length = 256)
	private String theme;
	
	@Basic
	@Column(name = "language", nullable = false, length = 256)
	private String language;
	
	<#if (AuthenticationType!="none" && !UserInput??)>
  	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "[=AuthenticationTable?uncap_first]_id", nullable = false)
  	private Long userId;
 	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#list PrimaryKeys as key,value>
  	<#if value?lower_case == "long" || value?lower_case == "integer" || value?lower_case == "short" || value?lower_case == "double" || value?lower_case == "boolean" || value?lower_case == "date" || value?lower_case == "string">
  	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", nullable = false)
  	private [=value] [=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_[=key?uncap_first];
  	</#if> 
  	</#list>
  	</#if>
  	</#if>
    
    @OneToOne
    <#if (AuthenticationType!="none" && !UserInput??)>
  	@JoinColumn(name = "[=AuthenticationTable?uncap_first]_id",nullable =false, insertable=false, updatable=false)
  	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#assign i=PrimaryKeys?size>
  	<#if i==1>
  	<#list PrimaryKeys as key,value>
  	@JoinColumn(name = "<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", nullable = false, insertable=false, updatable=false)
  	<#break>
  	</#list>
 	<#else>
  	@JoinColumns({<#list PrimaryKeys as key,value><#if key_has_next>@JoinColumn(name="[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>" , referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", nullable=false, insertable=false, updatable=false),<#else>@JoinColumn(name="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", nullable=false,insertable=false, updatable=false)</#if></#list>})
  	</#if>
  	</#if>
  	</#if> 
  	private [=AuthenticationTable] [=AuthenticationTable?uncap_first];

}
