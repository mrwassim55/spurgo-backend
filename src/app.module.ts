import { Module, ValidationPipe } from '@nestjs/common';
import { APP_PIPE } from '@nestjs/core';
import { TypeOrmModule } from '@nestjs/typeorm';
import { ConfigModule } from '@nestjs/config';
import * as fs from 'fs';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { AuthModule } from './modules/auth/auth.module';
import { RequestsModule } from './modules/requests/requests.module';
import { OffersModule } from './modules/offers/offers.module';
import { CloudinaryModule } from './modules/cloudinary/cloudinary.module';
import { UsersModule } from './modules/users/users.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { ReportsModule } from './modules/reports/reports.module';
import { PaymentsModule } from './modules/payments/payments.module';
import { PopupsModule } from './modules/popups/popups.module';
import { MarketplaceModule } from './modules/marketplace/marketplace.module';
import { CategoriesModule } from './modules/categories/categories.module';
import { AiController } from './modules/ai/ai.controller';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRootAsync({
      imports: [ConfigModule],
      useFactory: () => {
        const syncEnabled = process.env.DB_SYNCHRONIZE !== 'false';
        const url = process.env.DATABASE_URL;
        if (url) {
          const useSsl =
            process.env.DB_SSL === 'true' ||
            (url.includes('sslmode=require') && !url.includes('sslmode=disable'));
          return {
            type: 'postgres',
            url: url,
            entities: [__dirname + '/**/*.entity{.ts,.js}'],
            synchronize: syncEnabled,
            dropSchema: false,
            ssl: useSsl ? { rejectUnauthorized: false } : false,
          };
        }

        const dbHost = process.env.DB_HOST;
        const dbPort = process.env.DB_PORT;
        const dbUser = process.env.DB_USERNAME;
        const dbPass = process.env.DB_PASSWORD;
        const dbName = process.env.DB_DATABASE;

        if (dbHost && dbUser && dbPass && dbName) {
          return {
            type: 'postgres',
            host: dbHost,
            port: dbPort ? parseInt(dbPort, 10) : 5432,
            username: dbUser,
            password: dbPass,
            database: dbName,
            entities: [__dirname + '/**/*.entity{.ts,.js}'],
            synchronize: syncEnabled,
            dropSchema: false,
          };
        }

        const sqlitePath =
          process.env.DATABASE_PATH ||
          (fs.existsSync('/app/data') ? '/app/data/spurgo.db' : 'spurgo.db');
        console.warn(
          `[DATABASE] No Postgres DATABASE_URL or DB_* credentials found. Using SQLite database at "${sqlitePath}".`,
        );
        return {
          type: 'sqlite',
          database: sqlitePath,
          entities: [__dirname + '/**/*.entity{.ts,.js}'],
          synchronize: syncEnabled,
          dropSchema: false,
        };
      },
    }),
    AuthModule,
    RequestsModule,
    OffersModule,
    CloudinaryModule,
    UsersModule,
    NotificationsModule,
    ReportsModule,
    PaymentsModule,
    PopupsModule,
    MarketplaceModule,
    CategoriesModule,
  ],
  controllers: [AppController, AiController],
  providers: [
    AppService,
    // Enforce the DTO rules (a bad body is a clear 400 instead of a database 500). Fields are never
    // stripped or converted, so whatever the apps send keeps reaching the services unchanged.
    {
      provide: APP_PIPE,
      useValue: new ValidationPipe({ whitelist: false, transform: false, forbidUnknownValues: false }),
    },
  ],
})
export class AppModule {}
