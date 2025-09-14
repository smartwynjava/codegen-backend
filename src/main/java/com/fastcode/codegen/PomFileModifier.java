package com.fastcode.codegen;

import java.io.File;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import javax.xml.XMLConstants;
import javax.xml.parsers.DocumentBuilder;
import javax.xml.parsers.DocumentBuilderFactory;
import javax.xml.parsers.ParserConfigurationException;
import javax.xml.transform.OutputKeys;
import javax.xml.transform.Transformer;
import javax.xml.transform.TransformerException;
import javax.xml.transform.TransformerFactory;
import javax.xml.transform.dom.DOMSource;
import javax.xml.transform.stream.StreamResult;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.Node;
import org.xml.sax.SAXException;

import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.entitycodegen.AuthenticationType;


@Component
public class PomFileModifier {

	@Autowired
	private LoggingHelper logHelper;

	public void updatePomFile(String path,AuthenticationType authenticationType,String database, Boolean scheduler,
			Boolean history, Boolean email, Boolean auditTrail, Boolean reporting, Boolean emailApi, Boolean documentApi,
			Boolean emailBuilder) {

		addDependenciesAndPluginsToPom(path,getDependenciesList(authenticationType, database, scheduler, history, email, auditTrail, reporting, emailApi, documentApi,
				emailBuilder));
	}

