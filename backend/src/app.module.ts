import { Module } from '@nestjs/common';
// import { ConfigModule } from '@nestjs/config'; // Removed ConfigModule
import { TypeOrmModule } from '@nestjs/typeorm';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { User } from './users/entities/user.entity';
import { AuthSession } from './auth/entities/auth-session.entity';
import { Tournament } from './tournaments/entities/tournament.entity';
import { Team } from './teams/entities/team.entity';
import { TeamMember } from './teams/entities/team-member.entity';
import { Match } from './matches/entities/match.entity';
import { Prediction } from './predictions/entities/prediction.entity';
import { SystemSetting } from './system-settings/entities/system_setting.entity';
import { ChatMessage } from './chat/entities/chat_message.entity'; // Restored Import
import { Notification } from './notifications/entities/notification.entity';
import { AuthModule } from './auth/auth.module';
import { UsersModule } from './users/users.module';
import { TournamentsModule } from './tournaments/tournaments.module';
import { TeamsModule } from './teams/teams.module';
import { MatchesModule } from './matches/matches.module';
import { PredictionsModule } from './predictions/predictions.module';
import { LeaderboardModule } from './leaderboard/leaderboard.module';
import { ChatModule } from './chat/chat.module';
import { AdminModule } from './admin/admin.module';
import { SystemSettingsModule } from './system-settings/system_settings.module';
import { NotificationsModule } from './notifications/notifications.module';
import { SupportTicket } from './support/entities/support-ticket.entity';
import { SupportModule } from './support/support.module';
import { PayoutsModule } from './payouts/payouts.module';
import { Payout } from './payouts/entities/payout.entity';
import { Squad } from './squads/entities/squad.entity';
import { SquadMember } from './squads/entities/squad-member.entity';
import { SquadsModule } from './squads/squads.module';

@Module({
  imports: [
    // ConfigModule.forRoot(), // Load .env
    TypeOrmModule.forRoot({
      type: 'postgres',
      host: process.env.DB_HOST || 'localhost',
      port: parseInt(process.env.DB_PORT, 10) || 5432,
      username: process.env.DB_USERNAME || 'postgres',
      password: process.env.DB_PASSWORD || 'postgres',
      database: process.env.DB_NAME || 'world_cup_db',
      entities: [
        User,
        AuthSession,
        Tournament,
        Team,
        TeamMember,
        Match,
        Prediction,
        ChatMessage,
        SystemSetting,
        Notification,
        SupportTicket,
        Payout,
        Squad,
        SquadMember,
      ],
      synchronize: true,
    }),
    AuthModule,
    UsersModule,
    TournamentsModule,
    TeamsModule,
    MatchesModule,
    PredictionsModule,
    LeaderboardModule,
    ChatModule,
    AdminModule,
    SystemSettingsModule,
    NotificationsModule,
    SupportModule,
    PayoutsModule,
    SquadsModule,
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule { }
