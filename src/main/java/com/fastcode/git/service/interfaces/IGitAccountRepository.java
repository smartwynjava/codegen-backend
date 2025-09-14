package com.fastcode.git.service.interfaces;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import com.fastcode.domain.model.GitAccountEntity;

@Repository
public interface IGitAccountRepository extends JpaRepository<GitAccountEntity, Long> {

	//	    @Query("select u from GitAccountEntity u where u.gitProvider = ?1")
	//	    GitAccountEntity findByProviderName(String name);
	@Query("select e from GitAccountEntity e where e.user.id = ?1 and e.organization.id = ?2")
	GitAccountEntity findByUserIdAndTenantId(Long userId, Long tenantId);
	
	@Query("select u from GitAccountEntity u where u.gitProvider = ?1 and u.isCompanyAccount= ?2 and u.organization.id = ?3")
	GitAccountEntity findByProviderNameAndCompanyAccountAndTenantId(String name, Boolean companyAccount, Long tenantId);
	
	@Query("select u from GitAccountEntity u where u.gitProvider = ?1 and u.gitUser= ?2 and u.organization.id = ?3")
	GitAccountEntity findByProviderNameAndGitUserAndTenantId(String name, String gitUser, Long tenantId);

	@Query("select e from GitAccountEntity e where e.user.id = ?1 and e.gitProvider = ?2 and e.organization.id = ?3")
	GitAccountEntity findByUserIdAndProviderNameAndTenantId(Long userId, String providerName, Long tenantId);

}