	public List<Dependency> getDependenciesList(AuthenticationType authenticationType,String database, Boolean scheduler,
			Boolean history, Boolean email, Boolean auditTrail, Boolean reporting, Boolean emailApi, Boolean documentApi,
			Boolean emailBuilder)
	{
		List<Dependency> dependencies = new ArrayList<Dependency>();

		Dependency lombok = new Dependency("org.projectlombok", "lombok", "1.18.10" , "" , "provided");
		Dependency mapstruct = new Dependency("org.mapstruct", "mapstruct", "1.2.0.Final");
		Dependency querydsljpa = new Dependency("com.querydsl", "querydsl-jpa", "4.2.1");
		Dependency querydslapt= new Dependency("com.querydsl", "querydsl-apt", "4.2.1");
		Dependency spring_doc= new Dependency("org.springdoc", "springdoc-openapi-ui", "1.2.32");
		Dependency apache_commons = new Dependency("org.apache.commons", "commons-lang3", "3.8.1");
		Dependency h2 = new Dependency("com.h2database","h2","");  
		Dependency httpComponents = new Dependency("org.apache.httpcomponents","httpclient","4.5");

		Dependency commons = new Dependency("commons-io","commons-io","2.6");
//		Dependency sanitizer = new Dependency("com.mikesamuel","json-sanitizer","1.2.0");
		Dependency gson = new Dependency("com.google.code.gson","gson","2.8.5");
		Dependency liquibase = new Dependency("org.liquibase", "liquibase-core", "4.1.1");
		Dependency beanutils = new Dependency("commons-beanutils", "commons-beanutils", "1.9.4");
		Dependency hibernate_types = new Dependency("com.vladmihalcea", "hibernate-types-52", "2.9.12");

		if(documentApi || emailApi) {
			Dependency content_rest = new Dependency("com.github.paulcwarren", "spring-content-rest-boot-starter", "1.0.0.M10");
			Dependency content_fs = new Dependency("com.github.paulcwarren", "spring-content-fs-boot-starter", "1.0.0.M10");
			Dependency ginkgo4j = new Dependency("com.github.paulcwarren", "ginkgo4j", "1.0.12","", "test");
		//	Dependency rest_assured = new Dependency("com.jayway.restassured", "rest-assured", "2.9.0", "", "test");
			Dependency spring_versions = new Dependency("com.github.paulcwarren", "spring-versions-jpa-boot-starter", "1.0.0.M10");

			dependencies.add(content_rest);
			dependencies.add(content_fs);
			dependencies.add(ginkgo4j);
		//	dependencies.add(rest_assured);
			dependencies.add(spring_versions);
		}

		if(auditTrail)
		{
			Dependency zalando = new Dependency("org.zalando", "logbook-spring-boot-starter", "2.1.0");
			dependencies.add(zalando);
		}

		if(authenticationType.equals(AuthenticationType.DATABASE) || scheduler || emailApi) {
			Dependency mail = new Dependency("org.springframework.boot","spring-boot-starter-mail","");
			dependencies.add(mail);
		}

		if(!authenticationType.equals(AuthenticationType.NONE))
		{
			if(reporting) {
				Dependency json = new Dependency("com.googlecode.json-simple", "json-simple", "1.1.1");
				dependencies.add(json);
			}
			Dependency springSecurity = new Dependency("org.springframework.boot", "spring-boot-starter-security","");
			dependencies.add(springSecurity);
			Dependency springSecurityTest = new Dependency("org.springframework.security", "spring-security-test","", "", "test");
			dependencies.add(springSecurityTest);
			Dependency json_web_token =new Dependency("io.jsonwebtoken","jjwt","0.9.0");
			dependencies.add(json_web_token);
			if(authenticationType.equals(AuthenticationType.LDAP)) {
				Dependency ldap_security = new Dependency("org.springframework.security","spring-security-ldap","5.1.1.RELEASE");
				dependencies.add(ldap_security);
			}
			Dependency nimbus= new Dependency("com.nimbusds","nimbus-jose-jwt","7.7");
			dependencies.add(nimbus);
		}

		if(scheduler)
		{
			if(!history)
			{
				Dependency javersSql = new Dependency("org.javers", "javers-spring-boot-starter-sql", "5.9.0");
				dependencies.add(javersSql);
			}
			Dependency hibernate_cp = new Dependency("org.hibernate","hibernate-c3p0","4.3.6.Final");
			dependencies.add(hibernate_cp);
			Dependency apache_directory_server = new Dependency("org.apache.directory.server","apacheds-server-jndi","1.5.5");
			dependencies.add(apache_directory_server);
			Dependency quartz_scheduler = new Dependency("org.quartz-scheduler","quartz","2.3.0");
			dependencies.add(quartz_scheduler);
		}
		else {

			Dependency junit = new Dependency("junit", "junit", "","","test");
			dependencies.add(junit);
		}
		
		if(database.equalsIgnoreCase("postgresql") || database.equalsIgnoreCase("h2")) {
			Dependency testcontainer = new Dependency("org.testcontainers", "postgresql", "1.15.1","","test");
			dependencies.add(testcontainer);
		}
		else if(database.equalsIgnoreCase("mysql")) {
			Dependency testcontainer = new Dependency("org.testcontainers", "mysql", "1.15.3","","test");
			dependencies.add(testcontainer);
		}

		if(history)
		{
			Dependency javersSql = new Dependency("org.javers", "javers-spring-boot-starter-sql", "5.9.0");
			Dependency javersCore = new Dependency("org.javers","javers-core","5.9.0");
			dependencies.add(javersSql);
			dependencies.add(javersCore);
		}
		
		if(emailBuilder) {
		
		Dependency json = new Dependency("org.json", "json", "20200518");
		dependencies.add(json);
		}

		dependencies.add(lombok);
		dependencies.add(mapstruct);
		dependencies.add(querydsljpa);
		dependencies.add(querydslapt);
		dependencies.add(spring_doc);
		dependencies.add(apache_commons);
		dependencies.add(h2);
		dependencies.add(httpComponents);
		dependencies.add(gson);
		dependencies.add(liquibase);
		dependencies.add(beanutils);
		Dependency databaseDependency = getDatabaseDependency(database);
		if(databaseDependency !=null)
		{
			dependencies.add(databaseDependency);
		}
		dependencies.add(commons);
//		dependencies.add(sanitizer);
		dependencies.add(hibernate_types);
		
		return dependencies;
	}

	public Dependency getDatabaseDependency(String database)
	{
		if(database.equals("postgresql") || database.equals("h2"))
			return new Dependency("org.postgresql","postgresql","42.2.5");
		else if(database.equals("mysql")) 
			return new Dependency("mysql","mysql-connector-java","8.0.15");
		else if(database.equals("sqlserver")) 
			return new Dependency("com.microsoft.sqlserver","mssql-jdbc","7.0.0.jre8");
		else if(database.equals("oracle")) 
			return new Dependency("com.oracle","ojdbc6","11.2.0.4");  
		else
			return null;
	}

