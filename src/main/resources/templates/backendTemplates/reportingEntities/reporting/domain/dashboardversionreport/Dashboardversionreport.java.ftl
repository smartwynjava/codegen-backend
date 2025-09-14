package [=PackageName].domain.dashboardversionreport;

import [=PackageName].domain.dashboardversion.Dashboardversion;
import [=PackageName].domain.report.Report;
import [=EntityPackage].domain.core.abstractentity.AbstractEntity;
import javax.persistence.*;

import java.time.*;
import java.math.BigInteger;
import java.math.BigDecimal;
import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter @Setter
@NoArgsConstructor
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@Entity
@Table(name = "dashboardversionreport")
@IdClass(DashboardversionreportId.class)
public class Dashboardversionreport extends AbstractEntity {

	private static final long serialVersionUID = 1L;
	
	@Id
	@EqualsAndHashCode.Include()
	@Column(name = "dashboard_id", nullable = false)
	private Long dashboardId;

	<#if (AuthenticationType!="none" && !UserInput??)>
    @Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "user_id", nullable = false)
  	private Long userId; 
	<#elseif AuthenticationType!="none" && UserInput??>
	<#list PrimaryKeys as key,value>
	@Id
  	@EqualsAndHashCode.Include()
  	@Column(name = "user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", nullable = false)
  	private [=value] user[=key?cap_first];
	</#list>
	</#if>

	@Id
	@EqualsAndHashCode.Include()
	@Column(name = "dashboard_version", nullable = false)
	private String dashboardVersion;

	@Id
	@EqualsAndHashCode.Include()
	@Column(name = "report_id", nullable = false)
	private Long reportId;
	
	@Basic
	@Column(name = "report_width", nullable = false, length = 255)
	private String reportWidth;

	@Basic
	@Column(name = "order_id", nullable = false)
	private Long orderId;

	@ManyToOne
	@JoinColumns({
		@JoinColumn(name = "dashboard_id", referencedColumnName = "dashboard_id", insertable=false, updatable=false),
		@JoinColumn(name = "dashboard_version",referencedColumnName = "dashboard_version", insertable=false, updatable=false),
		<#if (AuthenticationType!="none" && !UserInput??)>
		@JoinColumn(name = "user_id", referencedColumnName = "user_id", insertable=false, updatable=false)
		<#else>
		<#list PrimaryKeys as key,value>
	    @JoinColumn(name="user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", referencedColumnName="user_<#if PrimaryKeyAnnotation?? && PrimaryKeyAnnotation[key]??>[=PrimaryKeyAnnotation[key]?uncap_first]<#else>[=key?uncap_first]</#if>", insertable=false, updatable=false)<#sep>,
	    </#list>
		</#if>
	})
	private Dashboardversion dashboardversionEntity;

	@ManyToOne
	@JoinColumn(name = "report_id", insertable=false, updatable=false)
	private Report report;
<#--	@PreRemove-->
<#--  	private void dismissParent() {-->
<#--  	//SYNCHRONIZING THE OTHER SIDE OF RELATIONSHIP-->
<#--  	if(this.report != null) {-->
<#--  	this.report.removeDashboardversionreport(this);-->
<#--  	this.report = null;-->
<#--  	}-->
<#--  	if(this.dashboardversionEntity != null) {-->
<#--  	this.dashboardversionEntity.removeDashboardversionreport(this);-->
<#--  	this.dashboardversionEntity = null;-->
<#--  	}-->
<#--  	}-->

}
