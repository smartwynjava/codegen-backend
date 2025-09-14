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

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

@Component
@ConfigurationProperties(prefix = "application", ignoreUnknownFields = false)
public class ApplicationProperties {

    private JhipsterCmd jhipsterCmd = new JhipsterCmd();

    private final Github github = new Github();

    private final Gitlab gitlab = new Gitlab();

    private final Mail mail = new Mail();

    private String tmpFolder = "/tmp";

    public JhipsterCmd getJhipsterCmd() {
        return jhipsterCmd;
    }

    public void setJhipsterCmd(JhipsterCmd jhipsterCmd) {
        this.jhipsterCmd = jhipsterCmd;
    }

    public String getTmpFolder() {
        return tmpFolder;
    }

    public void setTmpFolder(String tmpFolder) {
        this.tmpFolder = tmpFolder;
    }

    public Github getGithub() {
        return github;
    }

    public Gitlab getGitlab() {
        return gitlab;
    }

    public Mail getMail() {
        return mail;
    }

    public static class JhipsterCmd {
        private String cmd = "jhipster";
        private Integer timeout = 120;

        public String getCmd() {
            return cmd;
        }

        public void setCmd(String cmd) {
            this.cmd = cmd;
        }

        public Integer getTimeout() {
            return timeout;
        }

        public void setTimeout(Integer timeout) {
            this.timeout = timeout;
        }
    }

    public static class Github {
    	 private String clientId = "46646a185affe59a847c";
         private String clientSecret = "c442b120bcb6313311ec26389244a1fb85168513";
//         private String clientId = "624f951a9ec15c3513c8";
//         private String clientSecret = "81ac867c4c6361907f5547240840cd685654e965";
         private String jhipsterBotOauthToken = "aca3bba4628fa0f07b0dd2e48112f503640b8188";
        private String host = "https://github.com";
        
        public String getClientId() {
            return clientId;
        }

        public void setClientId(String clientId) {
            this.clientId = clientId;
        }

        public String getClientSecret() {
            return clientSecret;
        }

        public void setClientSecret(String clientSecret) {
            this.clientSecret = clientSecret;
        }

        public String getHost() {
            return host;
        }

        public void setHost(String host) {
            this.host = host;
        }

        public String getJhipsterBotOauthToken() {
            return jhipsterBotOauthToken;
        }

        public void setJhipsterBotOauthToken(String jhipsterBotOauthToken) {
            this.jhipsterBotOauthToken = jhipsterBotOauthToken;
        }
    }

    public static class Gitlab {

        private String clientId = "7bc9c0e835df6f5cda24572cefa904688f535f991a7d48889495b6a8c854e492";
        private String clientSecret = "e581a390203aa2fce03f7fb394c3a4326ff4dcfb5e7861114687766b8dad447d";
        private String host = "https://gitlab.com";
        private String redirectUri = "https://127.0.0.1:4600/fastcode/gitlab/callback";

        public String getClientId() {
            return clientId;
        }

        public void setClientId(String clientId) {
            this.clientId = clientId;
        }

        public String getClientSecret() {
            return clientSecret;
        }

        public void setClientSecret(String clientSecret) {
            this.clientSecret = clientSecret;
        }

        public String getHost() {
            return host;
        }

        public void setHost(String host) {
            this.host = host;
        }

        public String getRedirectUri() {
            return redirectUri;
        }

        public void setRedirectUri(String redirectUri) {
            this.redirectUri = redirectUri;
        }
    }

    public static class Mail {

        public boolean enable;

        public void setEnable(boolean enable) {
            this.enable = enable;
        }

        public boolean isEnable() {
            return enable;
        }
    }

}
