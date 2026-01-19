import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SystemSettingsController } from './system_settings.controller';
import { SystemSettingsService } from './system_settings.service';
import { SystemSetting } from './entities/system_setting.entity';

@Module({
  imports: [TypeOrmModule.forFeature([SystemSetting])],
  controllers: [SystemSettingsController],
  providers: [SystemSettingsService],
  exports: [SystemSettingsService], // Export so other modules can check flags
})
export class SystemSettingsModule {}
