import { NestFactory, Reflector } from '@nestjs/core';
import { ClassSerializerInterceptor } from '@nestjs/common';
import { AppModule } from './app.module';
import { NestExpressApplication } from '@nestjs/platform-express';
import { LoggingInterceptor } from './common/interceptors/logging.interceptor';
import * as fs from 'fs';
import * as path from 'path';
import { DataSource } from 'typeorm';
import { seedDemoOrders } from './seed-demo-orders';

async function bootstrap() {
  const dbPath = process.env.DATABASE_PATH || 'spurgo.db';
  const dbDir = path.dirname(dbPath);
  if (dbDir && dbDir !== '.' && !fs.existsSync(dbDir)) {
    fs.mkdirSync(dbDir, { recursive: true });
  }

  const uploadsDir = path.join(process.cwd(), 'uploads');
  if (!fs.existsSync(uploadsDir)) {
    fs.mkdirSync(uploadsDir, { recursive: true });
  }

  const app = await NestFactory.create<NestExpressApplication>(AppModule);
  app.enableShutdownHooks();
  app.disable('x-powered-by');
  app.set('trust proxy', 1); // TLS ends at the proxy: keeps req.protocol 'https' in payment callback URLs
  app.use((req: any, res: any, next: any) => {
    res.setHeader('X-Frame-Options', 'SAMEORIGIN');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.setHeader('X-XSS-Protection', '1; mode=block');
    res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
    res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
    next();
  });

  // Lightweight sliding-window rate limiter on public auth endpoints to block brute-force & OTP abuse.
  const authHits = new Map<string, { count: number; resetAt: number }>();
  const authRatePaths = new Set([
    '/api/auth/login',
    '/api/auth/register',
    '/api/auth/forgot-password',
    '/api/auth/resend-otp',
    '/api/auth/verify-otp',
    '/api/auth/verify-reset-otp',
    '/api/auth/reset-password',
  ]);
  setInterval(() => {
    const now = Date.now();
    for (const [k, v] of authHits) {
      if (v.resetAt <= now) authHits.delete(k);
    }
  }, 60_000).unref();
  app.use((req: any, res: any, next: any) => {
    if (req.method === 'POST' && authRatePaths.has(req.path)) {
      const ip = req.ip || req.socket?.remoteAddress || 'unknown';
      const key = `${ip}:${req.path}`;
      const now = Date.now();
      const entry = authHits.get(key);
      if (!entry || entry.resetAt <= now) {
        authHits.set(key, { count: 1, resetAt: now + 60_000 });
      } else {
        entry.count += 1;
        if (entry.count > 20) {
          return res.status(429).json({
            statusCode: 429,
            message: 'Too many requests. Please wait a minute and try again.',
          });
        }
      }
    }
    next();
  });

  app.useBodyParser('json', {
    limit: '10mb', // base64 photos for /ai/analyze-part
    verify: (req: any, _res: any, buf: Buffer) => {
      req.rawBody = buf;
    },
  });
  app.use(require('compression')()); // the proxy in front doesn't compress; the web app alone goes from 5.5 MB to ~1.5 MB
  // Serve static uploaded files locally (sandboxed so uploaded files cannot execute scripts)
  const express = require('express');
  app.use('/uploads', (_req: any, res: any, next: any) => {
    res.setHeader('Content-Security-Policy', "default-src 'none'; sandbox");
    res.setHeader('X-Content-Type-Options', 'nosniff');
    next();
  }, express.static(uploadsDir));

  // Serve the compiled Angular Landing Page at root (/) and Admin Dashboard at /admin & /login
  const landingDistDir = path.join(process.cwd(), 'landing-dist');
  const adminDistDir = path.join(process.cwd(), 'admin-dist');
  const hasLanding = fs.existsSync(landingDistDir);
  const hasAdmin = fs.existsSync(adminDistDir);

  if (hasLanding) {
    app.use(express.static(landingDistDir));
  }
  if (hasAdmin) {
    app.use(express.static(adminDistDir, { index: !hasLanding }));
  }

  // Flutter web app (built by front/tool/build_web.sh) at /app. It routes with "#", so its static files are enough.
  // Before the landing's catch-all below, which would otherwise answer /app/* with the landing page.
  const webAppDir = path.join(process.cwd(), 'web-dist');
  if (fs.existsSync(webAppDir)) {
    // dotfiles: Flutter loads its (public) config from assets/.env.prod.
    app.use('/app', express.static(webAppDir, { dotfiles: 'allow' }));
    // A missing asset must be a 404 (never the landing's HTML); a mistyped page goes back to the app.
    app.use('/app', (req: any, res: any) => (path.extname(req.path) ? res.sendStatus(404) : res.redirect(302, '/app/')));
  }

  app.setGlobalPrefix('api');
  app.enableCors();
  app.useGlobalInterceptors(
    new LoggingInterceptor(),
    // Applies @Exclude() (e.g. User.password) to every entity returned by a controller.
    new ClassSerializerInterceptor(app.get(Reflector)),
  );

  // SPA fallback for HTML5 history API (Landing Page at /, Admin Dashboard at /admin & /login)
  if (hasLanding || hasAdmin) {
    const landingIndexPath = path.join(landingDistDir, 'index.html');
    const adminIndexPath = path.join(adminDistDir, 'index.html');
    app.use((req: any, res: any, next: any) => {
      if (req.method === 'GET' && req.path.startsWith('/workshop/')) {
        const workshopId = req.path.replace(/^\/workshop\//, '').replace(/\/+$/, '');
        if (workshopId && !workshopId.includes('/')) {
          return res.redirect(302, `/api/users/workshop/${encodeURIComponent(workshopId)}/page`);
        }
      }
      if (req.method === 'GET' && !req.path.startsWith('/api') && !req.path.startsWith('/uploads')) {
        const isAdminRoute =
          req.path === '/admin' ||
          req.path.startsWith('/admin/') ||
          req.path === '/login' ||
          req.path.startsWith('/login/');

        if (isAdminRoute && hasAdmin && fs.existsSync(adminIndexPath)) {
          return res.sendFile(adminIndexPath);
        }
        if (hasLanding && fs.existsSync(landingIndexPath)) {
          return res.sendFile(landingIndexPath);
        }
        if (hasAdmin && fs.existsSync(adminIndexPath)) {
          return res.sendFile(adminIndexPath);
        }
      }
      next();
    });
  }
  const port = process.env.PORT ?? 3000;
  await app.listen(port, '0.0.0.0');
  console.log(`Application is running on: http://0.0.0.0:${port}/api`);

  // ponytail: demo orders for the test accounts, added on boot when missing (the client demos with them).
  // Set SEED_DEMO_ORDERS=false once real orders are enough; `node dist/seed-demo-orders.js --force --clean` removes them.
  if (process.env.SEED_DEMO_ORDERS !== 'false') {
    seedDemoOrders(app.get(DataSource), { ifMissing: true }).then(
      (msg) => console.log(`[DEMO] ${msg}`),
      (e) => console.error('[DEMO] Seeding demo orders failed', e),
    );
  }
}
process.on('unhandledRejection', (reason) => {
  console.error('[FATAL] Unhandled Promise Rejection:', reason);
});

process.on('uncaughtException', (err) => {
  console.error('[FATAL] Uncaught Exception:', err);
});

bootstrap();