	public void addDependenciesAndPluginsToPom(String path, List<Dependency> dependencies) {

		try {
			DocumentBuilderFactory docFactory = DocumentBuilderFactory.newInstance();
			docFactory.setAttribute(XMLConstants.ACCESS_EXTERNAL_DTD, ""); 
			docFactory.setAttribute(XMLConstants.ACCESS_EXTERNAL_SCHEMA, ""); 
			DocumentBuilder docBuilder = docFactory.newDocumentBuilder();
			Document doc = docBuilder.parse(path);

			Node propertiesNode = doc.getElementsByTagName("properties").item(0);
			List<Element> propertiesList = getProperties(doc);
			for(Element property:propertiesList) {
				propertiesNode.appendChild(property);
			}
			// Get the staff element by tag name directly
			Node dependenciesNode = doc.getElementsByTagName("dependencies").item(0);
			for(Dependency dependency:dependencies) {

				Element dependencyNode = doc.createElement("dependency");
				String groupId = dependency.getGroupId();
				String artifactId = dependency.getArtifactId();
				String version = dependency.getVersion();
				String scope = dependency.getScope();
				String type = dependency.getType();

				if(!groupId.isEmpty()) {

					Element elem = doc.createElement("groupId");
					elem.appendChild(doc.createTextNode(groupId));
					dependencyNode.appendChild(elem);
					dependenciesNode.appendChild(dependencyNode);
				}

				if(!artifactId.isEmpty()){
					Element elem = doc.createElement("artifactId");
					elem.appendChild(doc.createTextNode(artifactId));
					dependencyNode.appendChild(elem);
					dependenciesNode.appendChild(dependencyNode);
				}

				if(!version.isEmpty()){
					Element elem = doc.createElement("version");
					elem.appendChild(doc.createTextNode(version));
					dependencyNode.appendChild(elem);
					dependenciesNode.appendChild(dependencyNode);
				}

				if(!type.isEmpty()){
					Element elem = doc.createElement("type");
					elem.appendChild(doc.createTextNode(type));
					dependencyNode.appendChild(elem);
					dependenciesNode.appendChild(dependencyNode);
				}

				if(!scope.isEmpty()){
					Element elem = doc.createElement("scope");
					elem.appendChild(doc.createTextNode(scope));
					dependencyNode.appendChild(elem);
					dependenciesNode.appendChild(dependencyNode);
				}
			} 

			Node pluginsNode = doc.getElementsByTagName("plugins").item(0);
			List<Element> pluginList = getPlugins(doc);
			for(Element plugin:pluginList) {
				pluginsNode.appendChild(plugin);
			}

			Node projectNode = doc.getElementsByTagName("project").item(0);
			Element repositories = doc.createElement("repositories");

			List<Element> repositoriesList = getRepositories(doc);
			for(Element repo : repositoriesList) {
				repositories.appendChild(repo);
			}

			projectNode.appendChild(repositories);

			// write the content into xml file
			TransformerFactory transformerFactory = TransformerFactory.newInstance();
			transformerFactory.setAttribute(XMLConstants.ACCESS_EXTERNAL_DTD, "");
			transformerFactory.setAttribute(XMLConstants.ACCESS_EXTERNAL_STYLESHEET, "");
			Transformer transformer = transformerFactory.newTransformer();
			transformer.setOutputProperty(OutputKeys.INDENT, "yes");
			transformer.setOutputProperty("{http://xml.apache.org/xslt}indent-amount", "4");
			DOMSource source = new DOMSource(doc);
			StreamResult result = new StreamResult(new File(path));
			transformer.transform(source, result);

			logHelper.getLogger().info("Done");

		} catch (ParserConfigurationException pce) {
			logHelper.getLogger().error("ParserConfigurationException : ", pce.getMessage());
		} catch (TransformerException tfe) {
			logHelper.getLogger().error("TransformerException : ", tfe.getMessage());
		} catch (IOException ioe) {
			logHelper.getLogger().error("IOException : ", ioe.getMessage());
		} catch (SAXException sae) {
			logHelper.getLogger().error("SAXException : ", sae.getMessage());
		}
	}

	public List<Element> getProperties(Document doc)
	{
		List<Element> elemList = new ArrayList<Element>();

		Element tomcat = doc.createElement("tomcat.version");
		tomcat.appendChild(doc.createTextNode("9.0.24"));

		elemList.add(tomcat);

		return elemList;
	}

