package com.fastcode.domain.model;

import java.util.Set;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.ManyToOne;
import javax.persistence.OneToMany;
import javax.persistence.Table;

import com.fasterxml.jackson.annotation.JsonIgnore;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "Gitaccount")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class GitAccountEntity extends AbstractEntity {
	
	
//	@Override
//	public int hashCode() {
//		final int prime = 31;
//		int result = super.hashCode();
//		result = prime * result + ((id == null) ? 0 : id.hashCode());
//		return result;
//	}
//
//	@Override
//    public boolean equals(Object o) {
//        if (this == o) return true;
// 
//        if (!(o instanceof GitAccountEntity))
//            return false;
// 
//        GitAccountEntity other = (GitAccountEntity) o;
// 
//        return id != null &&
//               id.equals(other.getId());
//    }

	@Id 
	@EqualsAndHashCode.Include()
    @Column(name = "id", nullable = false) 
    @GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id; 
	
	@JsonIgnore
	@Column(name ="git_provider")
	private String gitProvider;
	
	@JsonIgnore
	@Column(name ="github_company")
	private String githubCompany = null;
	
	@JsonIgnore
	@Column(name ="github_location")
	private String githubLocation = null;
	
	@JsonIgnore
	@Column(name ="git_user")
	private String gitUser;
	
	@JsonIgnore
	@Column(name ="git_oauth_token")
	private String gitOAuthToken;
	
	@JsonIgnore
	@Column(name ="git_email")
	private String gitEmail;
	
	@JsonIgnore
	@Column(name ="is_Company_Account")
	private Boolean isCompanyAccount;
	
	@JsonIgnore
	@OneToMany(mappedBy = "gitAccount", cascade = CascadeType.ALL)
	private Set<GitCompanyEntity> gitCompanies;
	
	@ManyToOne
	@JoinColumn(name = "user_id")
	private UserEntity user;
	
	@ManyToOne
	@JoinColumn(name = "tenant_id")
	private OrganizationEntity organization;

	
}
