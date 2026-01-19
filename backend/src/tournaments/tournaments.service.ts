import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { Tournament } from './entities/tournament.entity';

@Injectable()
export class TournamentsService {
  constructor(
    @InjectRepository(Tournament)
    private readonly tournamentRepository: Repository<Tournament>,
  ) {}

  async create(createTournamentDto: Partial<Tournament>): Promise<Tournament> {
    const tournament = this.tournamentRepository.create(createTournamentDto);
    return this.tournamentRepository.save(tournament);
  }

  async findAll(): Promise<Tournament[]> {
    return this.tournamentRepository.find({ where: { isActive: true } });
  }

  async findOne(id: string): Promise<Tournament> {
    return this.tournamentRepository.findOne({ where: { id } });
  }

  async update(
    id: string,
    updateTournamentDto: Partial<Tournament>,
  ): Promise<Tournament> {
    await this.tournamentRepository.update(id, updateTournamentDto);
    return this.findOne(id);
  }

  async remove(id: string): Promise<void> {
    await this.tournamentRepository.delete(id);
  }
}
