export var Entities: string[] = [
	<#list EntityList as entity>
	<#if !AuthEntityHelperList?seq_contains(entity?lower_case) && !AuthEntityList?seq_contains(entity?lower_case)>
	<#if !UserInput?? || AuthenticationTable?lower_case != entity?lower_case>
	"[=entity?lower_case]",
	</#if>
	</#if>
	</#list>
]

export var AuthEntities: string[] = [
	<#list AuthEntityList as entity>
	"[=entity?lower_case]",
	</#list>
]

<#if EmailModule>
export var EmailEntities = [
	'email',
	'emailvariable', 'datasource'
];

</#if>
<#if SchedulerModule>
export var SchedulerEntities = [
	'jobdetails',
	'triggerdetails'
];

</#if>
<#if ProcessManagement>
 export var ProcessPermissions: string[] = [
 	"access-admin",
 	"access-task",
 ];
	 </#if>