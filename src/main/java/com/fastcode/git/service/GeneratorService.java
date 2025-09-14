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

import java.io.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.util.StopWatch;
import org.zeroturnaround.zip.ZipUtil;

import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.git.service.enums.GitProvider;

@Service
public class GeneratorService {

    @Autowired
    private GitService gitService;

    @Autowired
    private LoggingHelper logHelper;

    public String generateZippedApplication(Long applicationId, String destination) throws IOException {
        StopWatch watch = new StopWatch();
        watch.start();
        File workingDir = new File(destination);
        this.zipResult(workingDir);
        watch.stop();
        logHelper.getLogger().info("Zipped application generated in {} ms", watch.getTotalTimeMillis());
        return workingDir + ".zip";
    }

    public void generateGitApplication(GitAccountEntity gitAccount, String applicationId,
        String applicationConfiguration, String githubOrganization, String repositoryName,
        GitProvider gitProvider, Boolean upgrade) throws Exception {
    	File workingDir = new File(applicationConfiguration);
    	logHelper.getLogger().info(applicationId + " Pushing the application to the Git remote repository");
//    	if(upgrade)
//    	{
//    	gitRepositoryManager.setDestinationPath(applicationConfiguration);
//    	gitRepositoryManager.createUpgradeBranch();
//    	}
    
        this.gitService.pushNewApplicationToGit(gitAccount, applicationConfiguration, githubOrganization, repositoryName, gitProvider, upgrade);
        
        logHelper.getLogger().info(applicationId + " Application successfully pushed!");
        
//        this.gitService.cleanUpDirectory(workingDir);
    }

//    private File generateApplication(String applicationId, String destPath) throws IOException {
//     //   File workingDir = new File(applicationProperties.getTmpFolder() + "/jhipster/applications/" + applicationId);
//        
//    	File workingDir = new File(destPath);
//    	FileUtils.forceMkdir(workingDir);
//      
//        this.jHipsterService.generateApplication(applicationId, workingDir);
//        logHelper.getLogger().info("Application generated");
//        return workingDir;
//    }

//    private void generateYoRc(String applicationId, File workingDir, String applicationConfiguration)
//        throws IOException {
//
//        this.logsService.addLog(applicationId, "Creating `.yo-rc.json` file");
//        try {
//            PrintWriter writer = new PrintWriter(workingDir + "/.yo-rc.json", "UTF-8");
//            writer.print(applicationConfiguration);
//            writer.close();
//        } catch (IOException ioe) {
//            log.error("Error creating file .yo-rc.json", ioe);
//            throw ioe;
//        }
//    }

    private void zipResult(File workingDir) {
        ZipUtil.pack(workingDir, new File(workingDir + ".zip"));
    }
}
