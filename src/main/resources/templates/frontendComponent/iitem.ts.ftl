export interface [=IEntity] {  
	<#list Fields as key,value>
	<#assign fieldType = value.fieldType?lower_case>
    <#if fieldType == "list<integer>" || fieldType == "list<long>" || fieldType == "list<double>">
	   [=value.fieldName]?: number[];
	</#if>
	<#if fieldType == "list<string>">
       [=value.fieldName]?: string[];
    </#if>
    <#if fieldType == "list<boolean>">
       [=value.fieldName]?: boolean[];
    </#if>
	<#if fieldType == 'char[]'>
    	[=value.fieldName]?: any[];
    </#if>
	<#if fieldType == 'byte[]'>
        [=value.fieldName]?: Blob;
    </#if>
	<#if NumericTypes?seq_contains(fieldType)> 
     <#if value.isNullable == true || ClassName == AuthenticationTable>
	[=value.fieldName]?: number;
     <#else>
	[=value.fieldName]: number;
      </#if> 
	<#elseif fieldType == "boolean">
     <#if value.isNullable == true || ClassName == AuthenticationTable>
	[=value.fieldName]?: boolean;
     <#else>
	[=value.fieldName]: boolean;
      </#if> 
	<#elseif DateTypes?seq_contains(fieldType)>
      <#if value.isNullable == true || ClassName == AuthenticationTable>
	[=value.fieldName]?: Date;
     <#else>
	[=value.fieldName]: Date;
      </#if>
    <#elseif fieldType == "string" || fieldType == "uuid" || fieldType == "localtime" || fieldType == "offsettime">
       <#if value.isNullable == true || ClassName == AuthenticationTable>
	[=value.fieldName]?: string;
     <#else>
	[=value.fieldName]: string;
      </#if> 
 	</#if> 
	</#list>

<#list Relationship as relationKey,relationValue>
<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
<#if DescriptiveField[relationValue.fName]?? && DescriptiveField[relationValue.fName].description??>
	<#assign dfType = DescriptiveField[relationValue.fName].fieldType?lower_case>
  <#if NumericTypes?seq_contains(dfType)>
	[=DescriptiveField[relationValue.fName].description?uncap_first]?: number;
  <#elseif dfType == "boolean">
	[=DescriptiveField[relationValue.fName].description?uncap_first]?: boolean;
  <#else>
	[=DescriptiveField[relationValue.fName].description?uncap_first]?: string;
  </#if> 
</#if>
<#list relationValue.joinDetails as joinDetails>
<#if joinDetails.joinEntityName == relationValue.eName>
 <#if joinDetails.joinColumn?? && joinDetails.joinColumnType??>
<#if !Fields[joinDetails.joinColumn?uncap_first]?? && !(DescriptiveField[relationValue.fName]?? && (joinDetails.joinColumn == relationValue.eName?uncap_first + DescriptiveField[relationValue.fName].fieldName?cap_first ))>
<#assign jcType = joinDetails.joinColumnType?lower_case>
<#if joinDetails.isJoinColumnOptional==false>
 <#if NumericTypes?seq_contains(jcType)> 
	[=joinDetails.joinColumn]: number;
  <#elseif jcType == "boolean">
	[=joinDetails.joinColumn]: boolean;
  <#elseif DateTypes?seq_contains(jcType)>
	[=joinDetails.joinColumn]: Date;
  <#else>
	[=joinDetails.joinColumn]: string;
  </#if>
<#else>   
  <#if NumericTypes?seq_contains(jcType)> 
	[=joinDetails.joinColumn]?: number;
  <#elseif jcType == "boolean">
	[=joinDetails.joinColumn]?: boolean;
  <#elseif DateTypes?seq_contains(jcType)>
	[=joinDetails.joinColumn]?: Date;
  <#else>    
	[=joinDetails.joinColumn]?: string;
  </#if>
</#if>
</#if>
</#if>
</#if>
</#list>
</#if>
</#list>
}


<#list EnumDetails as key, value>

<#if value.enumTable?lower_case == ClassName?lower_case>
export enum [=value.enumName?capitalize]{
    <#assign enumValues = value.enumValues>
    <#list enumValues as name,str>
        [=name?trim]="[=str?trim]",
    </#list>
  }
  </#if>
</#list>
