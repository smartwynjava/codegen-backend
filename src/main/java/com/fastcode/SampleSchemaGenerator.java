package com.fastcode;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.stream.Collectors;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.jdbc.core.JdbcTemplate;

import com.zaxxer.hikari.HikariDataSource;

@Configuration
public class SampleSchemaGenerator {

	@Bean
	public void generateSchema() {
		HikariDataSource ds = new HikariDataSource();
		ds.setJdbcUrl("jdbc:h2:~/timesheet;mode=mysql;database_to_upper=false;");
		ds.setUsername("sa");
		ds.setPassword("");
		ds.setDriverClassName("org.h2.Driver");
		
		JdbcTemplate jdbcTemplate = new JdbcTemplate(ds);
		try {
			String query = getResourceFileAsString("/timesheet-h2.sql");
			jdbcTemplate.execute(query);
		} catch ( IOException e) {
			e.printStackTrace();
		}
		
	}
	
	public String getResourceFileAsString(String fileName) throws IOException {
	    try (InputStream is = getClass().getResourceAsStream(fileName)) {
	        if (is == null) return null;
	        try (InputStreamReader isr = new InputStreamReader(is);
	             BufferedReader reader = new BufferedReader(isr)) {
	            return reader.lines().collect(Collectors.joining(System.lineSeparator()));
	        }
	    }
	}

}
