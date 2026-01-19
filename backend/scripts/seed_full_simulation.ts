require('dotenv').config();
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../src/app.module';
import { DataSource } from 'typeorm';
import { UsersService } from '../src/users/users.service';
import { TournamentsService } from '../src/tournaments/tournaments.service';
import { MatchesService } from '../src/matches/matches.service';
import { TeamsService } from '../src/teams/teams.service';
import { SquadsService } from '../src/squads/squads.service';
import { PredictionsService } from '../src/predictions/predictions.service';
import { MatchStatus } from '../src/matches/entities/match.entity';
import { Prediction } from '../src/predictions/entities/prediction.entity';
import * as fs from 'fs';

async function seed() {
    console.log('🌱 Starting Full Database Seeding...');
    const app = await NestFactory.create(AppModule);
    await app.init();

    try {
        const dataSource = app.get(DataSource);
        const usersService = app.get(UsersService);
        const tournamentsService = app.get(TournamentsService);
        const matchesService = app.get(MatchesService);
        const teamsService = app.get(TeamsService);
        const squadsService = app.get(SquadsService);
        const predictionsService = app.get(PredictionsService);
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
            { name: 'Asian Cup 2027', startDate: '2027-01-15', endDate: '2027-02-15', isActive: true },
            { name: 'Africa Cup 2025', startDate: '2025-12-21', endDate: '2026-01-18', isActive: true },
        ];

        const createdTournaments = [];
        for (const t of tournamentsData) {
            const created = await tournamentsService.create(t);
            createdTournaments.push(created);
        }
        console.log(`✅ Created ${createdTournaments.length} Tournaments`);

        // 3. Create Users & Squads Structure
        console.log('👥 Creating Users & Squads...');

        const createdUsers = [];
        const createdSquads = [];
        let userCount = 0;

        const teamConfigs = [
            { name: 'Eagles Squad', tournament: createdTournaments[0] }, // Euro
            { name: 'Lions Pack', tournament: createdTournaments[0] }, // Euro
            { name: 'Falcons Guild', tournament: createdTournaments[1] }, // Asia
            { name: 'Tigers Clan', tournament: createdTournaments[1] }, // Asia
            { name: 'Rhinos Club', tournament: createdTournaments[2] }, // Africa
        ];

        for (const config of teamConfigs) {
            // A. Create Captain
            userCount++;
            const captPhone = `900000${userCount.toString().padStart(2, '0')}`;
            const captain = await usersService.findOrCreateByPhone(captPhone);
            await usersService.updateProfile(
                captain.id,
                `User ${userCount} (Capt - ${config.name})`,
                'assets/images/avatars/default.png'
            );
            createdUsers.push(captain);

            // B. Create Squad (Captain is owner)
            // Signature: create(name, tournamentId, userId)
            const squad = await squadsService.create(
                config.name,
                config.tournament.id,
                captain.id
            );
            createdSquads.push(squad);

            // C. Create 4 Members
            for (let i = 0; i < 4; i++) {
                userCount++;
                const memPhone = `900000${userCount.toString().padStart(2, '0')}`;
                const member = await usersService.findOrCreateByPhone(memPhone);
                await usersService.updateProfile(
                    member.id,
                    `User ${userCount} (${config.name})`,
                    'assets/images/avatars/default.png'
                );

                // Join Squad
                // Signature: join(code, userId)
                await squadsService.join(squad.code, member.id);
                createdUsers.push(member);
            }
        }
        console.log(`✅ Created ${createdSquads.length} User Squads & ${createdUsers.length} Users`);

        // 4. Create "Real" Teams for Matches
        // These are the teams that play matches (Countries)
        // We need an admin/owner for them. Let's use the first user.
        const adminId = createdUsers[0].id;
        const realTeams = [];
        const countryNames = ['France', 'Germany', 'Spain', 'Italy', 'Brazil', 'Argentina', 'Japan', 'Korea', 'Egypt', 'Morocco'];

        for (const [index, tName] of countryNames.entries()) {
            let tId = createdTournaments[0].id; // Euro
            if (index >= 6 && index < 8) tId = createdTournaments[1].id; // Asia
            if (index >= 8) tId = createdTournaments[2].id; // Africa

            const team = await teamsService.create(
                tName,
                tId,
                adminId,
                true // isPublic
            );
            realTeams.push(team);
        }
        console.log(`✅ Created ${realTeams.length} National Teams`);

        // 5. Create Matches
        console.log('⚽ Creating Matches...');
        const allMatches = [];

        for (const tournament of createdTournaments) {
            const tourneyTeams = realTeams.filter(t => t.tournamentId === tournament.id);
            if (tourneyTeams.length < 2) continue;

            for (let i = 0; i < 10; i++) {
                const home = tourneyTeams[i % tourneyTeams.length];
                const away = tourneyTeams[(i + 1) % tourneyTeams.length];

                const isFinished = i < 5;
                const matchDate = new Date();
                matchDate.setDate(matchDate.getDate() + (isFinished ? -i - 1 : i + 1));

                const match = await matchesService.create({
                    tournamentId: tournament.id,
                    homeTeamId: home.id,
                    awayTeamId: away.id,
                    startTime: matchDate,
                    status: isFinished ? MatchStatus.FINISHED : MatchStatus.SCHEDULED,
                    homeScore: isFinished ? Math.floor(Math.random() * 4) : null,
                    awayScore: isFinished ? Math.floor(Math.random() * 4) : null,
                });

                allMatches.push(match);
            }
        }
        console.log(`✅ Created ${allMatches.length} Matches`);

        // 6. Create Predictions
        console.log('🎲 Generating Predictions...');
        let predictionCount = 0;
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
                    isJoker: Math.random() < 0.1
                });
                await predictionRepo.save(pred);
                predictionCount++;
            }
            await matchesService.updateResult(match.id, match.homeScore, match.awayScore, MatchStatus.FINISHED);
        }
        console.log(`✅ Created ${predictionCount} Predictions`);

        // 7. Generate Dump
        console.log('📄 Generating Data Dump...');
        const dump = `
DATABASE CONTENTS DUMP
======================
Generated at: ${new Date().toISOString()}

TOURNAMENTS: ${createdTournaments.length}
TOURNAMENTS: ${createdTournaments.length}
SQUADS: ${createdSquads.length}
TEAMS (Countries): ${realTeams.length}
USERS: ${createdUsers.length}
MATCHES: ${allMatches.length}
PREDICTIONS: ${predictionCount}

DETAILS:
--------
Users:
${createdUsers.map(u => `- ${u.displayName} (${u.phone})`).slice(0, 10).join('\n')}
... and ${createdUsers.length - 10} more.

Tournaments:
${createdTournaments.map(t => `- ${t.name}`).join('\n')}

Matches (Sample):
${allMatches.slice(0, 5).map(m => `- [${m.status}] ${m.homeTeam.name} vs ${m.awayTeam.name} (${m.homeScore ?? '-'} - ${m.awayScore ?? '-'})`).join('\n')}
`;

        fs.writeFileSync('db_dump.txt', dump);
        console.log('💾 Dump saved to db_dump.txt');

    } catch (error) {
        console.error('❌ Seeding Failed:', error);
    } finally {
        await app.close();
    }
}

seed();
