import {
  Controller,
  Post,
  Get,
  Body,
  UseGuards,
  Request,
} from '@nestjs/common';
import { PredictionsService } from './predictions.service';
import { AuthGuard } from '@nestjs/passport';

@Controller('predictions')
@UseGuards(AuthGuard('jwt'))
export class PredictionsController {
  constructor(private readonly predictionsService: PredictionsService) {}

  @Post()
  async submitPrediction(
    @Request() req,
    @Body() body: { matchId: string; homeScore: number; awayScore: number },
  ) {
    return this.predictionsService.submitPrediction(
      req.user.userId,
      body.matchId,
      body.homeScore,
      body.awayScore,
    );
  }

  @Get('me')
  async getMyPredictions(@Request() req) {
    return this.predictionsService.getMyPredictions(req.user.userId);
  }
}
