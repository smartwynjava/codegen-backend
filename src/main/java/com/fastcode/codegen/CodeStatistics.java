package com.fastcode.codegen;

import static com.fastcode.codegen.CodegenConstants.ONE_TO_MANY;
import static com.fastcode.codegen.CodegenConstants.MANY_TO_ONE;
import static com.fastcode.codegen.CodegenConstants.ONE_TO_ONE;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import java.util.stream.Collectors;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import com.fastcode.application.applicationuser.dto.GetUserOutput;
import com.fastcode.application.apps.dto.GenerationInfo;
import com.fastcode.entitycodegen.AuthenticationType;
import com.fastcode.entitycodegen.EntityDetails;
import com.fastcode.entitycodegen.FieldDetails;
import com.fastcode.entitycodegen.JoinDetails;
import com.fastcode.entitycodegen.RelationDetails;

@Component
public  class CodeStatistics {

	@Autowired 
	CodeGeneratorUtils codeGeneratorUtils;

	//frontend constants
	final long srcexcludeapp =3372 ;
	final long srcappcommon = 4743 ;
	final long src_app_error_page= 232;
	final long src_swagger= 72;
	final long src_component_spec= 63;
	final long src_component_html= 1;
	final long src_service_ts= 14;
	final long src_core_dashboard= 215;
	final long baseextended_src_app_common = 302 ;
	final long entity_history = 752;

	// St = suffix for static lines

	// component files for entities
	final long IITEM_ST = 2;
	final long ITEM_DETAILS_HTML_ST = 2;
	final long INDEX_ST = 3;
	final long INDEX_WITH_FRONTEND = 2;
	final long INDEX_INCLUDE_NEW = 1;

