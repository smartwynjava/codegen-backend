package [=PackageName].domain.model;

import java.util.Date;

import javax.persistence.*;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "Tokenverification")
@IdClass(TokenverificationId.class)
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class Tokenverification extends AbstractEntity {
	
	private static final long serialVersionUID = 1L;

	@Basic
	@Column(name = "token", nullable = true, length = 512)
	private String token;
	
	@Basic
	@Column(name = "expiration_time", nullable = true, length = 512)
	private Date expirationTime;

	@Id
	@EqualsAndHashCode.Include()
	@Column(name = "token_type", nullable = true, length = 256)
	private String tokenType;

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
  	private [=value] [=AuthenticationTable?uncap_first][=key?cap_first];
  	</#if> 
  	</#list>
  	</#if>
  	</#if>
    
    @ManyToOne
  	<#if (AuthenticationType!="none" && !UserInput??)>
  	@JoinColumn(name = "[=AuthenticationTable?uncap_first]_id",nullable = false, insertable=false, updatable=false)
  	<#elseif AuthenticationType!="none" && UserInput??>
  	<#if PrimaryKeys??>
  	<#assign i=PrimaryKeys?size>
  	<#if i==1>
  	<#list PrimaryKeys as key,value>
  	@JoinColumn(name = "[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>",nullable = false, insertable=false, updatable=false)
  	<#break>
  	</#list>
  	<#else>
  	@JoinColumns({<#list PrimaryKeys as key,value><#if key_has_next>@JoinColumn(name="[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>"<#if value?lower_case !="string">,columnDefinition="[=value?cap_first]"</#if>, referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", nullable=false, insertable=false, updatable=false),<#else>@JoinColumn(name="[=AuthenticationTable?replace("[A-Z]", "_$0", 'r')?lower_case?substring(1)]_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>"<#if value?lower_case !="string">, columnDefinition="[=value?cap_first]"</#if>, referencedColumnName="<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]]<#else>[=key]</#if>", nullable=false,insertable=false, updatable=false)</#if></#list>})
  	</#if>
  	</#if>
  	</#if> 
  	private [=AuthenticationTable] [=AuthenticationTable?uncap_first];

}
