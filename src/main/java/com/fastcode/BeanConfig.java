package com.fastcode;

import org.apache.tomcat.util.http.LegacyCookieProcessor;
import org.springframework.boot.web.client.RestTemplateBuilder;
import org.springframework.boot.web.embedded.tomcat.TomcatContextCustomizer;
import org.springframework.boot.web.embedded.tomcat.TomcatServletWebServerFactory;
import org.springframework.boot.web.server.WebServerFactoryCustomizer;
import org.apache.catalina.Context;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.client.RestTemplate;

import com.fastcode.codegen.FreeMarkerConfiguration;
import com.fastcode.git.service.ApplicationProperties;

@Configuration
public class BeanConfig {

	@Bean
	public static FreeMarkerConfiguration getFreeMarkerConfigBean() {
		return new FreeMarkerConfiguration();
	}
	
	@Bean 
	public static ApplicationProperties getApplicationPropertiesBean() {
		return new ApplicationProperties();
	}
	
	@Bean
	public RestTemplate restTemplate(RestTemplateBuilder builder) {
		return builder.build();
	}
	
	@Bean
	WebServerFactoryCustomizer<TomcatServletWebServerFactory> cookieProcessorCustomizer() {
	    return new WebServerFactoryCustomizer<TomcatServletWebServerFactory>() {

	        @Override
	        public void customize(TomcatServletWebServerFactory tomcatServletWebServerFactory) {
	            tomcatServletWebServerFactory.addContextCustomizers(new TomcatContextCustomizer() {
	                @Override
	                public void customize(Context context) {
	                    context.setCookieProcessor(new LegacyCookieProcessor());
	                }
	            });
	        }
	    };
	}

}
