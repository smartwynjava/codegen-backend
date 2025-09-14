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

import java.io.File;
import java.io.IOException;
import java.net.URISyntaxException;
import java.util.List;
import java.util.Set;

import org.apache.commons.io.FileUtils;
import org.eclipse.jgit.api.Git;
import org.eclipse.jgit.api.RemoteAddCommand;
import org.eclipse.jgit.api.errors.GitAPIException;
import org.eclipse.jgit.transport.*;
import org.gitlab.api.GitlabAPI;
import org.gitlab.api.models.GitlabAccessLevel;
import org.gitlab.api.models.GitlabProject;
import org.gitlab.api.models.GitlabProjectMember;
import org.gitlab.api.models.GitlabUser;
import org.kohsuke.github.GHRepository;
import org.kohsuke.github.GitHub;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.data.domain.Pageable;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import com.fastcode.application.apps.dto.GitGenerationInfo;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.workspace.WorkspaceAppService;
import com.fastcode.commons.application.OffsetBasedPageRequest;
import com.fastcode.codegen.CommandUtils;
import com.fastcode.codegen.GitRepositoryManager;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.git.service.interfaces.IGitAccountRepository;

@Service
public class GitService {

	@Autowired
	private LoggingHelper logHelper;

	private final ApplicationProperties applicationProperties;

	@Autowired
	@Lazy
	private WorkspaceAppService _workspaceAppService;

	@Autowired
	@Lazy
	private IGitAccountRepository gitAccountRepository;

	@Autowired 
	@Lazy
	private GithubService _githubService;

	@Autowired
	@Lazy
	private GitlabService _gitlabService;

	@Autowired
	private GitRepositoryManager gitRepositoryManager;
	
	@Autowired
	private CommandUtils commandUtils;

	public GitService(ApplicationProperties applicationProperties) {
		this.applicationProperties = applicationProperties;
	}

	public void pushNewApplicationToGit(GitAccountEntity gitAccount, String workingDirPath, String organization, String applicationName,
			GitProvider gitProvider, Boolean upgrade) throws Exception {

		File workingDir = new File(workingDirPath);
		logHelper.getLogger().info("Create Git repository for {}", workingDir);
		try {
			Git git = Git.init().setDirectory(workingDir).call();

			//		addAllFilesToRepository(git, workingDir);
			//		commit(git, workingDir, "Initial application generation by Fastcode");

			logHelper.getLogger().debug("Adding remote repository {} / {}", organization, applicationName);
			URIish urIish = null;

			if (gitProvider.equals(GitProvider.GITHUB)) {

				urIish = new URIish(applicationProperties.getGithub().getHost() + "/" + organization + "/" +
						applicationName + ".git");

			} else if (gitProvider.equals(GitProvider.GITLAB)) {
				urIish = new URIish(applicationProperties.getGitlab().getHost() + "/" + organization + "/" +
						applicationName + ".git").setPass(gitAccount.getGitOAuthToken());
			}

			RemoteAddCommand remoteAddCommand = git.remoteAdd();
			remoteAddCommand.setName("origin");
			remoteAddCommand.setUri(urIish);

			remoteAddCommand.call();
			
			if(upgrade) {
				gitRepositoryManager.setDestinationPath(workingDirPath);
				String command = "git diff --name-only --diff-filter=U";
				String result = commandUtils.runProcess(command, workingDirPath);
				if(result != null && !result.isEmpty()) {
					gitRepositoryManager.abortMerge();
					// push source branch
					this.push(git, workingDir, gitAccount, organization, applicationName, gitProvider);
					
					gitRepositoryManager.checkoutUpgradeBranch();
					// push upgrade branch
					this.push(git, workingDir, gitAccount, organization, applicationName, gitProvider);
					
				} else {
					this.push(git, workingDir, gitAccount, organization, applicationName, gitProvider);
				}
			} else {
				this.push(git, workingDir, gitAccount, organization, applicationName, gitProvider);
			}

			logHelper.getLogger().debug("Repository successfully pushed!");
			
		} catch (Exception e) {
			throw new Exception("Error while pushing application to git : " + e.getMessage());
		}

	}

	public void addAllFilesToRepository(Git git, File workingDir) throws GitAPIException {
		logHelper.getLogger().debug("Adding all files to repository {}", workingDir);
		git.add()
		.addFilepattern(".")
		.call();
	}

	public void commit(Git git, File workingDir, String message) throws GitAPIException {
		logHelper.getLogger().debug("Commiting all files to repository {}", workingDir);
		git.commit()
		.setCommitter("FastCode Bot", "musman@nfinityllc.com")
		.setMessage(message)
		.call();
	}

