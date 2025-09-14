package [=PackageName];

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;

@SpringBootApplication
@EnableJpaRepositories(basePackages = {"[=PackageName]"<#if EmailApi?? && DocumentApi??><#if EmailApi || DocumentApi>,"org.springframework.versions"</#if></#if>})
public class [=AppName?cap_first]Application {

	public static void main(String[] args) {
		SpringApplication.run([=AppName?cap_first]Application.class, args);
	}

}
