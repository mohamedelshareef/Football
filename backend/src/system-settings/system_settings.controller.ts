import { Controller, Get, Body, Patch, Param, UseGuards } from '@nestjs/common';
import { SystemSettingsService } from './system_settings.service';
import { RolesGuard } from '../auth/guards/roles.guard';
import { JwtAuthGuard } from '../auth/guards/jwt-auth.guard';

@Controller('system-settings')
export class SystemSettingsController {
  constructor(private readonly settingsService: SystemSettingsService) {}

  @Get()
  @UseGuards(JwtAuthGuard, RolesGuard)
  async findAll() {
    return this.settingsService.findAll();
  }

  @Patch(':key')
  @UseGuards(JwtAuthGuard, RolesGuard)
  async update(@Param('key') key: string, @Body() body: { value: string }) {
    return this.settingsService.update(key, body.value);
  }
}
