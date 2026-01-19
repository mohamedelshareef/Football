import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  Patch,
  UseGuards,
  Request,
} from '@nestjs/common';
import { SupportService } from './support.service';
import { AuthGuard } from '@nestjs/passport';
import { TicketStatus } from './entities/support-ticket.entity';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { UserRole } from '../users/entities/user.entity';

@Controller('support')
@UseGuards(AuthGuard('jwt'))
export class SupportController {
  constructor(private readonly supportService: SupportService) { }

  @Post()
  async create(
    @Request() req,
    @Body() body: { subject: string; message: string },
  ) {
    return this.supportService.create(
      req.user.userId,
      body.subject,
      body.message,
    );
  }

  @Get('me')
  async findMyTickets(@Request() req) {
    return this.supportService.findMyTickets(req.user.userId);
  }

  @Get()
  @UseGuards(RolesGuard)
  @Roles(UserRole.ADMIN)
  async findAll() {
    return this.supportService.findAll();
  }

  @Patch(':id/status')
  async updateStatus(
    @Param('id') id: string,
    @Body() body: { status: TicketStatus },
  ) {
    return this.supportService.updateStatus(id, body.status);
  }
}
