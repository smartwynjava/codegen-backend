package com.fastcode.codegen;

import java.io.File;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TreeMap;

import org.apache.commons.lang3.StringUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Lazy;
import org.springframework.stereotype.Component;

import com.fastcode.entitycodegen.AuthenticationType;
import com.fastcode.entitycodegen.BaseAppGen;
import com.fastcode.entitycodegen.EntityDetails;
import com.fastcode.entitycodegen.EntityGenerator;
import com.fastcode.entitycodegen.EntityGeneratorUtils;
import com.fastcode.entitycodegen.FieldDetails;
import com.fastcode.entitycodegen.RelationDetails;
import com.fastcode.git.service.GitService;
import com.fastcode.git.service.GithubService;
import com.fastcode.git.service.GitlabService;
import com.fastcode.git.service.enums.GitProvider;
import com.fastcode.git.service.interfaces.IGitCompanyRepository;
import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.application.apps.dto.GitGenerationInfo;
import com.fastcode.application.task.ITaskAppService;
import com.fastcode.application.task.dto.UpdateTaskInput;
import com.fastcode.commons.logging.LoggingHelper;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.GitAccountEntity;
import com.fastcode.domain.model.GitCompanyEntity;

import static com.fastcode.codegen.CodegenConstants.*;

@Component
public class ModulesGenerator {

	@Autowired
	private CommonModuleTemplateGenerator commonModule;

	@Autowired
	private AuthenticationClassesTemplateGenerator authClasses;

	@Autowired
	private CodeGenerator codeGenerator;

	@Autowired
	private CodeGeneratorUtils codeGeneratorUtils;

	@Autowired
	private EntityGenerator entityGenerator;

	@Autowired
	@Lazy
	private BaseAppGen baseAppGen;

	@Autowired
	private BaseAppGenerator baseAppGenenerator;

	@Autowired
	private FrontendBaseTemplateGenerator frontendGenerator;

	@Autowired
	@Lazy
	private GitRepositoryManager gitRepositoryManager;

	@Autowired
	private PomFileModifier pomFileModifier;

	@Autowired
	private ITaskAppService taskAppService;

	@Autowired
	private LoggingHelper logHelper;

	@Autowired
	private IGitCompanyRepository gitCompanyRepository;

	@Autowired
	private EntityGeneratorUtils entityGeneratorUtils;

	@Autowired
	@Lazy
	private CodegenDependenciesIdentifier dependenciesIdentifier;

	@Autowired 
	private AuditTrailTemplateGenerator auditTrailGenerator;

	@Autowired
	private EmailModuleTemplateGenerator emailBuilderGenerator;

	@Autowired
	private SchedulerModuleTemplateGenerator schedulerGenerator; 

	@Autowired
	@Lazy
	private GithubService githubService;

	@Autowired
	@Lazy
	private GitlabService gitlabService;

	@Autowired
	@Lazy
	private GitService gitService;

	@Autowired
	private FlowableBackendCodeGenerator processManagementBackendGenerator;

	@Autowired
	private FlowableFrontendCodeGenerator processManagementFrontendGenerator;

	@Autowired 
	private ReportingModuleGenerator reportingModule;

	@Autowired 
	private DocumentApiGenerator documentApiGenerator;
	
	@Autowired 
	private EmailApiGenerator emailApiGenerator;
	
	@Autowired 
	private EmailGenerator emailGenerator;

	@Autowired
	private CodeFormatter codeFormatter;

	@Autowired
	private CommandUtils commandUtils;
	
	@Autowired 
	private CodeStatistics codeStatistics;
	
	@Autowired
	private EncryptionTemplateGenerator encryptionModuleGenerator;

	public String getDependencies()
	{
		String dependencies ="web,data-jpa,data-rest";
		return dependencies;
	}

	public String getSourceBranch(Boolean upgrade)
	{
		String sourceBranch = "";

		if(upgrade) {
			sourceBranch = gitRepositoryManager.getCurrentBranch();
			if(!gitRepositoryManager.createUpgradeBranch()) {
				logHelper.getLogger().error("Unable to create upgrade branch.");
				return null;
			}
		}
		else {
			gitRepositoryManager.CopyGitFiles();
		}

		return sourceBranch;
	}

