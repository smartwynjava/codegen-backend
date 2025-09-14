/**
 * Copyright 2017-2020 the original author or authors from the JHipster Online project.
 *
 * This file is part of the JHipster Online project, see https://github.com/jhipster/jhipster-online
 * for more information.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 * http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

package com.fastcode.git.service;

import java.io.IOException;
import java.util.*;
import java.util.stream.Collectors;
import javax.annotation.PostConstruct;

import org.gitlab.api.GitlabAPI;
import org.gitlab.api.TokenType;
import org.gitlab.api.models.GitlabGroup;
import org.gitlab.api.models.GitlabMergeRequest;
import org.gitlab.api.models.GitlabProject;
import org.gitlab.api.models.GitlabUser;
import org.kohsuke.github.GitHub;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StopWatch;

import com.fastcode.application.apps.dto.GitGenerationInfo;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.git.service.interfaces.IGitAccountRepository;
import com.fastcode.git.service.interfaces.IGitCompanyRepository;
import com.fastcode.git.service.interfaces.IGitProviderService;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;

@Service
public class GitlabService implements IGitProviderService {

	@Autowired
	private GeneratorService generatorService;
	
	@Autowired
	@Lazy
	private IUserAppService userService;

	@Autowired
	private ApplicationProperties applicationProperties;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private IGitCompanyRepository gitCompanyRepository;
	
	@Autowired
	private IGitAccountRepository gitAccountRepository;

	@PostConstruct
	public void init() {
		if (isEnabled()) {
			if (this.applicationProperties.getGitlab().getHost().equals("https://gitlab.com")) {
				logHelper.getLogger().warn("Fastcode Online is configured to work on the public GitLab instance at https://gitlab.com");
			} else {
				logHelper.getLogger().warn("Fastcode Online is configured to work on a private GitLab instance at {}", this.applicationProperties.getGitlab().getHost());
			}
		}
	}

	@Override
	public String getHost() {
		return applicationProperties.getGitlab().getHost();
	}

	@Override
	public String getClientId() { return applicationProperties.getGitlab().getClientId(); }

	public String getRedirectUri() {
		return applicationProperties.getGitlab().getRedirectUri();
	}

	@Override
	public boolean isEnabled() {
		return
				this.applicationProperties.getGitlab().getClientId() != null &&
				this.applicationProperties.getGitlab().getClientSecret() != null &&
				this.applicationProperties.getGitlab().getHost() != null &&
				this.applicationProperties.getGitlab().getRedirectUri() != null;
	}
	
	@Transactional
	@Override
	public void deleteGitRepository(String repositoryName, String companyName,String gitProvider) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitProvider,true, loggedInUser.getOrganization().getId());
		if(gitAccount !=null) {
		GitlabAPI gitLab = this.getConnection(gitAccount);
		GitlabProject project = gitLab.getProject(companyName,repositoryName);
		if(project ==null) {
			throw new Exception("Repository does not exists");
		}
		gitLab.deleteProject(project.getId());
		
		Set<GitCompanyEntity> companies = gitAccount.getGitCompanies();
        List<String> gitProjects = new ArrayList<String>();
        GitCompanyEntity updatedCompany = new GitCompanyEntity();
        for(GitCompanyEntity item : companies) {
        	if(item.getName().equals(companyName)) {
        		gitProjects=item.getGitProjects();
        		updatedCompany = item;
        	}
        }
        
        gitProjects.remove(repositoryName);
        updatedCompany.setGitProjects(gitProjects);
        gitCompanyRepository.save(updatedCompany);
        
		}
		else {
			throw new Exception("Git Account not found");
		}
	}

	@Transactional
	@Override
	public void syncUserFromGitProvider(String gitProvider) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitProvider,true, loggedInUser.getOrganization().getId());
		//Optional<GitAccountEntity> user = userRepository.findOneByUserName(SecurityUtils.getCurrentUserLogin().orElse(null));
		
		if (gitAccount != null) {
			this.getSyncedUserFromGitProvider(gitAccount);
		} else {
			logHelper.getLogger().info("No gitAccount was found to sync with GitLab ");
		}
	}

	@Transactional
	@Override
	public GitAccountEntity getSyncedUserFromGitProvider(GitAccountEntity gitAccount) throws Exception {
		logHelper.getLogger().info("Syncing gitAccount `{}` with GitLab...", gitAccount.getGitUser());
		StopWatch watch = new StopWatch();
		watch.start();
		GitlabAPI gitlab = getConnection(gitAccount);
		GitlabUser myself = gitlab.getUser();
		gitAccount.setGitUser(myself.getUsername());
		gitAccount.setGitEmail(myself.getEmail());
		gitAccount.setIsCompanyAccount(true);
//		Set<GitCompanyEntity> currentGitlabCompanies =
//				gitAccount.getGitCompanies().stream().filter(c -> c.getGitAccount().getGitProvider().equals(GitProvider.GITLAB.getValue())).collect(Collectors.toSet());
		Set<GitCompanyEntity> currentGitlabCompanies = gitAccount.getGitCompanies();
		if(currentGitlabCompanies == null) {
			currentGitlabCompanies  = new HashSet<>();
		}
		currentGitlabCompanies = currentGitlabCompanies.stream().filter(c -> c.getGitAccount().getGitProvider().equals(GitProvider.GITLAB.getValue())).collect(Collectors.toSet());
		GitCompanyEntity gitCompany;

		logHelper.getLogger().debug("Syncing gitAccount's projects");
		if (currentGitlabCompanies.stream().noneMatch(g -> g.getName().equals(myself.getUsername()))) {
			gitCompany = new GitCompanyEntity();
			gitCompany.setName(myself.getUsername());
			gitCompany.setGitAccount(gitAccount);
			gitCompany.getGitAccount().setGitProvider(GitProvider.GITLAB.getValue());
			gitCompany.setGitProjects(new ArrayList<>());
			gitCompany.setOrganization(gitAccount.getOrganization());
			gitCompanyRepository.save(gitCompany);

		} else {
			gitCompany = currentGitlabCompanies.stream().filter(g -> g.getName().equals(myself.getUsername())).findFirst().orElseThrow(
					() -> new Exception("Should not happen."));
		}

		try {
			List<GitlabProject> projectList = gitlab.getMembershipProjects().stream()
					.filter(p ->  p.getOwner() != null && p.getOwner().getId().equals(myself.getId()))
					.collect(Collectors.toList());

			List<String> projects = projectList.stream().map(GitlabProject::getName).collect(Collectors.toList());
			gitCompany.setGitProjects(projects);
		} catch (IOException e) {
			logHelper.getLogger().error("Could not sync GitLab repositories for gitAccount `{}`: {}",gitAccount.getGitUser(), e.getMessage());
		}
		currentGitlabCompanies.add(gitCompany);

		// Sync the projects from the user's groups
		Set<GitCompanyEntity> updatedGitlabCompanies = new HashSet<>();
		List<GitlabGroup> list = gitlab.getGroups();
	    for(GitlabGroup group: list)
	    {
	//	gitlab.getGroups().forEach(group -> {
			logHelper.getLogger().debug("Syncing organization `{}`", group.getName());
			GitCompanyEntity company;
			Optional<GitCompanyEntity> currentGitlabCompany =
					currentGitlabCompanies.stream().filter(g -> g.getName().equals(group.getName())).findFirst();

			if (!currentGitlabCompany.isPresent()) {
				logHelper.getLogger().debug("Saving new company `{}`", group.getName());
				company = new GitCompanyEntity();
				company.setName(group.getName());
				company.setGitAccount(gitAccount);
				company.getGitAccount().setGitProvider(GitProvider.GITLAB.getValue());
				gitCompany.setOrganization(gitAccount.getOrganization());
				gitCompanyRepository.save(company);
			} else {
				company = currentGitlabCompany.get();
			}
			logHelper.getLogger().debug("Adding company `{}` to user", company.getName());
			updatedGitlabCompanies.add(company);
			try {
				List<GitlabProject> projectList = gitlab.getGroupProjects(group);
				List<String> projects = projectList.stream().map(GitlabProject::getName).collect(Collectors.toList());
				company.setGitProjects(projects);
			} catch (IOException e) {
				logHelper.getLogger().error("Could not sync GitLab repositories for user `{}`: {}", gitAccount.getGitUser(), e.getMessage());
			}
		}

		gitAccount.setGitCompanies(updatedGitlabCompanies);
		watch.stop();
		logHelper.getLogger().info("Finished syncing user `{}` with GitLab in {} ms", gitAccount.getGitUser(), watch.getTotalTimeMillis());
		return gitAccount;
	}

	/**
	 * Create a GitLab repository and add the JHipster Bot as collaborator.
	 * @throws Exception 
	 */
