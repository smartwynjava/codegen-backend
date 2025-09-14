import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { environment } from 'src/environments/environment';

@Injectable({
  providedIn: 'root',
})
export class EmailFileService {

  url = environment.apiUrl + '/docapi/file';
  replaceapi: string = this.url + '/content/';
  
  constructor(private httpclient: HttpClient) {
  }

  uploadBlock(id, file) {
    const fileData = new FormData();
    fileData.append('file', file);
    const headers = { 'content-type': 'multipart/form-data' };
    return this.httpclient.put(this.replaceapi + id, fileData, { headers });
  }

  uploadFile(id, file: File) {
    if (file && file.name) {
      const fileData = new FormData();
      const headers = { 'content-type': 'multipart/form-data' };
      fileData.append('file', file);
      return this.httpclient.put<any>(this.replaceapi + id, fileData, { headers });
    }
  }

  createFileMetadata(fileMetadata) {
    return this.httpclient.post<any>(this.url, fileMetadata);
  }
    
  getDefaultTemplateImage() {
    return this.httpclient.get('assets/images/logo.png', {responseType: 'blob'});
  }
  
}
