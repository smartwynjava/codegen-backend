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
package com.fastcode.git.service.interfaces;

import org.springframework.stereotype.Service;

import com.fastcode.application.apps.dto.GitGenerationInfo;
import com.fastcode.application.task.dto.UpdateTaskInput;
import com.fastcode.domain.model.GitAccountEntity;

@Service
public interface IGitProviderService {

    boolean isEnabled();

    String getHost();

    String getClientId();

    void syncUserFromGitProvider(String gitProvider) throws Exception;

    GitAccountEntity getSyncedUserFromGitProvider(GitAccountEntity gitAccount) throws Exception;

    void createGitProviderRepository(GitAccountEntity gitAccount, String applicationConfiguration, GitGenerationInfo info) throws Exception;

    int createPullRequest(GitAccountEntity gitAccount, String organization, String applicationName,
        String title, String branchName, String body) throws Exception;

    boolean isConfigured();
    
    void deleteGitRepository(String repositoryName, String companyName, String gitProvider) throws Exception;

}
