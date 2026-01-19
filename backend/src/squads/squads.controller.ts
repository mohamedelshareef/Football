import {
    Controller,
    Post,
    Body,
    UseGuards,
    Request,
    Get,
    Param,
} from '@nestjs/common';
import { AuthGuard } from '@nestjs/passport';
import { SquadsService } from './squads.service';

@Controller('squads')
@UseGuards(AuthGuard('jwt'))
export class SquadsController {
    constructor(private readonly squadsService: SquadsService) { }

    @Post()
    async create(@Request() req, @Body() body: { name: string; tournamentId: string }) {
        return this.squadsService.create(body.name, body.tournamentId, req.user.userId);
    }

    @Post('join')
    async join(@Request() req, @Body() body: { code: string }) {
        return this.squadsService.join(body.code, req.user.userId);
    }

    @Get('me')
    async findMySquads(@Request() req) {
        return this.squadsService.findMySquads(req.user.userId);
    }

    @Get(':id')
    async findOne(@Param('id') id: string) {
        return this.squadsService.findOne(id);
    }
}