	public Boolean generateBaseApp(String destinationPath,String groupId, String artifactId, String description, Long taskId, Long tenantId, Boolean upgrade)
	{
		UpdateTaskInput input = new UpdateTaskInput();
		input.setId(taskId);
		input.setType("REVERSE_MAPPING");
		input.setVersion(Long.valueOf(0));
		input.setStepName("inputAndDependencies");
		input.setTenantId(tenantId);

		Path p = Paths.get(destinationPath).getRoot();
		if(!Files.exists(p)) {
			input.setDescription("Root directory does not exists.");
			input.setStatus("FAILED");
			taskAppService.update(taskId, input);
			return false;
		}

		File dir = new File(destinationPath);
		if(!dir.exists()) {
			dir.mkdirs(); 
		};

		dependenciesIdentifier.setDestinationPath(destinationPath);
		gitRepositoryManager.setDestinationPath(destinationPath);

		if(!dependenciesIdentifier.checkDependencies())
		{
			input.setDescription("An internal error has occurred.");
			input.setStatus("FAILED");
			taskAppService.update(taskId, input);
			return false;
		}

		//	String dependencies ="web,data-jpa,data-rest";

		input.setStepName("springBaseApp");
		input.setDescription("Generating spring base app.");
		input.setStatus("RUNNING");
		taskAppService.update(taskId, input);

		if(upgrade) {
			commandUtils.runProcess("git rm -fr ./", destinationPath);
			commandUtils.runProcess("git reset", destinationPath);
		} else {
			entityGeneratorUtils.deleteDirectory(destinationPath + "/" + artifactId);
			entityGeneratorUtils.deleteDirectory(destinationPath + "/" + artifactId + "Client" );
		}

		baseAppGenenerator.generateBaseAppClasses(destinationPath , groupId, artifactId, description);
		//	Boolean status = baseAppGen.CreateBaseApplication(destinationPath, artifactId, groupId, dependencies,
		//			true, "--name=" + artifactId + " --description=\""+description + "\" -j=1.8 ");
		//		if(!status) {
		//			input.setDescription("Spring base app generation failed.");
		//			input.setStatus("FAILED");
		//			taskAppService.update(taskId, input);
		//			return false;
		//		}
		return true;
	}

