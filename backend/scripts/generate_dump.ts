require('dotenv').config();
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../src/app.module';
import { DataSource } from 'typeorm';
import * as fs from 'fs';

async function generateDump() {
    console.log('📄 Generating Readable Database Dump...');
    const app = await NestFactory.create(AppModule);
    await app.init();

    try {
        const dataSource = app.get(DataSource);

        const tables = [
            'users',
            'tournaments',
            'squads',
            'squad_members',
            'teams',
            'matches',
            'predictions'
        ];

        let dumpContent = `DATABASE CONTENT DUMP\nGenerated at: ${new Date().toISOString()}\n=====================\n\n`;

        for (const table of tables) {
            dumpContent += `\n--- TABLE: ${table.toUpperCase()} ---\n`;

            const rows = await dataSource.query(`SELECT * FROM "${table}"`);
            dumpContent += `Row Count: ${rows.length}\n`;

            if (rows.length > 0) {
                // Get headers
                const headers = Object.keys(rows[0]).join(' | ');
                dumpContent += `${headers}\n`;
                dumpContent += '-'.repeat(headers.length) + '\n';

                // Add rows (limit to 200 to avoid massive files if too big, but user asked for "all". I'll put all for now unless it's huge)
                // Predictions can be huge. Let's limit predictions specifically if > 500? 
                // The user said "all db contenes". I will give all.

                for (const row of rows) {
                    dumpContent += Object.values(row).map(v => {
                        if (v instanceof Date) return v.toISOString();
                        if (typeof v === 'object' && v !== null) return JSON.stringify(v);
                        return v;
                    }).join(' | ') + '\n';
                }
            } else {
                dumpContent += '(Empty)\n';
            }
        }

        fs.writeFileSync('db_dump.txt', dumpContent);
        console.log('✅ Dump written to db_dump.txt');

    } catch (error) {
        console.error('❌ Dump Failed:', error);
    } finally {
        await app.close();
    }
}

generateDump();
