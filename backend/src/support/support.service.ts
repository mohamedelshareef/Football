import { Injectable, NotFoundException } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { SupportTicket, TicketStatus } from './entities/support-ticket.entity';

@Injectable()
export class SupportService {
  constructor(
    @InjectRepository(SupportTicket)
    private readonly ticketRepository: Repository<SupportTicket>,
  ) {}

  async create(
    userId: string,
    subject: string,
    message: string,
  ): Promise<SupportTicket> {
    const ticket = this.ticketRepository.create({
      userId,
      subject,
      message,
    });
    return this.ticketRepository.save(ticket);
  }

  async findAll(): Promise<SupportTicket[]> {
    return this.ticketRepository.find({
      relations: ['user'],
      order: { createdAt: 'DESC' },
    });
  }

  async findMyTickets(userId: string): Promise<SupportTicket[]> {
    return this.ticketRepository.find({
      where: { userId },
      order: { createdAt: 'DESC' },
    });
  }

  async findOne(id: string): Promise<SupportTicket> {
    return this.ticketRepository.findOne({
      where: { id },
      relations: ['user'],
    });
  }

  async updateStatus(id: string, status: TicketStatus): Promise<SupportTicket> {
    const ticket = await this.findOne(id);
    if (!ticket) {
      throw new NotFoundException('Ticket not found');
    }
    ticket.status = status;
    return this.ticketRepository.save(ticket);
  }
}
