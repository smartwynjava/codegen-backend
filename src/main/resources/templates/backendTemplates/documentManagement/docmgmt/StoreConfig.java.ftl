 package [=DocmgmtPackageName];
 
import org.springframework.context.annotation.Configuration;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
 
 @Configuration
 @EnableJpaRepositories(basePackages = {"[=DocmgmtPackageName]", "org.springframework.versions"})
 public class StoreConfig {
    
 }