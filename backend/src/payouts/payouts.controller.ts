import {
  Controller,
  Get,
  Post,
  Patch,
  Body,
  Param,
  UseGuards,
  Query,
  Req,
} from '@nestjs/common';
import { PayoutsService } from './payouts.service';
import { PayoutStatus } from './entities/payout.entity';
import { AuthGuard } from '@nestjs/passport';
import { RolesGuard } from '../auth/guards/roles.guard';
import { Roles } from '../auth/decorators/roles.decorator';
import { UserRole } from '../users/entities/user.entity';

@Controller('admin/payouts')
@UseGuards(AuthGuard('jwt'), RolesGuard)
@Roles(UserRole.ADMIN)
export class PayoutsController {
  constructor(private readonly payoutsService: PayoutsService) { }

  @Get()
  async findAll(@Query('status') status?: PayoutStatus) {
    return this.payoutsService.findAll(status);
  }

  @Patch(':id/process')
  async process(@Param('id') id: string, @Body('status') status: PayoutStatus) {
    return this.payoutsService.process(id, status);
  }
}

@Controller('payouts')
@UseGuards(AuthGuard('jwt'))
export class UserPayoutsController {
  constructor(private readonly payoutsService: PayoutsService) { }

  @Post()
  async requestPayout(@Req() req: any, @Body('amount') amount: number) {
    return this.payoutsService.create(req.user.id, amount);
  }
}
