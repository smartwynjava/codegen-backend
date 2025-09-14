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

package com.fastcode.restcontrollers;

import java.util.Collection;
import java.util.Map;
import java.util.Optional;

import javax.persistence.EntityNotFoundException;

import org.springframework.http.HttpEntity;
import org.eclipse.jdt.core.compiler.InvalidInputException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.client.RestTemplate;

import com.fastcode.application.apps.IAppsAppService;
import com.fastcode.application.apps.dto.GitGenerationInfo;
import com.fastcode.application.authorization.user.IUserAppService;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.GitCompanyEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.git.service.ApplicationProperties;
import com.fastcode.git.service.GeneratorService;
import com.fastcode.git.service.GithubService;
import com.fastcode.git.service.GitlabService;
import com.fastcode.git.service.dto.GitConfigurationDTO;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.security.SecurityUtils;

@RestController
@RequestMapping("/git")
@SuppressWarnings("rawtypes")
public class GitResource {

	@Autowired
    private LoggingHelper logHelper;

    private static final String GITHUB = "github";

    private static final String GITLAB = "gitlab";

    private final ApplicationProperties applicationProperties;

    private final IUserAppService userService;
    
    private final IAppsAppService appService;

    private final GithubService githubService;

    private final GitlabService gitlabService;

    public GitResource (ApplicationProperties applicationProperties,
                       IUserAppService userService,
                       IAppsAppService appService,
                       GithubService githubService,
                       GitlabService gitlabService, GeneratorService generatorService) {
        this.applicationProperties = applicationProperties;
        this.userService = userService;
        this.appService = appService;
        this.githubService = githubService;
        this.gitlabService = gitlabService;
    }

   
//    /**
//     * Handles the callback code returned by the OAuth2 authentication.
//     */
//    @RequestMapping(value = "/{gitProvider}/callback", method = RequestMethod.GET)
//    public RedirectView callback(@PathVariable String gitProvider, String code) {
//        switch (gitProvider.toLowerCase()) {
//            case GITHUB:
//                logHelper.getLogger().debug("GitHub callback received: {}", code);
//                return new RedirectView("/#/github/callback/" + code);
//            case GITLAB:
//                logHelper.getLogger().debug("GitHub callback received: {}", code);
//                return new RedirectView("/#/gitlab/callback/" + code);
//            default:
//                logHelper.getLogger().error("Unknown git provider : {}", gitProvider);
//                return null;
//        }
//    }

    /**
     * Saves the callback code returned by the OAuth2 authentication.
     */
    @PreAuthorize("hasAnyAuthority('CONFIGURE_GIT')")
    @RequestMapping(value = "/{gitProvider}/save-token", method = RequestMethod.POST)
    public ResponseEntity saveToken(@PathVariable String gitProvider, @RequestParam String code) {

        try {
            RestTemplate restTemplate = new RestTemplate();
            String url;
            GitProvider gitProviderEnum;
            GitAccessTokenRequest request = new GitAccessTokenRequest();
            switch (gitProvider.toLowerCase()) {
                case GITHUB:
                    url = applicationProperties.getGithub().getHost() + "/login/oauth/access_token";
                    gitProviderEnum = GitProvider.GITHUB;
                    request.setClient_id(applicationProperties.getGithub().getClientId());
                    request.setClient_secret(applicationProperties.getGithub().getClientSecret());
                    request.setCode(code);
                    break;
                case GITLAB:
                    url = applicationProperties.getGitlab().getHost() + "/oauth/token";
                    gitProviderEnum = GitProvider.GITLAB;
                    request.setClient_id(applicationProperties.getGitlab().getClientId());
                    request.setClient_secret(applicationProperties.getGitlab().getClientSecret());
                    request.setGrant_type("authorization_code");
                    request.setRedirect_uri(applicationProperties.getGitlab().getRedirectUri());
                    request.setCode(code);
                    break;
                default:
                    return new ResponseEntity<>("Unknown git provider: " + gitProvider, HttpStatus
                        .INTERNAL_SERVER_ERROR);
            }

            HttpHeaders headers = new HttpHeaders();
            headers.add("user-agent", "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/54.0.2840.99 Safari/537.36");
            HttpEntity<Map<String, Object>> entity = new HttpEntity(request, headers);
            ResponseEntity<GitAccessTokenResponse> response =
                restTemplate.postForEntity(url, entity, GitAccessTokenResponse.class);
            String access_token = response.getBody().getAccess_token();
            if(access_token !=null) {
            	this.userService.saveToken(access_token, gitProviderEnum);
            }
            else {
            	throw new Exception("OAuth2 token is null");
            }
        } catch (Exception e) {
            logHelper.getLogger().error("OAuth2 token could not saved: {}", e);
            return new ResponseEntity(HttpStatus.INTERNAL_SERVER_ERROR);
        }
        return new ResponseEntity<>(HttpStatus.CREATED);
    }