	public List<Element> getPlugins(Document doc){

		List<Element> elemList = new ArrayList<Element>();

		Element mysema = doc.createElement("plugin");

		Element elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("com.mysema.maven"));
		mysema.appendChild(elem);

		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("apt-maven-plugin"));
		mysema.appendChild(elem);

		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("1.1.3"));
		mysema.appendChild(elem);

		elem = doc.createElement("executions");

		Element execution = doc.createElement("execution");
		Element goals = doc.createElement("goals");
		Element goal = doc.createElement("goal");

		goal.appendChild(doc.createTextNode("process"));
		goals.appendChild(goal);
		execution.appendChild(goals);

		Element configuration = doc.createElement("configuration");
		Element outputDirectory = doc.createElement("outputDirectory");
		outputDirectory.appendChild(doc.createTextNode("target/generated-sources"));
		Element processor = doc.createElement("processor");
		processor.appendChild(doc.createTextNode("com.querydsl.apt.jpa.JPAAnnotationProcessor"));

		configuration.appendChild(outputDirectory);
		configuration.appendChild(processor);
		execution.appendChild(configuration);

		elem.appendChild(execution);		
		mysema.appendChild(elem);

		elemList.add(mysema);
		elemList.add(getSureFirePlugin(doc));
		elemList.add(getMapStructPlugIn(doc));
		elemList.add(getLiquibasePlugin(doc));
		
		//import sort plugins
	//	elemList.add(getImportSortPlugin(doc));
	//	elemList.add(getPrettierPlugin(doc));
		return elemList;
	}

	public List<Element> getRepositories(Document doc)
	{
		List<Element> elemList = new ArrayList<Element>();

		Element repository = doc.createElement("repository");

		Element elem = doc.createElement("id");
		elem.appendChild(doc.createTextNode("snapshots"));
		repository.appendChild(elem);

		elem = doc.createElement("name");
		elem.appendChild(doc.createTextNode("nexus"));
		repository.appendChild(elem);

		elem = doc.createElement("url");
		elem.appendChild(doc.createTextNode("https://oss.sonatype.org/content/repositories/snapshots"));
		repository.appendChild(elem);

		elem = doc.createElement("snapshots");

		Element enabled = doc.createElement("enabled");
		enabled.appendChild(doc.createTextNode("true"));

		elem.appendChild(enabled);		
		repository.appendChild(elem);

		elemList.add(repository);

		return elemList;
	}

	public Element getPrettierPlugin(Document doc)
	{
		Element impsort = doc.createElement("plugin");

		Element elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("com.hubspot.maven.plugins"));
		impsort.appendChild(elem);

		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("prettier-maven-plugin"));
		impsort.appendChild(elem);

		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("0.11"));
		impsort.appendChild(elem);

		Element configuration = doc.createElement("configuration");
		Element printWidth = doc.createElement("printWidth");
		printWidth.appendChild(doc.createTextNode("90"));
		configuration.appendChild(printWidth);

		Element tabWidth = doc.createElement("tabWidth");
		tabWidth.appendChild(doc.createTextNode("2"));
		configuration.appendChild(tabWidth);

		Element useTabs = doc.createElement("useTabs");
		useTabs.appendChild(doc.createTextNode("true"));
		configuration.appendChild(useTabs);

		Element ignoreConfigFile = doc.createElement("ignoreConfigFile");
		ignoreConfigFile.appendChild(doc.createTextNode("true"));
		configuration.appendChild(ignoreConfigFile);

		Element ignoreEditorConfig = doc.createElement("ignoreEditorConfig");
		ignoreEditorConfig.appendChild(doc.createTextNode("true"));
		configuration.appendChild(ignoreEditorConfig);

		impsort.appendChild(configuration);

		Element executions = doc.createElement("executions");
		Element execution = doc.createElement("execution");
		Element phase = doc.createElement("phase");
		phase.appendChild(doc.createTextNode("validate"));
		execution.appendChild(phase);

		Element goals = doc.createElement("goals");
		Element goal = doc.createElement("goal");
		goal.appendChild(doc.createTextNode("write"));
		goals.appendChild(goal);
		execution.appendChild(goals);		
		executions.appendChild(execution);

		impsort.appendChild(executions);
		return impsort;
	}

	public Element getImportSortPlugin(Document doc)
	{
		Element impsort = doc.createElement("plugin");

		Element elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("net.revelc.code"));
		impsort.appendChild(elem);

		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("impsort-maven-plugin"));
		impsort.appendChild(elem);

		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("1.4.1"));
		impsort.appendChild(elem);

		Element configuration = doc.createElement("configuration");
		Element groups = doc.createElement("groups");
		groups.appendChild(doc.createTextNode("java.,javax.,org.,com."));
		configuration.appendChild(groups);

		Element staticGroups = doc.createElement("staticGroups");
		staticGroups.appendChild(doc.createTextNode("java,*"));
		configuration.appendChild(staticGroups);
		Element excludes = doc.createElement("excludes");
		Element exclude = doc.createElement("exclude");
		exclude.appendChild(doc.createTextNode("**/thrift/*.java"));
		excludes.appendChild(exclude);
		configuration.appendChild(excludes);

		Element removeUnused = doc.createElement("removeUnused");
		removeUnused.appendChild(doc.createTextNode("true"));
		configuration.appendChild(removeUnused);

		impsort.appendChild(configuration);

		Element executions = doc.createElement("executions");
		Element execution = doc.createElement("execution");
		Element phase = doc.createElement("phase");
		phase.appendChild(doc.createTextNode("validate"));
		execution.appendChild(phase);

		Element goals = doc.createElement("goals");
		Element goal = doc.createElement("goal");
		goal.appendChild(doc.createTextNode("sort"));
		goals.appendChild(goal);
		execution.appendChild(goals);		
		executions.appendChild(execution);

		impsort.appendChild(executions);
		return impsort;
	}

	public Element getLiquibasePlugin(Document doc)
	{
		Element liquibase = doc.createElement("plugin");

		Element elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("org.liquibase"));
		liquibase.appendChild(elem);

		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("liquibase-maven-plugin"));
		liquibase.appendChild(elem);

		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("4.1.1"));
		liquibase.appendChild(elem);

		Element configuration = doc.createElement("configuration");
		Element propertyFile = doc.createElement("propertyFile");
		propertyFile.appendChild(doc.createTextNode("src/main/resources/liquibase.properties"));
		Element changeLogFile = doc.createElement("changeLogFile");
		changeLogFile.appendChild(doc.createTextNode("src/main/resources/db/changelog/db.changelog-master.xml"));
		configuration.appendChild(changeLogFile);
		configuration.appendChild(propertyFile);

		liquibase.appendChild(configuration);

		return liquibase;
	}

	public Element getSureFirePlugin(Document doc)
	{
		Element sureFire = doc.createElement("plugin");

		Element elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("org.apache.maven.plugins"));
		sureFire.appendChild(elem);

		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("maven-surefire-plugin"));
		sureFire.appendChild(elem);

		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("2.19.1"));
		sureFire.appendChild(elem);

		return sureFire;
	}

	public Element getMapStructPlugIn(Document doc)
	{
		Element mapStruct = doc.createElement("plugin");

		Element elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("org.apache.maven.plugins"));
		mapStruct.appendChild(elem);

		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("maven-compiler-plugin"));
		mapStruct.appendChild(elem);

		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("3.5.1"));
		mapStruct.appendChild(elem);

		Element configuration = doc.createElement("configuration");
		Element useIncrementalCompilation = doc.createElement("useIncrementalCompilation");
		useIncrementalCompilation.appendChild(doc.createTextNode("false"));
		Element source = doc.createElement("source");
		source.appendChild(doc.createTextNode("1.8"));
		Element target = doc.createElement("target");
		target.appendChild(doc.createTextNode("1.8"));

		Element annotationProcessorPaths = doc.createElement("annotationProcessorPaths");
		Element path = doc.createElement("path");
		elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("org.mapstruct"));
		path.appendChild(elem);
		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("mapstruct-processor"));
		path.appendChild(elem);
		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("1.2.0.Final"));
		path.appendChild(elem);

		Element path2 = doc.createElement("path");
		elem = doc.createElement("groupId");
		elem.appendChild(doc.createTextNode("org.projectlombok"));
		path2.appendChild(elem);
		elem = doc.createElement("artifactId");
		elem.appendChild(doc.createTextNode("lombok"));
		path2.appendChild(elem);
		elem = doc.createElement("version");
		elem.appendChild(doc.createTextNode("1.18.10"));
		path2.appendChild(elem);

		annotationProcessorPaths.appendChild(path);
		annotationProcessorPaths.appendChild(path2);
		configuration.appendChild(useIncrementalCompilation);
		configuration.appendChild(source);
		configuration.appendChild(target);
		configuration.appendChild(annotationProcessorPaths);

		mapStruct.appendChild(configuration);

		return mapStruct;
	}
	
//	void removePlugin(String path) throws SAXException, IOException, ParserConfigurationException {
//	
//		DocumentBuilderFactory docFactory = DocumentBuilderFactory.newInstance();
//		docFactory.setAttribute(XMLConstants.ACCESS_EXTERNAL_DTD, ""); 
//		docFactory.setAttribute(XMLConstants.ACCESS_EXTERNAL_SCHEMA, ""); 
//		DocumentBuilder docBuilder = docFactory.newDocumentBuilder();
//		Document doc = docBuilder.parse(path);
//		
//		Node pluginsNode = doc.getElementsByTagName("plugins").item(0);
//		Node f= pluginsNode.getFirstChild();
//		Node a = pluginsNode.removeChild(pluginsNode.getLastChild());
//		
//		pluginsNode = doc.getElementsByTagName("plugins").item(0);
//		pluginsNode.removeChild(pluginsNode.getLastChild());
//	}

}
