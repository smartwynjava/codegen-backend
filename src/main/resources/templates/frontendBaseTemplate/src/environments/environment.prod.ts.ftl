export const environment = {
	production: true,
	apiUrl: 'https://127.0.0.1:5555',
	<#if ReportingModule>
	reportingUrl: 'https://127.0.0.1:5556',
	</#if>
};