    public static class GitAccessTokenRequest {

        private String client_id;

        private String client_secret;

        private String code;

        private String grant_type;

        private String redirect_uri;

        public String getClient_id() {
            return client_id;
        }

        public void setClient_id(String client_id) {
            this.client_id = client_id;
        }

        public String getClient_secret() {
            return client_secret;
        }

        public void setClient_secret(String client_secret) {
            this.client_secret = client_secret;
        }

        public String getCode() {
            return code;
        }

        public void setCode(String code) {
            this.code = code;
        }

        public String getGrant_type() {
            return grant_type;
        }

        public void setGrant_type(String grantType) {
            this.grant_type = grantType;
        }

        public String getRedirect_uri() {
            return redirect_uri;
        }

        public void setRedirect_uri(String redirectUri) {
            this.redirect_uri = redirectUri;
        }

        @Override
        public String toString() {
            return "GitAccessTokenRequest{" +
                "client_id='" + client_id + '\'' +
                ", client_secret='" + client_secret + '\'' +
                ", code='" + code + '\'' +
                ", grant_type='" + grant_type + '\'' +
                ", redirectUri='" + redirect_uri + '\'' +
                '}';
        }
    }

    public static class GitAccessTokenResponse {

        private String access_token;

        public String getAccess_token() {
            return access_token;
        }

        public void setAccess_token(String access_token) {
            this.access_token = access_token;
        }
    }

