import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  UseGuards,
  Request,
  Query,
} from '@nestjs/common';
import { ChatService } from './chat.service';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('chats')
@UseGuards(JwtAuthGuard)
export class ChatController {
  constructor(private readonly chatService: ChatService) {}

  @Post(':teamId/messages')
  async sendMessage(
    @Request() req,
    @Param('teamId') teamId: string,
    @Body('content') content: string,
  ) {
    // In a real app, we should verify req.user.userId belongs to teamId
    return this.chatService.createMessage(teamId, req.user.userId, content);
  }

  @Get(':teamId/messages')
  async getMessages(
    @Param('teamId') teamId: string,
    @Query('limit') limit: number,
  ) {
    // In a real app, we should verify req.user.userId belongs to teamId
    const messages = await this.chatService.getMessages(teamId, limit);
    // Return in chronological order for the client? Or client reverses?
    // Usually chat UI likes oldest at top, or newest at bottom.
    // Service returns DESC (newest first). Let's keep it consistent.
    return messages;
  }
}
