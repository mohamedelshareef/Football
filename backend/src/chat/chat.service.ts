import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { ChatMessage } from './entities/chat_message.entity';

@Injectable()
export class ChatService {
  constructor(
    @InjectRepository(ChatMessage)
    private chatRepository: Repository<ChatMessage>,
  ) {}

  async createMessage(
    teamId: string,
    userId: string,
    content: string,
  ): Promise<ChatMessage> {
    const message = this.chatRepository.create({
      teamId,
      userId,
      content,
    });
    return this.chatRepository.save(message);
  }

  async getMessages(
    teamId: string,
    limit: number = 50,
  ): Promise<ChatMessage[]> {
    return this.chatRepository.find({
      where: { teamId },
      order: { createdAt: 'DESC' },
      take: limit,
      relations: ['user'], // Include user details for display
    });
  }
}
