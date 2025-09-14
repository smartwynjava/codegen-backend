package [=PackageName];

import org.junit.ClassRule;
import org.springframework.boot.test.autoconfigure.jdbc.AutoConfigureTestDatabase;
import org.springframework.boot.test.util.TestPropertyValues;
import org.springframework.context.ApplicationContextInitializer;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.ContextConfiguration;
<#if ConnectionStringInfo.database == "postgresql" || ConnectionStringInfo.database == "h2">
import org.testcontainers.containers.PostgreSQLContainer;
<#elseif ConnectionStringInfo.database == "mysql">
import org.testcontainers.containers.MySQLContainer;
</#if>

@ActiveProfiles("test")
@AutoConfigureTestDatabase(replace = AutoConfigureTestDatabase.Replace.NONE)
@ContextConfiguration(initializers = DatabaseContainerConfig.Initializer.class)
public abstract class DatabaseContainerConfig {
	
	@ClassRule
	<#if ConnectionStringInfo.database == "postgresql" || ConnectionStringInfo.database == "h2">
	public static PostgreSQLContainer databaseContainer = new PostgreSQLContainer("postgres:9.4")
	<#elseif ConnectionStringInfo.database == "mysql">
	public static MySQLContainer databaseContainer = new MySQLContainer("mysql:8.0.15")
	</#if>
      .withDatabaseName("<#if ConnectionStringInfo.databaseName??>[=ConnectionStringInfo.databaseName]<#else>integration-test-db</#if>")
      .withUsername("sa")
      .withPassword("sa");

    static class Initializer
      implements ApplicationContextInitializer<ConfigurableApplicationContext> {
        public void initialize(ConfigurableApplicationContext configurableApplicationContext) {
        
            TestPropertyValues.of(
              <#if ConnectionStringInfo.database == "postgresql" || ConnectionStringInfo.database == "h2">
              "spring.datasource.url=" + databaseContainer.getJdbcUrl()+"&stringtype=unspecified&currentSchema=[=Schema]",
              <#else>
              "spring.datasource.url=" + databaseContainer.getJdbcUrl(),
              </#if>
              "spring.datasource.username=" + databaseContainer.getUsername(),
              "spring.datasource.password=" + databaseContainer.getPassword()
            ).applyTo(configurableApplicationContext.getEnvironment());
        }
    }
    
}

