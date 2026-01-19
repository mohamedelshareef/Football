import { Module } from '@nestjs/common';
import { TypeOrmModule } from '@nestjs/typeorm';
import { SquadsService } from './squads.service';
import { SquadsController } from './squads.controller';
import { Squad } from './entities/squad.entity';
import { SquadMember } from './entities/squad-member.entity';

@Module({
    imports: [TypeOrmModule.forFeature([Squad, SquadMember])],
    controllers: [SquadsController],
    providers: [SquadsService],
    exports: [SquadsService],
})
export class SquadsModule { }
