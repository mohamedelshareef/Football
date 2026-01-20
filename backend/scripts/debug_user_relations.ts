
import { DataSource } from 'typeorm';
import { User } from '../src/users/entities/user.entity';
import { SquadMember } from '../src/squads/entities/squad-member.entity';
import { Squad } from '../src/squads/entities/squad.entity';
import { Payout } from '../src/payouts/entities/payout.entity';
import { Prediction } from '../src/predictions/entities/prediction.entity';
import { SupportTicket } from '../src/support/entities/support-ticket.entity';
import { Notification } from '../src/notifications/entities/notification.entity';
import { ChatMessage } from '../src/chat/entities/chat_message.entity';
import { Match } from '../src/matches/entities/match.entity';
import { TeamMember } from '../src/teams/entities/team-member.entity';
import { Team } from '../src/teams/entities/team.entity';
import { Tournament } from '../src/tournaments/entities/tournament.entity';
import { config } from 'dotenv';
config();

const AppDataSource = new DataSource({
    type: 'postgres',
    host: process.env.DB_HOST || 'postgres',
    port: parseInt(process.env.DB_PORT) || 5432,
    username: process.env.DB_USERNAME || 'prediction_admin',
    password: process.env.DB_PASSWORD || 'secure_password_123',
    database: process.env.DB_NAME || 'football_prediction_db',
    entities: [
        User, SquadMember, Squad, Payout, Prediction, SupportTicket,
        Notification, ChatMessage, Match, TeamMember, Team, Tournament
    ],
    synchronize: false,
});

async function run() {
    await AppDataSource.initialize();
    console.log('Database connected');

    const userId = '6dc7a684-867a-472e-9e03-e2d047fc8ea3';
    const repo = AppDataSource.getRepository(User);

    try {
        const user = await repo.findOne({
            where: { id: userId },
            relations: ['squadMemberships', 'squadMemberships.squad'],
        });

        console.log('=== User Query Result ===');
        if (!user) {
            console.log('User not found');
        } else {
            console.log(`User found: ${user.phone}`);
            console.log(`SquadMemberships:`, user.squadMemberships);
            if (user.squadMemberships && user.squadMemberships.length > 0) {
                console.log(`Squad Relation Loaded:`, user.squadMemberships[0].squad ? 'YES' : 'NO');
                if (user.squadMemberships[0].squad) {
                    console.log(`Squad Name: ${user.squadMemberships[0].squad.name}`);
                }
            } else {
                console.log('No squad memberships found via TypeORM relations.');
            }
        }
    } catch (error) {
        console.error('Query Error:', error);
    } finally {
        await AppDataSource.destroy();
    }
}

run().catch((err) => console.error(err));