    /**
     * Refresh Github data for the current user.
     */
    @PreAuthorize("hasAnyAuthority('CONFIGURE_GIT')")
    @RequestMapping(value = "/{gitProvider}/refresh", method = RequestMethod.POST)
    public ResponseEntity refreshGitProvider(@PathVariable String gitProvider) {
        logHelper.getLogger().info("Refreshing git provider");
        try {
            switch (gitProvider.toLowerCase()) {
                case GITHUB:
                    logHelper.getLogger().info("Refreshing GitHub.");
                    this.githubService.syncUserFromGitProvider(gitProvider);
                    break;
                case GITLAB:
                    logHelper.getLogger().info("Refreshing GitLab.");
                    this.gitlabService.syncUserFromGitProvider(gitProvider);
                    break;
                default:
                    return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Unknown git provider: " +
                        gitProvider);
            }
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            switch (gitProvider.toLowerCase()) {
                case GITHUB:
                    logHelper.getLogger().error("Could not refresh GitHub data for User `{}`: {}", SecurityUtils.getCurrentUserLogin(),
                        e);
                    return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("GitHub data could not be " +
                        "refreshed");
                case GITLAB:
                    logHelper.getLogger().error("Could not refresh GitLab data for User `{}`: {}", SecurityUtils.getCurrentUserLogin(),
                        e);
                    return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("GitLab data could not be " +
                        "refreshed");
                default:
                    return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body("Unknown git provider: " +
                        gitProvider);
            }
        }
    }

    /**
     * Get the current user's GitHub companies.
     */
    @RequestMapping(value = "/{gitProvider}/companies", method = RequestMethod.GET)
    public @ResponseBody ResponseEntity getUserCompanies(@PathVariable String gitProvider) {
        Optional<GitProvider> maybeGitProvider = GitProvider.getGitProviderByValue(gitProvider);
        if (!maybeGitProvider.isPresent()) {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        }
        Collection<GitCompanyEntity> organizations = this.userService.getOrganizations(maybeGitProvider.get());
        if (organizations ==null || organizations.size() == 0) {
            return new ResponseEntity<>(HttpStatus.NOT_FOUND);
        } else {
            return new ResponseEntity<>(organizations, HttpStatus.OK);
        }
    }

    /**
     * Get the projects belonging to an organization.
     */
	@RequestMapping(value = "/{gitProvider}/companies/{companyName}/projects", method = RequestMethod.GET)
    public ResponseEntity getOrganizationProjects(@PathVariable String gitProvider, @PathVariable String companyName) {
        Optional<GitProvider> maybeGitProvider = GitProvider.getGitProviderByValue(gitProvider);
        return maybeGitProvider.<ResponseEntity>map(gitProvider1 ->
            new ResponseEntity<>(this.userService.getProjects(companyName, gitProvider1), HttpStatus.OK)).orElseGet(() ->
                new ResponseEntity<>(HttpStatus.NOT_FOUND));
    }

	@RequestMapping(value = "/repositoryValidity", method = RequestMethod.POST)
    public ResponseEntity<Boolean> isRepositoryNameValid(@RequestBody GitGenerationInfo info) {
        Optional<GitProvider> maybeGitProvider = GitProvider.getGitProviderByValue(info.getGitProvider());
        Optional.ofNullable(!maybeGitProvider.isPresent()).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a git provider with name=%s", info.getGitProvider())));
    	
        UserEntity loggedInUser = userService.getUser();
        
		
		try {
			
			Boolean status = appService.checkIfRepositoryExists(info.getGitCompany(), info.getRepositoryName(), info.getGenerationInfo().getUpgrade(),maybeGitProvider.get(),loggedInUser.getOrganization().getId());
			return new ResponseEntity<>(status,HttpStatus.OK);
		} catch (InvalidInputException e) {
			return new ResponseEntity<>(false,HttpStatus.OK);
		}

    }
	
    @RequestMapping(value = "/config", method = RequestMethod.GET)
    public ResponseEntity getGitConfig() {
        GitConfigurationDTO result = new GitConfigurationDTO(
            githubService.getHost(),
            githubService.getClientId(),
            githubService.isEnabled(),
            gitlabService.getHost(),
            gitlabService.getRedirectUri(),
            gitlabService.getClientId(),
            gitlabService.isEnabled(),
            githubService.isConfigured(),
            gitlabService.isConfigured());

        this.logHelper.getLogger().debug("Git configuration : {}", result);

        return new ResponseEntity<>(result, HttpStatus.OK);
    }
    
    @PreAuthorize("hasAnyAuthority('CONFIGURE_GIT')")
    @ResponseStatus(value = HttpStatus.NO_CONTENT)
    @RequestMapping(value = "/{gitProvider}/removeConfig", method = RequestMethod.DELETE)
    public void removeGitConfig(@PathVariable String gitProvider) {
    	 Optional<GitProvider> maybeGitProvider = GitProvider.getGitProviderByValue(gitProvider);
         Optional.ofNullable(!maybeGitProvider.isPresent()).orElseThrow(() -> new EntityNotFoundException(String.format("There does not exist a git provider with name=%s", gitProvider)));
     	
         this.userService.removeGitConfig(maybeGitProvider.get());

      //  this.logHelper.getLogger().debug("Git configuration : {}", result);

      //  return new ResponseEntity<>(result, HttpStatus.OK);
    }
    


}
