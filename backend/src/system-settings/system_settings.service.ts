import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { SystemSetting } from './entities/system_setting.entity';

@Injectable()
export class SystemSettingsService {
  constructor(
    @InjectRepository(SystemSetting)
    private settingsRepository: Repository<SystemSetting>,
  ) {}

  async findAll(): Promise<SystemSetting[]> {
    return this.settingsRepository.find({ order: { key: 'ASC' } });
  }

  async update(key: string, value: string): Promise<SystemSetting> {
    let setting = await this.settingsRepository.findOne({ where: { key } });
    if (!setting) {
      // Auto-create if not exists? Or throw? Let's auto-create for now to be robust
      setting = this.settingsRepository.create({ key, value });
    } else {
      setting.value = value;
    }
    return this.settingsRepository.save(setting);
  }

  // Helper to get typed value
  async getValue(key: string): Promise<any> {
    const setting = await this.settingsRepository.findOne({ where: { key } });
    if (!setting) return null;
    if (setting.type === 'boolean') return setting.value === 'true';
    if (setting.type === 'number') return Number(setting.value);
    return setting.value;
  }
}
