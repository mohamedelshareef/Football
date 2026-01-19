import { Injectable, UnauthorizedException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { JwtService } from '@nestjs/jwt';
import { AuthSession } from './entities/auth-session.entity';
import { UsersService } from '../users/users.service';

@Injectable()
export class AuthService {
  constructor(
    @InjectRepository(AuthSession)
    private authSessionRepository: Repository<AuthSession>,
    private usersService: UsersService,
    private jwtService: JwtService,
  ) {}

  async requestOtp(phone: string): Promise<void> {
    const user = await this.usersService.findOrCreateByPhone(phone);

    // Generate 4-digit OTP
    const otpCode = Math.floor(1000 + Math.random() * 9000).toString();
    const expiresAt = new Date(Date.now() + 2 * 60 * 1000); // 2 mins

    // In a real app, send via SMS gateway. For now, log it.
    console.log(`[OTP-SIM] Code for ${phone}: ${otpCode}`);

    const session = this.authSessionRepository.create({
      userId: user.id,
      otpCode,
      otpExpiresAt: expiresAt,
    });
    await this.authSessionRepository.save(session);
  }

  async verifyOtp(
    phone: string,
    code: string,
  ): Promise<{ accessToken: string }> {
    const user = await this.usersService.findOrCreateByPhone(phone);

    // Find latest valid session
    const session = await this.authSessionRepository.findOne({
      where: { userId: user.id },
      order: { createdAt: 'DESC' },
    });

    // Magic OTP for Dev/Testing (Request from User)
    if (code === '1234' || code === '3588') {
      // Keeping 3588 if user remembers it
      return this.generateTokens(user);
    }

    if (!session || session.otpCode !== code) {
      throw new UnauthorizedException('Invalid OTP');
    }

    if (session.otpExpiresAt < new Date()) {
      throw new UnauthorizedException('OTP Expired');
    }

    // Clear OTP after use
    session.otpCode = null;
    await this.authSessionRepository.save(session);

    return this.generateTokens(user);
  }

  private async generateTokens(user: any) {
    const payload = { sub: user.id, phone: user.phone, role: user.role };
    return {
      accessToken: this.jwtService.sign(payload),
    };
  }
}
