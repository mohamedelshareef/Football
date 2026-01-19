import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { User } from './entities/user.entity';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private usersRepository: Repository<User>,
  ) { }

  async findOrCreateByPhone(phone: string): Promise<User> {
    let user = await this.usersRepository.findOne({ where: { phone } });
    if (!user) {
      user = this.usersRepository.create({ phone });
      await this.usersRepository.save(user);
    }
    return user;
  }

  async findOne(id: string): Promise<User> {
    return this.usersRepository.findOne({
      where: { id },
      relations: ['squadMemberships', 'squadMemberships.squad'],
    });
  }

  async updateProfile(
    id: string,
    displayName: string,
    avatarUrl: string,
  ): Promise<User> {
    const user = await this.findOne(id);
    if (!user) {
      throw new Error('User not found');
    }
    user.displayName = displayName;
    user.avatarUrl = avatarUrl;
    return this.usersRepository.save(user);
  }

  async findAll(): Promise<User[]> {
    return this.usersRepository.find({ order: { createdAt: 'DESC' } });
  }

  async updateRole(id: string, role: string): Promise<User> {
    const user = await this.findOne(id);
    if (!user) {
      throw new Error('User not found');
    }
    user.role = role;
    return this.usersRepository.save(user);
  }
}
