import { enableProdMode } from '@angular/core';
import { platformBrowserDynamic } from '@angular/platform-browser-dynamic';

import { AppModule } from './app/app.module';
import { environment } from './environments/environment';

<#if ReportingModule || EmailModule>
import 'codemirror/mode/javascript/javascript';
import 'codemirror/mode/markdown/markdown';
</#if>
<#if EmailModule>
if (environment.production) {
  enableProdMode();
}
</#if>
platformBrowserDynamic().bootstrapModule(AppModule)
  .catch(err => console.log(err));