	public void push(Git git, File workingDir, GitAccountEntity gitAccount, String organization, String applicationName, GitProvider
			gitProvider) throws
	GitAPIException {
		logHelper.getLogger().info("Pushing {} to {} / {}", workingDir, gitAccount, organization, applicationName);
		git.push().setCredentialsProvider(getCredentialProvider(gitAccount, gitProvider)).call();
	}

//	public Git cloneRepository(GitAccountEntity gitAccount, File workingDir, String organization, String applicationName, GitProvider
//			gitProvider)
//					throws GitAPIException {
//
//		logHelper.getLogger().debug("Cloning repository {} / {}", organization, applicationName);
//
//		Git git = null;
//		if (gitProvider.equals(GitProvider.GITLAB)) {
//			git = Git.cloneRepository()
//					.setURI(applicationProperties.getGitlab().getHost() + "/" + organization + "/" + applicationName + "" +
//							".git")
//					.setDirectory(workingDir)
//					.setCredentialsProvider(getCredentialProvider(gitAccount, gitProvider))
//					.setCloneAllBranches(false)
//					.call();
//		} else if (gitProvider.equals(GitProvider.GITHUB)) {
//			git = Git.cloneRepository()
//					.setURI(applicationProperties.getGithub().getHost() + "/" + organization + "/" + applicationName + ".git")
//					.setDirectory(workingDir)
//					.setCredentialsProvider(getCredentialProvider(gitAccount, gitProvider))
//					.setCloneAllBranches(false)
//					.call();
//		}
//
//		logHelper.getLogger().debug("Repository successfully cloned");
//		return git;
//	}

//	public void createBranch(Git git, String branchName) throws GitAPIException {
//		git.checkout()
//		.setName(branchName)
//		.setCreateBranch(true)
//		.call();
//
//		logHelper.getLogger().debug("Branch successfully created");
//	}

	/**
	 * If a generation failed, it could have left a non-empty directory.
	 */
	@Scheduled(fixedDelay = 60_000L)
	public void cleanUpOldApplications() {
		File workingDir = new File(applicationProperties.getTmpFolder() + "/jhipster/applications/");
		if (workingDir.exists()) {
			File[] files = workingDir.listFiles();
			Long tenMinutesAgo = System.currentTimeMillis() - (10 * 60_000);
			for (File file : files) {
				if (file.lastModified() < tenMinutesAgo) {
					logHelper.getLogger().info("Removing directory '{}'", file.getAbsolutePath());
					FileUtils.deleteQuietly(file);
				}
			}
		}
	}

	public void cleanUpDirectory(File workingDir) throws IOException {
		logHelper.getLogger().debug("Cleaning up directory {}", workingDir);
		FileUtils.deleteDirectory(workingDir);
	}

	private CredentialsProvider getCredentialProvider(GitAccountEntity gitAccount, GitProvider gitProvider) {
		if (gitProvider.equals(GitProvider.GITHUB)) {
			return new UsernamePasswordCredentialsProvider(gitAccount.getGitUser(),
					gitAccount.getGitOAuthToken());
		} else if (gitProvider.equals(GitProvider.GITLAB)) {
			return new UsernamePasswordCredentialsProvider("oauth2",
					gitAccount.getGitOAuthToken());
		}
		return null;
	}


	public void addUserAsCollaborator(GitAccountEntity gitAccount, GitGenerationInfo info) throws Exception
	{
		Pageable pageable = new OffsetBasedPageRequest(0, 1000000);
		List<FindUserByIdOutput> usersList = _workspaceAppService.getWorkspaceUserList(info.getGenerationInfo().getWorkspaceId(),info.getGenerationInfo().getTenantId(),"", pageable);

		try {
			if(info.getGitProvider().equals(GitProvider.GITHUB.getValue()))
			{
				GitHub gitHub = _githubService.getConnection(gitAccount);
				GHRepository gr = gitHub.getRepository(info.getGitCompany()+ "/" + info.getRepositoryName());
				for(FindUserByIdOutput user : usersList) {
					GitAccountEntity collaboratorAccount = gitAccountRepository.findByUserIdAndProviderNameAndTenantId(user.getId(),GitProvider.GITHUB.getValue(), gitAccount.getOrganization().getId());
					if(collaboratorAccount !=null) {
						Set<String> members = gr.getCollaboratorNames();
						if(!members.contains(collaboratorAccount.getGitUser())) {
							gr.addCollaborators(gitHub.getUser(collaboratorAccount.getGitUser()));
						}
					}

				}
			}
			else if(info.getGitProvider().equals(GitProvider.GITLAB.getValue()))
			{
				GitlabAPI gitlab = _gitlabService.getConnection(gitAccount);
				GitlabProject gr = gitlab.getProject(info.getGitCompany(),info.getRepositoryName());

				for(FindUserByIdOutput user : usersList) {
					GitAccountEntity collaboratorAccount = gitAccountRepository.findByUserIdAndProviderNameAndTenantId(user.getId(),GitProvider.GITLAB.getValue(), gitAccount.getOrganization().getId());
					if(collaboratorAccount !=null) {
						List<GitlabUser> users = gitlab.findUsers(collaboratorAccount.getGitUser());  
						if(!users.isEmpty()) {
							List<GitlabProjectMember> members= gitlab.getProjectMembers(gr);
							Boolean isAlreadyMemeber =false;
							for(GitlabProjectMember m : members)
							{
								if (m.getUsername().equals(collaboratorAccount.getGitUser()))
									isAlreadyMemeber =true;
							}

							if(!isAlreadyMemeber)
								gitlab.addProjectMember(gr,users.get(0),GitlabAccessLevel.Developer);

						}
					}

				}

			}
		} catch (IOException e) {
			logHelper.getLogger().info(info.getGenerationInfo().getArtifactId() + " Generation failed");
			logHelper.getLogger().info("Unable to add user as collaborator");
			throw new Exception(e.getMessage());
		}

	}