//	@Async
	@Override
	public void createGitProviderRepository(GitAccountEntity gitAccount,String applicationConfiguration, 
			GitGenerationInfo info) throws Exception {
		StopWatch watch = new StopWatch();
		watch.start();
		Boolean upgrade = info.getGenerationInfo().getUpgrade();
		String applicationId = info.getGenerationInfo().getArtifactId();
		GitlabAPI gitlab = getConnection(gitAccount);

		try {
			if(upgrade)
			{
				logHelper.getLogger().info("Beginning to upgrade repository {} / {}", info.getGitCompany(), info.getRepositoryName());
				this.generatorService.generateGitApplication(gitAccount, applicationId, applicationConfiguration, info.getGitCompany(),
						info.getRepositoryName(), GitProvider.GITLAB, upgrade);
			}
			else
			{
				logHelper.getLogger().info("Beginning to create repository {} / {}", info.getGitCompany(), info.getRepositoryName());
				logHelper.getLogger().info(applicationId + " Creating GitLab repository");

				if (gitAccount.getGitUser().equals(info.getGitCompany())) {
					logHelper.getLogger().debug("Repository {} belongs to user {}", info.getRepositoryName(), info.getGitCompany());
					logHelper.getLogger().info("Creating repository {} / {}", info.getGitCompany(), info.getRepositoryName());
					gitlab.createProject(info.getRepositoryName());
					
//					gitlab.createProject("").setPublic(false);
					logHelper.getLogger().info(applicationId + "GitLab repository created!");
				} else {
					logHelper.getLogger().debug("Repository {} belongs to organization {}", info.getRepositoryName(), info.getGitCompany());
					logHelper.getLogger().info("Creating repository {} / {}", info.getGitCompany(), info.getRepositoryName());
					gitlab.createProjectForGroup(info.getRepositoryName(), gitlab.getGroup(info.getGitCompany()));//.setPublic(false);
					logHelper.getLogger().info(applicationId + " GitLab repository created!");
				}

				this.generatorService.generateGitApplication(gitAccount, applicationId, applicationConfiguration, info.getGitCompany(),
						info.getRepositoryName(), GitProvider.GITLAB, false);

				logHelper.getLogger().info(applicationId + "Generation finished");
			}
			
		} catch (Exception e) {
			logHelper.getLogger().info(applicationId + " Error during generation: " + e.getMessage());
			logHelper.getLogger().info(applicationId + " Generation failed");
			throw new Exception(" Error during generation: " + e.getMessage());
		}
		watch.stop();
	}

	@Override
	public int createPullRequest(GitAccountEntity gitAccount, String group, String repositoryName,
			String title, String branchName, String body) throws Exception {
		logHelper.getLogger().info("Creating Merge Request on repository {} / {}", group, repositoryName);
		GitlabAPI gitlab = getConnection(gitAccount);
		int number = gitlab.getProject(group, repositoryName).getId();
		GitlabMergeRequest mergeRequest = gitlab.createMergeRequest(number, branchName, "master", null, title);
		logHelper.getLogger().info("Merge Request created!");
		return mergeRequest.getIid();
	}

	@Override
	public boolean isConfigured() {
		UserEntity loggedInUser = userService.getUser();
		if(loggedInUser !=null && loggedInUser.getOrganization() !=null) {
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId("gitlab",true, loggedInUser.getOrganization().getId());
		//Optional<GitAccountEntity> user = userRepository.findOneByUserName(SecurityUtils.getCurrentUserLogin().orElse(null));
		
		return gitAccount !=null && gitAccount.getGitOAuthToken() != null;
		}
		else return false;
	}

	/**
	 * Connect to GitLab as the current logged in user.
	 */
	public GitlabAPI getConnection(GitAccountEntity gitAccount) throws Exception {
		logHelper.getLogger().debug("Authenticating user `{}` on GitLab", gitAccount.getGitUser());
		if (gitAccount.getGitOAuthToken() == null) {
			logHelper.getLogger().info("No GitLab token configured");
			throw new Exception("GitLab is not configured.");
		}
		

		try {
			GitlabAPI gitlab = GitlabAPI.connect(applicationProperties.getGitlab().getHost(), gitAccount.getGitOAuthToken(),
					TokenType.ACCESS_TOKEN);
			
			logHelper.getLogger().debug("User `{}` authenticated as `{}` on GitLab", gitAccount.getGitUser(), gitlab.getUser().getUsername());
			
			return gitlab;
			}catch(IOException e) {
				throw new Exception("GitLab is not configured.");
			}
		
	}

	/**
	 * Delete all the Gitlab groups.
	 */
	@Transactional
	public void deleteAllOrganizationsUser(GitAccountEntity gitAccount) {
		UserEntity loggedInUser = userService.getUser();
		logHelper.getLogger().debug("Request to delete all gitlab groups for gitAccount {}", gitAccount.getGitUser());
		gitCompanyRepository.deleteAllByGitAccountAndOrganization(gitAccount, loggedInUser.getOrganization());
		//	gitCompanyRepository.deleteAllByGitAccountAndGitProvider(gitAccount.getGitUser(), GitProvider.GITLAB.getValue());
	}
}