	public Boolean generateAllCode(GenerationInfo info, Long taskId, String branchName, AppsEntity appEntity) throws Throwable {

		String destPath = info.getDestinationPath()+ "/" + info.getName();
		String packageName = info.getGroupId().concat(".").concat(info.getArtifactId().toLowerCase());
		String basePackage = destPath.concat("/" + info.getArtifactId().toLowerCase());
		String clientAppName = info.getArtifactId().toLowerCase().concat("Client");
		final String targetPath = basePackage.concat("/target/classes");
		
		
		UpdateTaskInput input = new UpdateTaskInput();
		input.setAppId(info.getAppId());
		input.setId(taskId);
		input.setType("CODE_GENERATION");
		input.setStatus("RUNNING");
		input.setDescription("Generating entities from database tables ...");
		input.setStepName("entities");
		input.setTenantId(info.getTenantId());
		taskAppService.update(taskId, input);
		
		
		//generic extended directory
//		String mainExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/extended";
//		new File(mainExtendedFolder).mkdirs();
//		new File(mainExtendedFolder+ "/.gitKeep");
//		
		Map<String, String> connectionProps = entityGeneratorUtils.parseConnectionString(info);
		Map<String, EntityDetails> details = entityGenerator.processAndGenerateRelevantEntities(targetPath,connectionProps, packageName, basePackage, info);
//		System.out.println("details   "+details);
		Map<String, EntityDetails> detailsCopy = new HashMap<String, EntityDetails>();
		detailsCopy.putAll(details);
		for(Map.Entry<String, EntityDetails> en : detailsCopy.entrySet()) {
			Map<String, FieldDetails> dscMap = new HashMap<String, FieldDetails>();
			for(Map.Entry<String, FieldDetails> dsc : en.getValue().getEntitiesDescriptiveFieldMap().entrySet()) {
				if(codeGeneratorUtils.getSupportedTypesList().contains(dsc.getValue().getFieldType()) || codeGeneratorUtils.isEnumeratedType(en.getValue().getEnumDetailsMap(), dsc.getValue().getFieldType()))
					dscMap.put(dsc.getKey(), dsc.getValue());
			}

			details.get(en.getKey()).setEntitiesDescriptiveFieldMap(dscMap);

			Map<String, FieldDetails> fieldsMap = new HashMap<String, FieldDetails>();
			for(Map.Entry<String, FieldDetails> f : en.getValue().getFieldsMap().entrySet()) {
				if(codeGeneratorUtils.getSupportedTypesList().contains(f.getValue().getFieldType()) || f.getValue().getIsByteField() || codeGeneratorUtils.isEnumeratedType(en.getValue().getEnumDetailsMap(), f.getValue().getFieldType()))
					fieldsMap.put(f.getKey(),f.getValue());
			}

			details.get(en.getKey()).setAllFieldsMap(en.getValue().getFieldsMap());
			details.get(en.getKey()).setAllRelationsMap(en.getValue().getRelationsMap());
			Map<String, FieldDetails> sortedFieldsMap = new TreeMap<String, FieldDetails>(String.CASE_INSENSITIVE_ORDER);
			sortedFieldsMap.putAll(fieldsMap);
			details.get(en.getKey()).setFieldsMap(sortedFieldsMap);

			Map<String, FieldDetails> authFieldsMap = new HashMap<String, FieldDetails>();
			if(en.getValue().getAuthenticationFieldsMap() != null) {
				for(Map.Entry<String, FieldDetails> f : en.getValue().getAuthenticationFieldsMap().entrySet()) {
					if(codeGeneratorUtils.getSupportedTypesList().contains(f.getValue().getFieldType()))
						authFieldsMap.put(f.getKey(),f.getValue());
				}

				details.get(en.getKey()).setAuthenticationFieldsMap(authFieldsMap);
			}
			Map<String, String> pkMap = new HashMap<String, String>();
			for(Map.Entry<String, String> pk : en.getValue().getPrimaryKeys().entrySet()) {
				if(codeGeneratorUtils.getSupportedTypesList().contains(pk.getValue()))
					pkMap.put(pk.getKey(),pk.getValue());
			}

			Map<String, String> sortedpkMap = new TreeMap<String, String>(String.CASE_INSENSITIVE_ORDER);
			sortedpkMap.putAll(pkMap);
			details.get(en.getKey()).setPrimaryKeys(sortedpkMap);

			Map<String, RelationDetails> filteredRelationsMap = en.getValue().getRelationsMap();
			for(Map.Entry<String, RelationDetails> e : en.getValue().getRelationsMap().entrySet()) {
				List<FieldDetails> fList = new ArrayList<FieldDetails>();
				for(FieldDetails f : e.getValue().getfDetails()) {
					if(codeGeneratorUtils.getSupportedTypesList().contains(f.getFieldType())) {
						fList.add(f);
					}
				}
				filteredRelationsMap.get(e.getKey()).setfDetails(fList);
			}

			details.get(en.getKey()).setRelationsMap(filteredRelationsMap);		
		}

		Map<String,Long> codeCountMap = codeStatistics.evaluateCodeLines(details, info);
		input.setData(codeCountMap);
		taskAppService.update(taskId, input);
		
	//	input.setType();
		pomFileModifier.updatePomFile(basePackage.concat("/pom.xml"),info.getAuthenticationInfo().getAuthenticationType(),connectionProps.get("database"), info.getScheduler(), info.getEntityHistory(), info.getEmailTemplateBuilder(), info.getAuditTrail(),info.getReporting(),
				info.getEmailApi(),info.getDocumentApi(), info.getEmailTemplateBuilder());

		Boolean generated = baseAppGen.CompileApplication(basePackage);

		if(generated !=null && !generated)
		{
			throw new Exception("Entities generation failed");
		}
		
		if(info.getUpgrade()) {
			if(appEntity.getScheduler() && info.getScheduler()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/scheduler/", basePackage);
				commandUtils.runProcess("git checkout "+info.getArtifactId().toLowerCase() +"Client/src/app/scheduler/", destPath);
			}
			if(appEntity.getEmailTemplateBuilder() && info.getEmailTemplateBuilder()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/emailbuilder/", basePackage);
				commandUtils.runProcess("git checkout "+ info.getArtifactId().toLowerCase() +"Client/src/app/email-builder/", destPath);
			}
			if(appEntity.getEmailApi() && info.getEmailApi()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/emailapi/", basePackage);
			}
			if(appEntity.getDocumentApi() && info.getDocumentApi()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/docmgmt/", basePackage);
			}
			if(appEntity.getAuditTrail() && info.getAuditTrail()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/audittrail/", basePackage);
				commandUtils.runProcess("git checkout "+ info.getArtifactId().toLowerCase() +"Client/src/app/admin/api-history/", destPath);
			}
			if(appEntity.getReporting() && info.getReporting()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/reporting/",basePackage);
				commandUtils.runProcess("git checkout "+info.getArtifactId().toLowerCase() +"Client/src/app/reporting-module/", destPath);
			}
			if(appEntity.getEntityHistory() && info.getEntityHistory()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/entityaudit/", basePackage);
				commandUtils.runProcess("git checkout "+ info.getArtifactId().toLowerCase() +"Client/src/app/admin/entity-history/", destPath);
			}
			if(appEntity.getRegistration() && info.getRegistration()) {
				commandUtils.runProcess("git checkout src/main/java/"+packageName.replace(".", "/")+"/addons/registration/", basePackage);
				commandUtils.runProcess("git checkout "+ info.getArtifactId().toLowerCase() +"Client/src/app/account/register/", destPath);
				commandUtils.runProcess("git checkout "+ info.getArtifactId().toLowerCase() +"Client/src/app/account/confirm-email/", destPath);
			}
		}
		

		input.setDescription("Generating base angular application ...");
		input.setStepName("angularBase");
		taskAppService.update(taskId, input);
		
		if(details.containsKey("File")) {
			info.setDocumentApi(true);
		}

		if(info.getGenerationType().equalsIgnoreCase("all"))
		{
			frontendGenerator.generate(info, details);
		}

		input.setDescription("Generating frontend and backend layers for each entity");
		input.setStepName("entityLayers");
		taskAppService.update(taskId, input);
        codeGenerator.generateAll(info, details, basePackage, packageName, clientAppName, appEntity);

		input.setDescription("Generating common module ...");
		input.setStepName("commonModule");
		taskAppService.update(taskId, input);

		commonModule.generateCommonModuleClasses(basePackage, packageName, info.getTestCases(),info.getScheduler());

		if(!info.getAuthenticationInfo().getAuthenticationType().getName().equals("none"))
		{
			input.setDescription("Generating Authentication/Authorization module.");
			input.setStepName("authentication");
			taskAppService.update(taskId, input);

			authClasses.generateAutheticationClasses(info, packageName,details, appEntity);
			if(info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.DATABASE)) {
				emailGenerator.generateEmailClasses(basePackage, packageName, info);
			}
			//			if(info.getAuthenticationInfo().getAuthenticationType().getName().equals("ldap")) {
			//				ldapSyncTool.generateCode(packageName, basePackage, details, info);
			//			}
		}

