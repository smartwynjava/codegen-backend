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

import org.kohsuke.github.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StopWatch;

import com.fastcode.application.apps.dto.GitGenerationInfo;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.codegen.GitRepositoryManager;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.git.service.interfaces.IGitAccountRepository;
import com.fastcode.git.service.interfaces.IGitCompanyRepository;
import com.fastcode.git.service.interfaces.IGitProviderService;

@Service
public class GithubService implements IGitProviderService {

	@Autowired
	private GeneratorService generatorService;

	@Autowired
	private ApplicationProperties applicationProperties;

	@Autowired
	private IGitCompanyRepository gitCompanyRepository;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private IGitAccountRepository gitAccountRepository;

	@Autowired
	private GitRepositoryManager gitRepositoryManager;

	@Autowired
	@Lazy
	private IUserAppService userService;



	@PostConstruct
	public void init() {
		if (isEnabled()) {
			if (this.applicationProperties.getGithub().getHost().equals("https://github.com")) {
				logHelper.getLogger().warn("Fastcode Online is configured to work on the public GitHub instance at https://github.com");

			} else {
				logHelper.getLogger().warn("Fastcode Online is configured to work on a private GitHub instance at {}", this.applicationProperties.getGithub().getHost());

			}
		}
	}

	@Override
	public boolean isEnabled() {
		return
				this.applicationProperties.getGithub().getClientId() != null &&
				this.applicationProperties.getGithub().getClientSecret() != null;
	}

	@Override
	public String getHost() {
		return applicationProperties.getGithub().getHost();
	}

	@Override
	public String getClientId() { return applicationProperties.getGithub().getClientId(); }

