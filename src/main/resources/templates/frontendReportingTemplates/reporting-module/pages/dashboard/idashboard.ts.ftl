import { IReport } from 'src/app/reporting-module/pages/myreports/ireport';
export interface IDashboard {
    id?: number,
    title?: string;
    description?: string;
    reportDetails?: Array<IReport>;
    editable?: boolean;
    isAssignedByRole?: boolean;
    isPublished?: boolean;
    isRefreshed?: boolean;
    isResetted?: boolean;
    ownerSharingStatus?: boolean;
    recipientSharingStatus?: boolean;
    sharedWithMe?: boolean;
    sharedWithOthers?: boolean;
    isShareable?: boolean;
    <#if !UserInput??>
	  [=AuthenticationTable?uncap_first]Id?: number;
	  [=AuthenticationTable?uncap_first]DescriptiveField?: number;
	  ownerId?: number;
	  ownerDescriptiveField?: string;
	  <#elseif UserInput??>
	  <#if PrimaryKeys??>
	  <#list PrimaryKeys as key,value>
	  <#assign fType=value?lower_case>
	  <#if NumericTypes?seq_contains(fType)>
	  [=AuthenticationTable?uncap_first + key?cap_first]?: number;
	  [='owner' + key?cap_first]?: number;
	  <#elseif DateTypes?seq_contains(fType) || fType == "string" || fType == "localtime" || fType == "offsettime">
	  [=AuthenticationTable?uncap_first + key?cap_first]?: string;
	  [='owner' + key?cap_first]?: string;
	  <#elseif fType == "boolean">
	  [=AuthenticationTable?uncap_first + key?cap_first]?: boolean;
	  [='owner' + key?cap_first]?: boolean;
	  </#if> 
	  </#list>
	  </#if>
	  <#if DescriptiveField?? && DescriptiveField[AuthenticationTable]??>
	  [= DescriptiveField[AuthenticationTable].description?cap_first]?: string;
	  ownerDescriptiveField?: string;
	  <#else>
	  <#if AuthenticationFields??>
    <#list AuthenticationFields as authKey,authValue>
    <#if authKey== "UserName">
    [= AuthenticationTable?uncap_first + 'DescriptiveField']?: string;
    ownerDescriptiveField?: string;
    </#if>
    </#list>
    </#if>
	  </#if>
	  </#if>
  }