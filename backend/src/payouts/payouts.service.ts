import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Payout, PayoutStatus } from './entities/payout.entity';

@Injectable()
export class PayoutsService {
  constructor(
    @InjectRepository(Payout)
    private readonly payoutRepository: Repository<Payout>,
  ) {}

  async findAll(status?: PayoutStatus): Promise<Payout[]> {
    const where = status ? { status } : {};
    return this.payoutRepository.find({
      where,
      relations: ['user'],
      order: { requestedAt: 'DESC' },
    });
  }

  async create(userId: string, amount: number): Promise<Payout> {
    const payout = this.payoutRepository.create({
      userId,
      amount,
      status: PayoutStatus.PENDING,
    });
    return this.payoutRepository.save(payout);
  }

  async process(id: string, status: PayoutStatus): Promise<Payout> {
    const payout = await this.payoutRepository.findOne({ where: { id } });
    if (!payout) {
      throw new NotFoundException('Payout request not found');
    }

    payout.status = status;
    return this.payoutRepository.save(payout);
  }
}
