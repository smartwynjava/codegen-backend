import { TestBed } from '@angular/core/testing';

import { UserService } from './user.service';
import { HttpClientTestingModule, HttpTestingController } from '@angular/common/http/testing';
import { environment } from 'src/environments/environment';

describe('User Service', () => {

    let data = {
        emailAddress: 'emailAddress1@test.com',
        firstName: 'firstName1',
        lastName: 'lastName1',
        phoneNumber: 'phoneNumber1',
        userName: 'userName1'
    };

	let service: UserService;
    let httpMock: HttpTestingController;
	let url: string = environment.apiUrl + '/user';

	beforeEach(() => {
		TestBed.configureTestingModule({
			imports: [HttpClientTestingModule]
		});

		service = TestBed.inject(UserService);
		httpMock = TestBed.inject(HttpTestingController);
	});

	afterEach(() => {
		httpMock.verify();
	});

	it('should update theme', () => {
        let theme = "sample theme";
        let sampleRes = { message: "theme updated"};
		service.updateTheme(theme).subscribe(response => {
			expect(response).toEqual(sampleRes);
		});

		const req = httpMock.expectOne(req => req.method === 'PUT' && req.url === `${url}/updateTheme?theme=${theme}`);
		req.flush(sampleRes);
	});

	it('should update language', () => {
        let language = "sample language";
        let sampleRes = { message: "language updated"};
		service.updateLanguage(language).subscribe(response => {
			expect(response).toEqual(sampleRes);
		});

		const req = httpMock.expectOne(req => req.method === 'PUT' && req.url === `${url}/updateLanguage?language=${language}`);
		req.flush(sampleRes);
	});

	it('should update profile', () => {
		service.updateProfile(data).subscribe(response => {
			expect(response).toEqual(data);
		});

		const req = httpMock.expectOne(req => req.method === 'PUT' && req.url === `${url}/updateProfile`);
		req.flush(data);
	});

    it('should retrieve profile information', () => {
		service.getProfile().subscribe(response => {
			expect(response).toEqual(data);
		});

		const req = httpMock.expectOne(req => req.method === 'GET' && req.url === `${url}/getProfile`);
		req.flush(data);
	});

});