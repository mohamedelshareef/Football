require('dotenv').config();
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../src/app.module';
import { DataSource } from 'typeorm';
import { UsersService } from '../src/users/users.service';
import { TournamentsService } from '../src/tournaments/tournaments.service';
import { MatchesService } from '../src/matches/matches.service';
import { TeamsService } from '../src/teams/teams.service';
import { SquadsService } from '../src/squads/squads.service';
import { MatchStatus } from '../src/matches/entities/match.entity';
import { Prediction } from '../src/predictions/entities/prediction.entity';

async function seed() {
    console.log('🌱 Starting Datafeed Seeding Process...');
    const app = await NestFactory.create(AppModule);
    await app.init();

    try {
        const dataSource = app.get(DataSource);
        const usersService = app.get(UsersService);
        const tournamentsService = app.get(TournamentsService);
        const matchesService = app.get(MatchesService);
        const teamsService = app.get(TeamsService);
        const squadsService = app.get(SquadsService);
        const predictionRepo = dataSource.getRepository(Prediction);

        // 1. Wipe Database
        console.log('🧹 Wiping Database...');
        // Order matters for Foreign Keys
        const entities = [
            'predictions',
            'support_tickets',
            'notifications',
            'payouts',
            'chat_messages',
            'matches',
            'team_members',
            'teams',
            'squad_members',
            'squads',
            'tournaments',
            'users'
        ];

        for (const entity of entities) {
            try {
                await dataSource.query(`TRUNCATE TABLE "${entity}" CASCADE;`);
            } catch (e) {
                console.log(`⚠️  Could not truncate ${entity} (might be empty or missing)`);
            }
        }
        console.log('✨ Database Wiped.');

        // 2. Create Tournaments
        console.log('🏆 Creating Tournaments...');
        const tournamentsData = [
            { name: 'Euro 2024', startDate: '2024-06-14', endDate: '2024-07-14', isActive: true },
            { name: 'Africa Cup 2025', startDate: '2025-12-21', endDate: '2026-01-18', isActive: true },
            { name: 'Asian Cup 2027', startDate: '2027-01-15', endDate: '2027-02-15', isActive: true },
        ];

        const createdTournaments = [];
        for (const t of tournamentsData) {
            const created = await tournamentsService.create(t);
            createdTournaments.push(created);
        }
        console.log(`✅ Created ${createdTournaments.length} Tournaments`);

        // 3. Create Users to be Admins for National Teams
        // We'll just create one system admin for this
        const sysAdmin = await usersService.findOrCreateByPhone('9000000000');
        await usersService.updateProfile(sysAdmin.id, 'System Admin', 'assets/images/avatars/default.png');
        await usersService.updateRole(sysAdmin.id, 'ADMIN');

        // 4. Create "Real" Teams for Matches
        console.log('🏳️ Creating National Teams...');
        const realTeams = [];
        // Map teams to specific tournaments for realism
        const euroTeams = ['Germany', 'Spain', 'France', 'Italy', 'England', 'Portugal', 'Netherlands', 'Belgium'];
        const africaTeams = ['Egypt', 'Morocco', 'Senegal', 'Nigeria', 'Algeria', 'Ivory Coast', 'Cameroon', 'Ghana'];
        const asiaTeams = ['Japan', 'South Korea', 'Iran', 'Australia', 'Saudi Arabia', 'Qatar', 'Iraq', 'Uzbekistan'];

        const createTeamsForTournament = async (names: string[], tourneyId: string) => {
            for (const name of names) {
                const team = await teamsService.create(name, tourneyId, sysAdmin.id, true);
                realTeams.push(team);
            }
        };

        await createTeamsForTournament(euroTeams, createdTournaments[0].id); // Euro
        await createTeamsForTournament(africaTeams, createdTournaments[1].id); // Africa
        await createTeamsForTournament(asiaTeams, createdTournaments[2].id); // Asia

        console.log(`✅ Created ${realTeams.length} National Teams`);

        // 5. Create Matches with Specific Ratios
        console.log('⚽ Creating Matches...');
        const allMatches = [];

        for (const tournament of createdTournaments) {
            const tourneyTeams = realTeams.filter(t => t.tournamentId === tournament.id);
            // Generate round-robin pairings
            const pairings = [];
            for (let i = 0; i < tourneyTeams.length; i++) {
                for (let j = i + 1; j < tourneyTeams.length; j++) {
                    pairings.push({ home: tourneyTeams[i], away: tourneyTeams[j] });
                }
            }

            // Shuffle pairings
            pairings.sort(() => Math.random() - 0.5);

            // Take first 20 matches per tournament or all if less
            const matchCount = Math.min(20, pairings.length);
            const matchesToCreate = pairings.slice(0, matchCount);

            // Calculate Status Counts
            const completedCount = Math.floor(matchesToCreate.length * 0.5); // 50%
            const upcomingSoonCount = Math.floor(matchesToCreate.length * 0.2); // 20%
            const futureCount = matchesToCreate.length - completedCount - upcomingSoonCount; // Rest (Should be ~30%)

            let currentIdx = 0;

            // Helper to create match
            const createMatch = async (pairing, status: MatchStatus, dateOffset: number) => {
                const matchDate = new Date();
                matchDate.setDate(matchDate.getDate() + dateOffset); // Offset from NOW

                const homeScore = status === MatchStatus.FINISHED ? Math.floor(Math.random() * 4) : null;
                const awayScore = status === MatchStatus.FINISHED ? Math.floor(Math.random() * 4) : null;

                const match = await matchesService.create({
                    tournamentId: tournament.id,
                    homeTeamId: pairing.home.id,
                    awayTeamId: pairing.away.id,
                    startTime: matchDate,
                    status: status,
                    homeScore: homeScore,
                    awayScore: awayScore
                });
                return match;
            };

            // 1. Completed Matches (Past dates: -1 to -10 days)
            for (let i = 0; i < completedCount; i++) {
                allMatches.push(await createMatch(matchesToCreate[currentIdx++], MatchStatus.FINISHED, -1 * (Math.floor(Math.random() * 10) + 1)));
            }

            // 2. Upcoming Soon (In 2 days = +2 days)
            for (let i = 0; i < upcomingSoonCount; i++) {
                allMatches.push(await createMatch(matchesToCreate[currentIdx++], MatchStatus.SCHEDULED, 2));
            }

            // 3. Future Matches (+5 to +20 days)
            for (let i = 0; i < futureCount; i++) {
                allMatches.push(await createMatch(matchesToCreate[currentIdx++], MatchStatus.SCHEDULED, 5 + Math.floor(Math.random() * 15)));
            }
        }
        console.log(`✅ Created ${allMatches.length} Matches`);


        // 6. Create Squads & Users
        console.log('👥 Creating Users & Squads...');
        const createdUsers = [];
        let userCounter = 1;

        // Helper to generate phone
        const getPhone = (num: number) => `91000${num.toString().padStart(4, '0')}`;

        // Squad Configuration: 5 squads of 5, 3 squads of 3
        const squadConfigs = [
            { name: 'Alpha Squad', size: 5, tournament: createdTournaments[0] },
            { name: 'Beta Legend', size: 5, tournament: createdTournaments[0] },
            { name: 'Gamma Force', size: 5, tournament: createdTournaments[1] },
            { name: 'Delta Elite', size: 5, tournament: createdTournaments[1] },
            { name: 'Epsilon Pro', size: 5, tournament: createdTournaments[2] },
            { name: 'Zeta Crew', size: 3, tournament: createdTournaments[0] },
            { name: 'Eta Squad', size: 3, tournament: createdTournaments[1] },
            { name: 'Theta Team', size: 3, tournament: createdTournaments[2] },
        ];

        for (const config of squadConfigs) {
            // A. Create Captain
            const captPhone = getPhone(userCounter++);
            const captain = await usersService.findOrCreateByPhone(captPhone);
            await usersService.updateProfile(
                captain.id,
                `Capt ${config.name.split(' ')[0]}`, // e.g. "Capt Alpha"
                'assets/images/avatars/default.png'
            );
            createdUsers.push(captain);

            // B. Create Squad
            const squad = await squadsService.create(
                config.name,
                config.tournament.id,
                captain.id
            );

            // C. Create Members
            const membersToCreate = config.size - 1; // Subtract captain
            for (let i = 0; i < membersToCreate; i++) {
                const memPhone = getPhone(userCounter++);
                const member = await usersService.findOrCreateByPhone(memPhone);
                await usersService.updateProfile(
                    member.id,
                    `Mem ${i + 1} ${config.name.split(' ')[0]}`, // e.g. "Mem 1 Alpha"
                    'assets/images/avatars/default.png'
                );
                await squadsService.join(squad.code, member.id);
                createdUsers.push(member);
            }
        }
        console.log(`✅ Created ${squadConfigs.length} Squads with ${createdUsers.length} Users`);


        // 7. Predictions for Past Matches
        console.log('🔮 Generating Predictions for Past Matches...');
        let predCount = 0;
        const finishedMatches = allMatches.filter(m => m.status === MatchStatus.FINISHED);

        for (const match of finishedMatches) {
            for (const user of createdUsers) {
                const homePred = Math.floor(Math.random() * 4);
                const awayPred = Math.floor(Math.random() * 4);

                const pred = predictionRepo.create({
                    userId: user.id,
                    matchId: match.id,
                    homeScore: homePred,
                    awayScore: awayPred,
                    isJoker: Math.random() < 0.1 // 10% chance of joker
                });
                await predictionRepo.save(pred);
                predCount++;
            }
            // Ensure match has result (Service create might have already set it, but ensuring here)
            await matchesService.updateResult(match.id, match.homeScore, match.awayScore, MatchStatus.FINISHED);
        }
        console.log(`✅ Created ${predCount} Predictions`);

        console.log('🚀 Datafeed Complete!');

    } catch (error) {
        console.error('❌ Datafeed Failed:', error);
    } finally {
        await app.close();
    }
}

seed();