	@Transactional
	@Override
	public void deleteGitRepository(String repositoryName,String companyName, String gitProvider) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitProvider,true, loggedInUser.getOrganization().getId());
		if(gitAccount !=null) {
			GitHub gitHub = this.getConnection(gitAccount);

			GHRepository repo = gitHub.getRepository(companyName + "/" + repositoryName);
			if(repo == null) {
				throw new Exception("Repository does not exists");
			}
			repo.delete();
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

	/**
	 * Sync User data from GitHub.
	 */
	@Transactional
	@Override
	public void syncUserFromGitProvider(String gitProvider) throws Exception {
		UserEntity loggedInUser = userService.getUser();
		GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId(gitProvider,true, loggedInUser.getOrganization().getId());
		//Optional<UserEntity> user = userRepository.findOneByUserName(SecurityUtils.getCurrentUserLogin().orElse(null));
		if (gitAccount !=null) {
			this.getSyncedUserFromGitProvider(gitAccount); 
		} else {
			logHelper.getLogger().info("No gitAccount was found to sync with GitHub");
		}
	}

	/**
	 * Sync User data from GitHub.
	 */
	@Transactional
	@Override
	public GitAccountEntity getSyncedUserFromGitProvider(GitAccountEntity gitAccount) throws Exception {
		logHelper.getLogger().info("Syncing user `{}` with GitHub...", gitAccount.getGitUser());
		StopWatch watch = new StopWatch();
		watch.start();
		GitHub gitHub = this.getConnection(gitAccount);

		GHMyself ghMyself = gitHub.getMyself();
		String githubLogin = ghMyself.getLogin();
		gitAccount.setGitUser(ghMyself.getLogin());
		gitAccount.setGitEmail(ghMyself.getEmail());
		gitAccount.setIsCompanyAccount(true);
		//	gitAccount.setGithubCompany(ghMyself.getCompany());
		//	gitAccount.setGithubLocation(ghMyself.getLocation());

		Set<GitCompanyEntity> currentGithubCompanies = gitAccount.getGitCompanies();
		if(currentGithubCompanies == null) {
			currentGithubCompanies  = new HashSet<>();
		}

		currentGithubCompanies =	currentGithubCompanies.stream().filter(c -> c.getGitAccount().getGitProvider().equals(GitProvider.GITHUB.getValue())).collect(Collectors.toSet());

		Set<GitCompanyEntity> updatedGithubCompanies = new HashSet<>();

		// Sync the projects from the user's companies
		Map<String, GHOrganization> githubOrganizations = gitHub.getMyOrganizations();
		for (String githubOrganizationName : githubOrganizations.keySet()) {
			logHelper.getLogger().debug("Syncing company `{}`", githubOrganizationName);
			GitCompanyEntity company;
			// Create company if it does not already exist
			Optional<GitCompanyEntity> currentGitHubOrganization =
					currentGithubCompanies.stream().filter(g -> g.getName().equals(githubOrganizationName)).findFirst();

			if (!currentGitHubOrganization.isPresent()) {
				logHelper.getLogger().debug("Saving new company `{}`", githubOrganizationName);
				company = new GitCompanyEntity();
				company.setName(githubOrganizationName);
				company.setGitAccount(gitAccount);
				company.getGitAccount().setGitProvider(GitProvider.GITHUB.getValue());
				company.setOrganization(gitAccount.getOrganization());
				company = gitCompanyRepository.save(company);
			} else {
				company = currentGitHubOrganization.get();
			}
			logHelper.getLogger().debug("Adding company `{}` to user", company.getName());
			updatedGithubCompanies.add(company);
			company.setGitProjects(new ArrayList<>(githubOrganizations.get(githubOrganizationName).getRepositories().keySet()));
		}

		gitAccount.setGitCompanies(updatedGithubCompanies);
		List<String> organizationsProjects = updatedGithubCompanies.stream()
				.filter(o ->
				o.getGitAccount().getGitProvider().equals("github") && !o.getName().equals(githubLogin))
				.flatMap(o ->
				o.getGitProjects().stream())
				.collect(Collectors.toList());

		// Sync the current user's projects
		logHelper.getLogger().debug("Syncing user's projects");
		GitCompanyEntity company;
		if (currentGithubCompanies.stream().noneMatch(g -> g.getName().equals(ghMyself.getLogin()))) {
			company = new GitCompanyEntity();
			company.setName(githubLogin);
			company.setGitAccount(gitAccount);
			company.getGitAccount().setGitProvider(GitProvider.GITHUB.getValue());
			company.setOrganization(gitAccount.getOrganization());
			company = gitCompanyRepository.save(company);
		} else {
			company = currentGithubCompanies.stream()
					.filter(g -> g.getName().equals(ghMyself.getLogin()))
					.findFirst()
					.orElseThrow(Exception::new);
		}
		try {
			List<String> ownedProjects = gitHub.getMyself().getAllRepositories().entrySet().stream()
					.filter(entry ->
					organizationsProjects.stream()
					.noneMatch(p ->
					p.equals(entry.getKey())))
					.map(Map.Entry::getKey)
					.collect(Collectors.toList());
			company.setGitProjects(ownedProjects);
		} catch (IOException e) {
			logHelper.getLogger().error("Could not sync GitHub repositories for user `{}`: {}", gitAccount.getGitUser(), e.getMessage());
		}
		return gitAccount;
	}

	/**
	 * Create a GitHub repository and add the JHipster Bot as collaborator.
	 * @throws Exception 
	 */
	//@Async
	@Override
	public void createGitProviderRepository(GitAccountEntity gitAccount, String applicationConfiguration, GitGenerationInfo info) throws Exception {
		StopWatch watch = new StopWatch();
		watch.start();
		Boolean upgrade = info.getGenerationInfo().getUpgrade();
		String applicationId = info.getGenerationInfo().getArtifactId();
		//		try {
		GitHub gitHub;
		try {
			gitHub = getConnection(gitAccount);
		} catch (Exception e) {
			throw new Exception("Error while establishing git connection : " + e.getMessage());
		}
		if(upgrade)
		{
			logHelper.getLogger().info("Beginning to update repository {} / {}", info.getGitCompany(), info.getRepositoryName());
			this.generatorService.generateGitApplication(gitAccount, applicationId, applicationConfiguration, info.getGitCompany(),
					info.getRepositoryName(), GitProvider.GITHUB, upgrade);

			logHelper.getLogger().info(info.getRepositoryName() + " Generation finished");
		}
		else
		{
			logHelper.getLogger().info("Beginning to create repository {} / {}", info.getGitCompany(), info.getRepositoryName());
			logHelper.getLogger().info(info.getRepositoryName() + " Creating GitHub repository");

			GHCreateRepositoryBuilder builder;
			try {
				if (gitAccount.getGitUser().equals(info.getGitCompany())) {
					logHelper.getLogger().debug("Repository {} belongs to user {}", info.getRepositoryName(),info.getGitCompany());
					builder = gitHub.createRepository(info.getRepositoryName()).private_(true);

				} else {
					logHelper.getLogger().debug("Repository {} belongs to organization {}", info.getRepositoryName(),info.getGitCompany());
					builder = gitHub.getOrganization(info.getGitCompany()).createRepository(info.getRepositoryName());

				}
				logHelper.getLogger().info("Creating repository {} / {}", info.getGitCompany(),info.getRepositoryName());
				builder.create();
				logHelper.getLogger().info(info.getRepositoryName() + " GitHub repository created!");
			} catch (IOException e) {
				throw new Exception("Error while creating git repository : " + e.getMessage());
			}
			this.generatorService.generateGitApplication(gitAccount, applicationId, applicationConfiguration, info.getGitCompany(),
					info.getRepositoryName(), GitProvider.GITHUB, false);

			logHelper.getLogger().info(info.getRepositoryName() + " Generation finished");

		}
		//		} catch (Exception e )
		//		{
		//			logHelper.getLogger().info(applicationId + " Error during generation: " + e.getMessage());
		//			logHelper.getLogger().info(applicationId + " Generation failed");
		//			throw new Exception(e.getMessage());
		//		}

		watch.stop();
	}

	public int createPullRequest(GitAccountEntity gitAccount, String organization, String repositoryName,
			String title, String branchName, String body) throws Exception {

		logHelper.getLogger().info("Creating Pull Request on repository {} / {}", organization, repositoryName);

		GitHub gitHub = this.getConnection(gitAccount);
		int number = gitHub.getRepository(organization + "/" + repositoryName)
				.createPullRequest(title, gitRepositoryManager.getUpgradeBranchName(), branchName, body)
				.getNumber();

		logHelper.getLogger().info("Pull Request created!");
		return number;
	}

	@Override
	public boolean isConfigured() {
		UserEntity loggedInUser = userService.getUser();
		if(loggedInUser !=null && loggedInUser.getOrganization() !=null) {
			GitAccountEntity gitAccount = gitAccountRepository.findByProviderNameAndCompanyAccountAndTenantId("github",true, loggedInUser.getOrganization().getId());
			//Optional<UserEntity> user = userRepository.findOneByUserName(SecurityUtils.getCurrentUserLogin().orElse(null));

			return gitAccount !=null && gitAccount.getGitOAuthToken() != null;
		}
		else return false;
	}

	/**
	 * Connect to GitHub as the current logged in user.
	 */
	public GitHub getConnection(GitAccountEntity gitAccount) throws Exception {
		logHelper.getLogger().debug("Authenticating as User `{}`", gitAccount.getGitUser());

		if (gitAccount.getGitOAuthToken() == null) {
			logHelper.getLogger().info("No GitHub token configured");
			throw new Exception("GitHub is not configured.");
		}

		try {
			GitHub github = GitHub.connectUsingOAuth(gitAccount.getGitOAuthToken());
			return github;
		}catch(IOException e) {
			throw new Exception("GitHub is not configured.");
		}

	}

	/**
	 *  Delete all the github organizations.
	 *
	 */
	@Transactional
	public void deleteAllOrganizationsUser(GitAccountEntity gitAccount) {
		UserEntity loggedInUser = userService.getUser();
		logHelper.getLogger().debug("Request to delete all github organizations for user {}", gitAccount.getGitUser());
		//GitAccountEntity account=gitAccountRepository.findById(user.getId(), GitProvider.GITHUB.getValue());
		//	gitCompanyRepository.deleteAllByGitAccountAndGitProvider(user.getUserName(), GitProvider.GITHUB.getValue());
		gitCompanyRepository.deleteAllByGitAccountAndOrganization(gitAccount, loggedInUser.getOrganization());
	}
}
