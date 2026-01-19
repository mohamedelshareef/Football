import {
  Controller,
  Get,
  Post,
  Body,
  Param,
  UseGuards,
  Request,
} from '@nestjs/common';
import { TeamsService } from './teams.service';
import { AuthGuard } from '@nestjs/passport';

@Controller('teams')
@UseGuards(AuthGuard('jwt'))
export class TeamsController {
  constructor(private readonly teamsService: TeamsService) {}

  @Post()
  async create(
    @Request() req,
    @Body() body: { name: string; tournamentId: string; isPublic?: boolean },
  ) {
    return this.teamsService.create(
      body.name,
      body.tournamentId,
      req.user.userId,
      body.isPublic,
    );
  }

  @Get('public')
  async findPublic(@Request() req) {
    return this.teamsService.findPublicTeams();
  }

  @Post('join')
  async join(@Request() req, @Body() body: { code: string }) {
    return this.teamsService.join(body.code, req.user.userId);
  }

  @Get('me')
  async findMyTeams(@Request() req) {
    return this.teamsService.findUserTeams(req.user.userId);
  }

  @Get(':id')
  async findOne(@Param('id') id: string) {
    return this.teamsService.findOne(id);
  }
}