	Long getFrontendCount(Map<String, EntityDetails> entityDetailsMap, GenerationInfo info) {
		Long count = 0L;
		int noOfEntities = 0;
		if(entityDetailsMap != null) {
			noOfEntities = entityDetailsMap.size()-3;
		}

		String authTable = info.getAuthenticationInfo().getAuthenticationTable();
		AuthenticationType authType = info.getAuthenticationInfo().getAuthenticationType();
		if(!authType.equals(AuthenticationType.NONE)) {
			if(authTable == null) {
				authTable = "User";
			}
		}

		count += 3372; // src/ excluding app
		count += 4743; // src/app/common
		count += 302; // src/app/extended/common
		count += 236 + 215; // dashboard comp. - core,extended
		count += 232; // err comp.
		count += 72; // swagger comp.

		//// 	REGISTRATION MODULE     ////////
		if(info.getRegistration()) {
			count += 121 + 183 ; // complete-reg + confirm-email comp
			count += 388 ;// reporting comp. 
			count += 300 + 78; // reg + confirm-email ext
		}
		////    END OF REGISTRATION     ////////

		//// 	REPORTING MODULE     ////////
		if(info.getReporting()) {
			count += 3627; // reporting module
			count += 161; // reporting server
			count += 5 + 11; // app.routing app.module
			count += 13 + 13 + 16; // main-nav html,html-ext,ts
		}
		////    END OF REPORTING     /////

		////   SCHEDULER MODULE    ///////
		if(info.getScheduler()) {
			count += 3190; //scheduler module
			count += 5; // app.routing
			count += 5 + 18 + 18 + 1; // entities.json main-nav - html,html-ext,ts
		}
		//// END OF SCHEDULER ////////

		////   ENTITY HISTORY MODULE    ///////
		if(info.getEntityHistory()) {
			count += 752; // entity history components
			count += 2 + 2 + 2; // navbar - html,html-ext,ts
		}
		//// END OF ENTITY HISTORY ////////

		//// AUTH NOT NONE   //////////
		if(!authType.equals(AuthenticationType.NONE)) {
			count += 4 + 4 + 2 + 2 + 7; // core (routing + ext, module + ext) jwt-int
			count += 52 + 25 + 25 + 59 + 9; // main-nav - spec,html,html-ext,ts,ts-ext

			count += (17 + 40) * 2; // admin module,routing base+ext
			count += 319 + 114; // login comp - base + ext
			count += 91 + 53 + 29 + 30; // cookie service, global permission spec,ts , jwt-err
			if(authType.equals(AuthenticationType.DATABASE)) {
				count += 4; //app.routing
				count += 911; // account module
				count += 627; // account module ext
			}
		}

		//// END OF AUTH /////////////

		///// APP COMPONENT /////
		count += 71 + 63 + 1 + 14; // app.comp ts,spec,html,service
		count += 18 + 4 * noOfEntities; // app.routing
		count += 57; // app.module
		if(!authType.equals(AuthenticationType.NONE)) {
			count += 5 + noOfEntities; // app.routing
			count += 14; // app.module
			if(authType.equals(AuthenticationType.DATABASE)) {
				count += 4; //app.routing
			}
		}

		//// END OF APP COMPONENT /////

		// CORE MODULE ////
		count += 21 + 10 + 34; // core.routing core.module jwt-int
		count += 2 * (5 + entityDetailsMap.size() ); // entities.ts - core,extended
		count += 52 + 198 + 89 + 81 + 81 + 83 + 23; // main-nav - mixin,scss,spec,html,html-ext,ts,ts-ext
		if(!authType.equals(AuthenticationType.NONE) && info.getScheduler()) { count += 2;} // main-nav.ts
		if(info.getInternationalization()) { count += 17 * 2;} // main-nav.html,html-ext



		for(Map.Entry<String, EntityDetails> entry : entityDetailsMap.entrySet()) {
			
			String className = entry.getKey();
			EntityDetails details = entry.getValue();
			Map<String, FieldDetails> fieldsMap = entry.getValue().getFieldsMap();

			List<String> displayFields = getDisplayFields(className, details, info);
			List<String> createUpdateFields = getCreateUpdateFields(className, details, info);
			List<FieldDetails> primaryKeyFields = new ArrayList<FieldDetails>();
			List<FieldDetails> dateTimeFields = new ArrayList<FieldDetails>();
			List<FieldDetails> timeFields = new ArrayList<FieldDetails>();

			for (Map.Entry<String, FieldDetails> fields : fieldsMap.entrySet() ) {
				if(fields.getValue().getIsPrimaryKey()) { primaryKeyFields.add(fields.getValue());}
				if(fields.getValue().getFieldType().equalsIgnoreCase("localtime") || fields.getValue().getFieldType().equalsIgnoreCase("offsettime")) { 
					timeFields.add(fields.getValue());
				}
				else if(fields.getValue().getFieldType().equalsIgnoreCase("localdatetime") || fields.getValue().getFieldType().equalsIgnoreCase("offsetdatetime")) { 
					dateTimeFields.add(fields.getValue());
				}
			}

			boolean includeNewComponent = !((
					className.equals(authTable) || ((className.equals("Role") || className.equalsIgnoreCase(authTable+"role")) 
							&& !info.getAuthenticationInfo().getIsUsers())) && (authType.equals(AuthenticationType.OIDC) || authType.equals(AuthenticationType.LDAP)));

			//////////////////////////////
			//// FRONTEND COMPONENTS //////
			/////////////////////////////

			///// 	BASE CLASSES ////////
			// item.module , item.route
			count += 23 + 19;

			//item.service
			count += 14;
			if(authTable != null && className.equalsIgnoreCase(authTable)) {
				count += 19;
				if (authType.equals(AuthenticationType.DATABASE)) {
					count += 9;
				}
			}

			// iitem
			count += 2 + fieldsMap.size();

			// index
			count += 3 ;
			if (info.getExcludeEntitiesForFrontendComponent() == null || !info.getExcludeEntitiesForFrontendComponent().contains(className)) {
				count += 2;
				if (includeNewComponent) {
					count += 1;
				}
			}

			if(authType != null) {
				count += 2 + 2 + 2; // new , details , list
			}
			/////// New component //////
			if (info.getExcludeEntitiesForFrontendComponent() == null || !info.getExcludeEntitiesForFrontendComponent().contains(className)) {
				// html + scss
				count += 12 + 0 ;

				// spec
				count += 169 + fieldsMap.size(); // static + field data
				// ts
				count += 65 + fieldsMap.size() + 10 * dateTimeFields.size() + timeFields.size() + 8 * createUpdateFields.size();
			}
			//// end of New ////

			/////// Details component //////
			// html + scss
			count += 12 + 3 ;

			// spec
			count += 156 + fieldsMap.size(); // static + field data
			// ts
			count += 74 + fieldsMap.size() + 12 * dateTimeFields.size() + timeFields.size() + 6 * createUpdateFields.size();
			//// end of details ////

			/////// List component //////
			// html + scss
			count += 12 + 49 ;

			// spec
			count += 239 + 2 * fieldsMap.size(); // static + field data

			// ts
			count += 55 + 8 * displayFields.size(); // static + field data

			if(includeNewComponent) {
				count += 19 + 7; //ts + spec
			}
			//// end of list /////

			/// END OF BASE CLASSES ///

			///// 	EXTENDED CLASSES ////////
			// item.module , item.route
			count += 27 + 13;

			//item.service
			count += 14;

			// index
			count += 2 ;
			if (info.getExcludeEntitiesForFrontendComponent() == null || !info.getExcludeEntitiesForFrontendComponent().contains(className)) {
				count += 2;
				if (includeNewComponent) {
					count += 1;
				}
			}

			// Authentication
			if(authType != null) {
				count += 3 + 3 + 3; // new , details , list
			}
			/////// New component //////
			if (info.getExcludeEntitiesForFrontendComponent() == null || !info.getExcludeEntitiesForFrontendComponent().contains(className)) {
				// html + scss + spec + ts
				count += 12 + 0 + 71 + 41;
			}
			//// end of New ////

			/////// Details component //////
			// html + scss + spec + ts
			count += 12 + 3 + 71 + 39;
			//// end of details ////

			/////// List component //////
			// html + scss + spec + ts
			count += 12 + 49 + 83 + 39;
			if(includeNewComponent) {
				count += 2 + 4; //ts + spec
			}
			//// end of list /////

			///// END OF EXTENDED CLASSES ///

		}

		return count;
	}

