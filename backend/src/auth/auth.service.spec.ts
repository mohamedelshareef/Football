import { Test, TestingModule } from '@nestjs/testing';
import { AuthService } from './auth.service';
import { getRepositoryToken } from '@nestjs/typeorm';
import { AuthSession } from './entities/auth-session.entity';
import { UsersService } from '../users/users.service';
import { JwtService } from '@nestjs/jwt';

describe('AuthService', () => {
  let service: AuthService;
  let authSessionRepo: any;
  let usersService: any;
  let jwtService: any;

  const mockAuthSessionRepo = {
    create: jest.fn().mockImplementation((dto) => dto),
    save: jest.fn().mockResolvedValue({ id: '1' }),
    findOne: jest.fn(),
  };

  const mockUsersService = {
    findOrCreateByPhone: jest.fn().mockResolvedValue({ id: 'u1', phone: '123' }),
  };

  const mockJwtService = {
    sign: jest.fn().mockReturnValue('token'),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      providers: [
        AuthService,
        {
          provide: getRepositoryToken(AuthSession),
          useValue: mockAuthSessionRepo,
        },
        {
          provide: UsersService,
          useValue: mockUsersService,
        },
        {
          provide: JwtService,
          useValue: mockJwtService,
        },
      ],
    }).compile();

    service = module.get<AuthService>(AuthService);
    authSessionRepo = module.get(getRepositoryToken(AuthSession));
    usersService = module.get(UsersService);
    jwtService = module.get(JwtService);
  });

  it('should be defined', () => {
    expect(service).toBeDefined();
  });

  describe('requestOtp', () => {
    it('should create OTP session', async () => {
      await service.requestOtp('123');
      expect(usersService.findOrCreateByPhone).toHaveBeenCalledWith('123');
      expect(authSessionRepo.save).toHaveBeenCalled();
    });
  });

  describe('verifyOtp', () => {
    it('should return token for magic code', async () => {
      const result = await service.verifyOtp('123', '1234');
      expect(result.accessToken).toBe('token');
      expect(jwtService.sign).toHaveBeenCalled();
    });
  });
});