	public void removeUserAsCollaboratorByUserId(GitAccountEntity gitAccount, Long userId, String gitCompany, String gitProvider, String repositoryName) throws Exception
	{
		if(gitProvider.equalsIgnoreCase(GitProvider.GITHUB.getValue()))
		{
			GitHub gitHub = _githubService.getConnection(gitAccount);
			GHRepository gr = gitHub.getRepository(gitCompany + "/" + repositoryName);
			GitAccountEntity collaboratorAccount = gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITHUB.getValue(), gitAccount.getOrganization().getId());
			if(collaboratorAccount !=null) {
				Set<String> members = gr.getCollaboratorNames();
				if(members.contains(collaboratorAccount.getGitUser())) {
					gr.removeCollaborators(gitHub.getUser(collaboratorAccount.getGitUser()));
				}
			}
		}

		else if(gitProvider.equalsIgnoreCase(GitProvider.GITLAB.getValue()))
		{
			GitlabAPI gitlab = _gitlabService.getConnection(gitAccount);
			GitlabProject gr = gitlab.getProject(gitCompany,repositoryName);

			GitAccountEntity collaboratorAccount = gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITLAB.getValue(), gitAccount.getOrganization().getId());
			if(collaboratorAccount !=null) {
				List<GitlabUser> users = gitlab.findUsers(collaboratorAccount.getGitUser());  
				if(!users.isEmpty()) {
					List<GitlabProjectMember> members= gitlab.getProjectMembers(gr);
					Boolean isAlreadyMemeber = false ;
					for(GitlabProjectMember m : members)
					{
						if (m.getUsername().equals(collaboratorAccount.getGitUser()))
							isAlreadyMemeber =true;
					}

					if(isAlreadyMemeber)
						gitlab.deleteProjectMember(gr, users.get(0));

				}
			}

		}
	}

	public void addUserAsCollaboratorByUserId(GitAccountEntity gitAccount, Long userId, String gitCompany, String gitProvider, String repositoryName) throws Exception
	{
		if(gitProvider.equalsIgnoreCase(GitProvider.GITHUB.getValue()))
		{
			GitHub gitHub = _githubService.getConnection(gitAccount);
			GHRepository gr = gitHub.getRepository(gitCompany + "/" + repositoryName);
			GitAccountEntity collaboratorAccount = gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITHUB.getValue(), gitAccount.getOrganization().getId());
			if(collaboratorAccount !=null) {
				Set<String> members = gr.getCollaboratorNames();
				if(!members.contains(collaboratorAccount.getGitUser())) {
					gr.addCollaborators(gitHub.getUser(collaboratorAccount.getGitUser()));
				}
			}
		}

		else if(gitProvider.equalsIgnoreCase(GitProvider.GITLAB.getValue()))
		{
			GitlabAPI gitlab = _gitlabService.getConnection(gitAccount);
			GitlabProject gr = gitlab.getProject(gitCompany,repositoryName);

			GitAccountEntity collaboratorAccount = gitAccountRepository.findByUserIdAndProviderNameAndTenantId(userId,GitProvider.GITLAB.getValue(), gitAccount.getOrganization().getId());
			if(collaboratorAccount !=null) {
				List<GitlabUser> users = gitlab.findUsers(collaboratorAccount.getGitUser());  
				if(!users.isEmpty()) {
					List<GitlabProjectMember> members= gitlab.getProjectMembers(gr);
					Boolean isAlreadyMemeber = false ;
					for(GitlabProjectMember m : members)
					{
						if (m.getUsername().equals(collaboratorAccount.getGitUser()))
							isAlreadyMemeber =true;
					}

					if(!isAlreadyMemeber)
						gitlab.addProjectMember(gr, users.get(0),GitlabAccessLevel.Developer);

				}
			}

		}
	}


}
