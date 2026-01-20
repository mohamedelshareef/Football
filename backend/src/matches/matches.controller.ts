import {
  Controller,
  Get,
  Post,
  Patch,
  Param,
  Body,
  Query,
  UseGuards,
  ParseUUIDPipe,
} from '@nestjs/common';
import { MatchesService } from './matches.service';
import { Match, MatchStatus } from './entities/match.entity';
import { AuthGuard } from '@nestjs/passport';
import { RolesGuard } from '../auth/guards/roles.guard';

@Controller('matches')
@UseGuards(AuthGuard('jwt'))
export class MatchesController {
  constructor(private readonly matchesService: MatchesService) { }

  @Get()
  async findAll(@Query('tournamentId') tournamentId: string) {
    return this.matchesService.findAll(tournamentId);
  }

  // Admin only in real app
  @Post()
  @UseGuards(RolesGuard)
  async create(@Body() body: Partial<Match>) {
    return this.matchesService.create(body);
  }

  // Admin only in real app
  @Patch(':id/result')
  @UseGuards(RolesGuard)
  async updateResult(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() body: { homeScore: number; awayScore: number; status: MatchStatus },
  ) {
    return this.matchesService.updateResult(
      id,
      body.homeScore,
      body.awayScore,
      body.status,
    );
  }

  // Admin only - Update metadata (time, venue, etc.)
  @Patch(':id')
  @UseGuards(RolesGuard)
  async update(
    @Param('id', new ParseUUIDPipe()) id: string,
    @Body() body: Partial<Match>,
  ) {
    return this.matchesService.update(id, body);
  }
}