		if(info.getReporting() || info.getProcessManagement() || info.getAuditTrail() || info.getProcessManagement() || info.getScheduler() || info.getEmailTemplateBuilder() || info.getDocumentApi() || info.getEmailApi())
			input.setDescription("Generating Add-on modules ...");
		input.setStepName("addOnModules");
		taskAppService.update(taskId, input);

		if(!info.getAuthenticationInfo().getAuthenticationType().getName().equals("none") && info.getReporting())
		{
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getReporting() && appEntity.getReporting()))) {
				reportingModule.generateReportingModuleClasses(basePackage, clientAppName, packageName, info,details);
			}
		}

		if(info.getProcessManagement()) {
			processManagementBackendGenerator.generateFlowableClasses(basePackage,packageName, info.getAuthenticationInfo().getAuthenticationType(), info.getAuthenticationInfo().getAuthenticationTable(),info.getSchema(), details, info.getEntityHistory());
		}
		
		if(info.getEncryption()) {
			encryptionModuleGenerator.generateEncryptionClasses(basePackage, clientAppName, packageName, info);
		}
		
		if(info.getAuditTrail() && !info.getAuthenticationInfo().getAuthenticationType().getName().equals("none"))
		{
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getAuditTrail() && appEntity.getAuditTrail()))) {	
				auditTrailGenerator.generateAuditTrailClasses(basePackage, clientAppName, packageName, info);
			}
	
		}

		if(info.getEmailTemplateBuilder())
		{
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getEmailTemplateBuilder() && appEntity.getEmailTemplateBuilder()))) {	
				emailBuilderGenerator.generateEmailModuleClasses(basePackage, clientAppName, packageName, info);
			} 
		}
		
		if(info.getEmailApi()) {
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getEmailApi() && appEntity.getEmailApi() &&
					info.getEmailTemplateBuilder() && appEntity.getEmailTemplateBuilder()))) {	
				emailApiGenerator.generateEmailApiClasses(basePackage, packageName, info);
			}
		
		}

		if(info.getDocumentApi() || info.getEmailApi())
		{
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getDocumentApi() && appEntity.getDocumentApi() &&
					info.getEmailApi() && appEntity.getEmailApi()))) {	
				documentApiGenerator.generateDocumentApiClasses(basePackage, packageName, info, details.containsKey("File"));
			} 
		}

		if(info.getScheduler())
		{
			if(!info.getUpgrade() || (info.getUpgrade() && !(info.getEmailTemplateBuilder() && appEntity.getEmailTemplateBuilder()))) {	
				schedulerGenerator.generateSchedulerModuleClasses(basePackage,clientAppName, packageName,info);
			}
		}

		if(info.getGenerationType().equalsIgnoreCase("all") && info.getProcessManagement())
		{
			processManagementFrontendGenerator.generate(destPath, clientAppName);
		}

		if(branchName != null) {
			input.setDescription("Formatting && Committing the generated application");
			input.setStepName("committingToGit");

			taskAppService.update(taskId, input);

		//	if(!info.getIsOnline()) {
				codeFormatter.formatCode(info);
				
				// committing source branch in case of first generation
				if(!info.getUpgrade()) {
					branchName = updateSourceBranch(info);
				}
				
				//committing upgrade branch
				gitRepositoryManager.commitUpgradeBranch();
				
				// generating extended folder for new tables, removing them for deleted tables
				// and creating liquibase changesets to add versiono in new tables
				if(info.getUpgrade()) {
					gitRepositoryManager.checkoutBranch(branchName);
					codeGenerator.generateExtendedModulesForEntities(info, details, packageName, clientAppName);
					codeGenerator.generateUpdateExistingLiquibase(basePackage, info, details);
					removeExtendedFilesForNonExistingEntities(info);
					gitRepositoryManager.commitApplication("added/removed extended files -- added changeset to add versiono col");
				}
				mergeUpgradeBranch(branchName);
				
			}	
	//	}

		//	generated = baseAppGen.CompileApplication(basePackage);

		if(generated !=null && !generated)
		{
			throw new Exception("Application compilation failed");
		}

		//		if(branchName != null) {
		//		gitRepositoryManager.commitApplication("Formatted Code"); 
		//		}

		logHelper.getLogger().info("Code generation Completed ...");
		return true;

	}

	public String updateSourceBranch(GenerationInfo info) throws Exception {
		// commits source branch i.e master
		gitRepositoryManager.commitApplication("Initial application generated by fastCode-1.0");
		// removing extending directories before committing the app on upgrade app branch
		removeExtendedDirectories(info);
		// returns current branch and switches to upgrade
		return getSourceBranch(true);
	}
	
	public void mergeUpgradeBranch(String sourceBranch) {
		gitRepositoryManager.checkoutBranch(sourceBranch);
		gitRepositoryManager.mergeUpgradeBranch();
	}

	public void removeExtendedDirectories(GenerationInfo info) {
		String destPath = info.getDestinationPath() + "/" + info.getName();
		String packageName = info.getGroupId().concat(".").concat(info.getArtifactId().toLowerCase());
		String basePackage = destPath.concat("/" + info.getArtifactId().toLowerCase());
		String clientAppName = info.getArtifactId().toLowerCase().concat("Client");

		String backendApplicationExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/application/extended";
		String backendApplicationExtendedTestFolder = basePackage + TEST_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/application/extended";

		String backendDomainExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/domain/extended";
		String backendDomainExtendedTestFolder = basePackage + TEST_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/domain/extended";

		String backendControllerExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/restcontrollers/extended";
		String backendControllerExtendedTestFolder = basePackage + TEST_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/restcontrollers/extended";

		String mainExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/extended";
		
		entityGeneratorUtils.deleteDirectory(mainExtendedFolder);
		
		entityGeneratorUtils.deleteDirectory(backendControllerExtendedFolder);
		entityGeneratorUtils.deleteDirectory(backendControllerExtendedTestFolder);

		entityGeneratorUtils.deleteDirectory(backendDomainExtendedFolder);
		entityGeneratorUtils.deleteDirectory(backendDomainExtendedTestFolder);

		entityGeneratorUtils.deleteDirectory(backendApplicationExtendedFolder);
		entityGeneratorUtils.deleteDirectory(backendApplicationExtendedTestFolder);
		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/db.addVersionToExistingTables_1.xml");
		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/db.initialTables.xml");
		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/test/db.changelog-testmaster.xml");
		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/test/db.schemaChangeLog.xml");
		
		if(info.getDatasourceType().equalsIgnoreCase("postgresql")) {
			entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/test/db.enums.xml");
		}
		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/db.changelog-master.xml");
		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/db.data.xml");
		
		entityGeneratorUtils.deleteDirectory(basePackage + "/src/main/resources/db/data");
		entityGeneratorUtils.deleteDirectory(destPath + "/" + clientAppName + "/src/app/extended");
		entityGeneratorUtils.deleteDirectory(destPath + "/" + clientAppName + "/src/app/common/general-components/extended");
	}
	
	public void removeExtendedFilesForNonExistingEntities(GenerationInfo info) {
		String destPath = info.getDestinationPath() + "/" + info.getName();
		String packageName = info.getGroupId().concat(".").concat(info.getArtifactId().toLowerCase());
		String basePackage = destPath.concat("/" + info.getArtifactId().toLowerCase());
		String clientAppName = info.getArtifactId().toLowerCase().concat("Client");

		String backendApplicationExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/application/extended";
		String backendApplicationExtendedTestFolder = basePackage + TEST_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/application/extended";

		String backendDomainExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/domain/extended";
		String backendDomainExtendedTestFolder = basePackage + TEST_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/domain/extended";

		String backendControllerExtendedFolder = basePackage + MAIN_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/restcontrollers/extended";
		String backendControllerExtendedTestFolder = basePackage + TEST_JAVA_PATH.concat("/") + packageName.replace(".", "/") + "/restcontrollers/extended";

		if(info.getDeletedEntities() != null) {
		for(String entity : info.getDeletedEntities()) {
			if(info.getExistingEntities().keySet().contains(entity)) {
		entityGeneratorUtils.deleteDirectory(backendControllerExtendedFolder + "/" + StringUtils.capitalize(entity) + "ControllerExtended.java");
		entityGeneratorUtils.deleteDirectory(backendControllerExtendedTestFolder + "/" + StringUtils.capitalize(entity) + "ControllerTestExtended.java");

		entityGeneratorUtils.deleteDirectory(backendDomainExtendedFolder + "/" + entity);
		entityGeneratorUtils.deleteDirectory(backendDomainExtendedTestFolder + "/" + entity);

		entityGeneratorUtils.deleteDirectory(backendApplicationExtendedFolder + "/" + entity);
		entityGeneratorUtils.deleteDirectory(backendApplicationExtendedTestFolder + "/" + entity);
		
		entityGeneratorUtils.deleteDirectory(destPath + "/" + clientAppName + "/src/app/extended/entities/" + codeGeneratorUtils.camelCaseToKebabCase(entity));
		}
		}
		info.getExistingEntities().keySet().removeAll(info.getDeletedEntities());
		}
//		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/db.updateExistingTables.xml");
//		entityGeneratorUtils.deleteFile(basePackage + "/src/main/resources/db/changelog/db.initialTables.xml");
//		entityGeneratorUtils.deleteDirectory(destPath + "/" + clientAppName + "/src/app/common/general-components/extended");
	}

	public void checkGitProviderAndCreateRepository(GitAccountEntity gitAccount, GitGenerationInfo info) throws Exception
	{
		String applicationConfiguration = info.getGenerationInfo().getDestinationPath() + "/" + info.getGenerationInfo().getName();

		//try {
		GitProvider provider = GitProvider.getGitProviderByValue(info.getGitProvider()).orElseThrow(() -> new Exception("No git provider"));
		if (provider.equals(GitProvider.GITHUB)) {
			this.githubService.createGitProviderRepository(gitAccount, applicationConfiguration,info);
		} else if (provider.equals(GitProvider.GITLAB)) {
			this.gitlabService.createGitProviderRepository (
					gitAccount, applicationConfiguration, info);
		}

		if(!info.getGenerationInfo().getUpgrade()) {
			Set<GitCompanyEntity> companies = gitAccount.getGitCompanies();
			List<String> gitProjects = new ArrayList<String>();
			GitCompanyEntity updatedCompany = new GitCompanyEntity();
			for(GitCompanyEntity item : companies) {
				if(item.getName().equals(info.getGitCompany())) {
					gitProjects=item.getGitProjects();
					updatedCompany = item;
				}
			}

			gitProjects.add(info.getRepositoryName());
			updatedCompany.setGitProjects(gitProjects);
			gitCompanyRepository.save(updatedCompany);
		}
		gitService.addUserAsCollaborator(gitAccount, info);
		//		} catch (Exception e) {
		//			logHelper.getLogger().info("An error has occurred: " + e.getMessage());
		//			throw new Exception("An error has occurred: " + e.getMessage());
		//		}
	}

}