	private List<String> getDisplayFields(String className, EntityDetails details, GenerationInfo info) {
		List<String> displayFields;

		if(info.getEntitiesFieldsForFrontend() != null && info.getEntitiesFieldsForFrontend().containsKey(className)) {
			displayFields = info.getEntitiesFieldsForFrontend().get(className)
					.entrySet()
					.stream()
					.filter(e -> (Boolean)e.getValue().get("display"))
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
		}
		else {
			displayFields = details.getFieldsMap()
					.entrySet()
					.stream()
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
		}

		return displayFields;
	}

	private List<String> getCreateUpdateFields(String className, EntityDetails details, GenerationInfo info) {
		List<String> createUpdateFields;

		if(info.getEntitiesFieldsForFrontend() != null && info.getEntitiesFieldsForFrontend().containsKey(className)) {
			createUpdateFields = info.getEntitiesFieldsForFrontend().get(className)
					.entrySet()
					.stream()
					.filter(e -> (Boolean)e.getValue().get("create_update"))
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
		}
		else {
			createUpdateFields = details.getFieldsMap()
					.entrySet()
					.stream()
					.map(e -> (e.getKey()))
					.collect(Collectors.toList());
		}

		return createUpdateFields;
	}


	public Map<String, Long> evaluateCodeLines(Map<String, EntityDetails> entityDetailsMap, GenerationInfo info) {

		//main class + commons + commons test
		long backendCodeCount = 11 + 599 +343 +180;
		long unittestCodeCount = 0;
		long bintegrationtestCodeCount = 0;
		long noOfUnittest = 20; //commons
		long noOfIntegrationtest = 0;
		long codeCountFrontend = getFrontendCount(entityDetailsMap, info);
		long noOfUnittestsFrontend = 0;
		long noOfIntegrationtestsFrontend = 0;

		try {
			int noOfEntities = 0;
			if(entityDetailsMap != null) {
				noOfEntities = entityDetailsMap.size();
				if(info.getExcludeEntitiesForFrontendComponent() != null) {
					noOfEntities -= info.getExcludeEntitiesForFrontendComponent().size();
				}
				if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
					noOfEntities -= 3;
				}
			}
			noOfIntegrationtestsFrontend += 16 * noOfEntities;
			noOfUnittestsFrontend += 135 + 4 + 15 * noOfEntities;
			if(info.getRegistration()) {
				noOfUnittestsFrontend += 13;
			}
			if(info.getEntityHistory()) {
				noOfUnittestsFrontend += 14;
			}
			if(info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.DATABASE)) {
				noOfUnittestsFrontend += 19;
			} else if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
				noOfUnittestsFrontend += 14;
			}
			
			
			String authTable = info.getAuthenticationInfo().getAuthenticationTable();
			if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
				if(authTable==null) {
					authTable = "User";
				}
			}

			for(Map.Entry<String, EntityDetails> entry : entityDetailsMap.entrySet()) {

				
				Boolean isAuthHelperEntity = codeGeneratorUtils.getAuthHelperEntitiesList(authTable).contains(entry.getKey().toLowerCase());
				Boolean isAuthRelEntity = getAuthRelEntitiesList(authTable).contains(entry.getKey().toLowerCase());

				if(!isAuthHelperEntity && !isAuthRelEntity) {

					Map<String, FieldDetails> fieldsMap = entry.getValue().getFieldsMap();
					System.out.println("Entity name " + entry.getKey());

					//code count for all dto's +repository + entity
					backendCodeCount += 37 +13 +21; 

					//backend base unit test + extended
					unittestCodeCount += 134 + 7;
					noOfIntegrationtest += 9;

					noOfUnittest +=12;
					//for parse composite key
					if(entry.getValue().getCompositeKeyClasses().contains(entry.getKey())) {
						unittestCodeCount += 18;
						noOfUnittest +=3;
						backendCodeCount += 27 + entry.getValue().getPrimaryKeys().size() +1 +18; //+1 repository, idClass
					}

					//integration test +extended
					bintegrationtestCodeCount += 182 + 9+ (fieldsMap.size() *3);

					Boolean nullableFlagSatus = false;
					Boolean lengthFlagSatus = false;

					for (Map.Entry<String, FieldDetails> fields : fieldsMap.entrySet() ) {
						if(!fields.getValue().getIsNullable()) {
							backendCodeCount += 2; // @Not Null constraint in create/update for each field
							if(!nullableFlagSatus) {
								nullableFlagSatus = true;
								backendCodeCount += 2; // @Not Null import in create/update dto
							}
						}

						if(fields.getValue().getFieldType().equalsIgnoreCase("String")) {
							backendCodeCount += 2; // @Not Null constraint in create/update for each field
							if(!lengthFlagSatus) {
								lengthFlagSatus = true;
								backendCodeCount +=2; // @Not Null import in create/update dto
							}
							backendCodeCount += 8 ; // search code lines
						}

						if(fields.getValue().getFieldType().equalsIgnoreCase("BigDecimal") ) {
							backendCodeCount += 6; // @BigDecimal Import for each class
							backendCodeCount += 15 ; // search code lines
						}

						if(fields.getValue().getFieldType().equalsIgnoreCase("BigInteger") ) {
							backendCodeCount += 6; // @BigDecimal Import for each class
							backendCodeCount += 15 ; // search code lines
						}

						if(codeGeneratorUtils.getNumericAndDatetimeTypesList().contains(fields.getValue().getFieldType().toLowerCase())) {
							backendCodeCount += 15 ; // search code lines
						}

						if(fields.getValue().getFieldType().equalsIgnoreCase("Boolean") ) {
							backendCodeCount += 6; // search code lines
						}


						if(fields.getValue().getIsAutogenerated()) {
							backendCodeCount += 4 + 4; // exclude create Input, entity
						}
						else {
							backendCodeCount += 5 + 3; // include create Input, entity
						}

						if(fields.getValue().getIsPrimaryKey()) {
							backendCodeCount +=2;
						}

						if(!fields.getValue().getIsPrimaryKey()) {
							unittestCodeCount++;
						}

						if(entry.getValue().getCompositeKeyClasses().contains(entry.getKey())) {
							if(fields.getValue().getIsPrimaryKey()) {
								unittestCodeCount++;
							}
						}
					}

					//AppService code count , interface, mapper
					backendCodeCount += 95 + 12 + 13;

					Map<String, RelationDetails> relationsMap = entry.getValue().getRelationsMap();
					for (Map.Entry<String, RelationDetails> relations : relationsMap.entrySet() ) {
						if( !(entry.getKey().equalsIgnoreCase(authTable) && (relations.getValue().geteName().equalsIgnoreCase("Dashboard") || relations.getValue().geteName().equalsIgnoreCase("Dashboardversion") || relations.getValue().geteName().equalsIgnoreCase("Report") || relations.getValue().geteName().equalsIgnoreCase("Reportversion") || isAuthHelperEntity))) {

							backendCodeCount += 17 +3; //3 is for relation in entity

							if(relations.getValue().getRelation().equals(MANY_TO_ONE) || (relations.getValue().getRelation().equals(ONE_TO_ONE) ))
							{
								//relation dto fields count
								for(FieldDetails str : relations.getValue().getfDetails()) {
									backendCodeCount +=1;
								}

								noOfUnittest +=2;
								//imports + mto/oto code lins + no of join columns 3 times
								unittestCodeCount += 6+ 43 + relations.getValue().getJoinDetails().size() * 3;
								if(!relations.getValue().getIsParent()) {
									noOfUnittest +=3;
									bintegrationtestCodeCount +=6;
								}
								
								else {
									if(relations.getValue().getJoinDetails().size() == 1) {
									for(JoinDetails j : relations.getValue().getJoinDetails()) {
										if(j.getJoinColumn() !=null) {
										if(j.getIsJoinColumnOptional()) {
											noOfUnittest +=2;
										}
										else {
											noOfUnittest +=4;	
										}
										}
									}
									}
									else {
										noOfUnittest +=3;
									}
								}

								if(entry.getValue().getCompositeKeyClasses().contains(entry.getKey())) {
									noOfIntegrationtest +=1;
								}
								noOfIntegrationtest +=2;
							}

							if(relations.getValue().getRelation().equals(ONE_TO_MANY)) {
								noOfUnittest +=1;
								noOfIntegrationtest +=3;
								backendCodeCount += 7;
								if(relations.getValue().getJoinDetails().size() >1) {
									backendCodeCount += 17;
								}
							}

							//integration test 
							bintegrationtestCodeCount += 26 + (relations.getValue().getJoinDetails().size() * 2);
						}
					}

				}
		
			}

			if(info.getScheduler()) {
				backendCodeCount += 2826 +8 +12;
			}

			if(info.getReporting()) {
				backendCodeCount += 4049 +43 + 160 +4;
			}

			if(info.getEmailApi()) {
				backendCodeCount += 375;
			}
			if(info.getDocumentApi()) {
				backendCodeCount += 719 + 16;
			}

			if(info.getEntityHistory()) {
				backendCodeCount += 243 + 4 + entityDetailsMap.size() *2;
			}

			if(!info.getAuthenticationInfo().getAuthenticationType().equals(AuthenticationType.NONE)) {
				backendCodeCount += 528+37 + 16; //securityclases + test

				//auth classes + liquibase + permissions,rolepermissions count
				backendCodeCount += 7071 +285 + 8 * entityDetailsMap.size();

				noOfIntegrationtest +=81;
				noOfUnittest +=101;
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Map<String, Long> codeCountMap = new HashMap<String, Long> ();
		codeCountMap.put("codeCountBackend", backendCodeCount+unittestCodeCount+bintegrationtestCodeCount);
		codeCountMap.put("codeCountFrontend", codeCountFrontend);
		codeCountMap.put("noOfUnitTestsBackend", noOfUnittest);
		codeCountMap.put("noOfIntegrationTestsBackend", noOfIntegrationtest);
		codeCountMap.put("noOfUnitTestsFrontend", noOfUnittestsFrontend);
		codeCountMap.put("noOfIntegrationTestsFrontend", noOfIntegrationtestsFrontend);

		return codeCountMap;
	}

	public List<String> getAuthRelEntitiesList(String authTable) {
		List<String> authEntities = new ArrayList<String>();

		//authEntities.add(authTable.toLowerCase());
		authEntities.add("role");
		authEntities.add("permission");
		authEntities.add("rolepermission");
		if(authTable !=null) {
		authEntities.add(authTable.toLowerCase() + "permission");
		authEntities.add(authTable.toLowerCase() + "role");
		}

		return authEntities;
	}

}
