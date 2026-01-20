import { Test, TestingModule } from '@nestjs/testing';
import { AuthController } from './auth.controller';
import { AuthService } from './auth.service';

describe('AuthController', () => {
  let controller: AuthController;
  let authService: any;

  const mockAuthService = {
    requestOtp: jest.fn().mockResolvedValue(undefined),
    verifyOtp: jest.fn().mockResolvedValue({ accessToken: 'token' }),
  };

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [AuthController],
      providers: [
        {
          provide: AuthService,
          useValue: mockAuthService,
        },
      ],
    }).compile();

    controller = module.get<AuthController>(AuthController);
    authService = module.get<AuthService>(AuthService);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });

  describe('requestOtp', () => {
    it('should request OTP', async () => {
      await controller.requestOtp('123');
      expect(authService.requestOtp).toHaveBeenCalledWith('123');
    });
  });

  describe('verifyOtp', () => {
    it('should verify OTP', async () => {
      const result = await controller.verifyOtp({ phone: '123', code: '1234' });
      expect(result.accessToken).toBe('token');
      expect(authService.verifyOtp).toHaveBeenCalledWith('123', '1234');
    });
  });
});
