package [=PackageName].security;

<#if AuthenticationType != "none">
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;
import org.springframework.transaction.annotation.EnableTransactionManagement;
</#if>
<#if AuthenticationType == "database">
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
</#if>
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
<#if AuthenticationType != "none">
@EnableTransactionManagement
@EnableJpaRepositories
</#if>
public class BeanConfig {

<#if AuthenticationType == "database">
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
</#if>
 
}
