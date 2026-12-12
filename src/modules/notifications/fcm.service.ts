import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { initializeApp, cert, getApps } from 'firebase-admin/app';
import { getMessaging, Message, MulticastMessage } from 'firebase-admin/messaging';
import * as fs from 'fs';
import * as path from 'path';

export type PushResult = 'sent' | 'skipped' | 'dead-token' | 'failed';

@Injectable()
export class FcmService implements OnModuleInit {
  private readonly logger = new Logger(FcmService.name);
  private isInitialized = false;

  onModuleInit() {
    this.initializeFirebase();
  }

  private initializeFirebase() {
    if (getApps().length > 0) {
      this.isInitialized = true;
      return;
    }

    try {
      // 1. Check for environment variable
      const envServiceAccount = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
      if (envServiceAccount) {
        const serviceAccount = JSON.parse(envServiceAccount);
        initializeApp({
          credential: cert(serviceAccount),
        });
        this.isInitialized = true;
        this.logger.log('🔥 Firebase Admin initialized successfully via ENV variable.');
        return;
      }

      // 2. Check for local file (supporting single or double .json extension)
      const possiblePaths = [
        path.resolve(process.cwd(), 'firebase-service-account.json'),
        path.resolve(process.cwd(), 'firebase-service-account.json.json'),
      ];

      for (const serviceAccountPath of possiblePaths) {
        if (fs.existsSync(serviceAccountPath)) {
          const serviceAccount = JSON.parse(
            fs.readFileSync(serviceAccountPath, 'utf8'),
          );
          initializeApp({
            credential: cert(serviceAccount),
          });
          this.isInitialized = true;
          this.logger.log(
            `🔥 Firebase Admin initialized successfully via ${path.basename(serviceAccountPath)} file.`,
          );
          return;
        }
      }

      this.logger.warn(
        '⚠️ Firebase Admin service account not found. FCM Push Notifications will run in graceful fallback mode until firebase-service-account.json is added.',
      );
    } catch (error) {
      this.logger.error('Failed to initialize Firebase Admin SDK:', error);
    }
  }

  private sanitizeData(data?: Record<string, any>): Record<string, string> {
    if (!data) return {};
    const clean: Record<string, string> = {};
    for (const [k, v] of Object.entries(data)) {
      if (v !== undefined && v !== null) {
        clean[k] = typeof v === 'string' ? v : String(v);
      }
    }
    return clean;
  }

  // One place for the device-level options (sound, channel, priority) of every push.
  private platformOptions(): Pick<Message, 'android' | 'apns'> {
    return {
      android: {
        priority: 'high',
        notification: { sound: 'shopify_chaching', channelId: 'spurgo_chaching_v2' },
      },
      apns: {
        headers: { 'apns-priority': '10', 'apns-push-type': 'alert' },
        payload: { aps: { sound: 'shopify_chaching.wav', badge: 1, contentAvailable: true } },
      },
    };
  }

  /** The token no longer belongs to an installed app (uninstalled, rotated, malformed). */
  static isDeadTokenError(error: any): boolean {
    const code = error?.errorInfo?.code ?? error?.code ?? '';
    return [
      'messaging/registration-token-not-registered',
      'messaging/invalid-registration-token',
      'messaging/invalid-argument',
    ].includes(code);
  }

  /**
   * Push to one device. 'dead-token' tells the caller to forget the token so it isn't retried forever.
   * 'skipped' = no token, or Firebase isn't configured (logged as a mock push in development).
   */
  async sendPushNotification(
    fcmToken: string | null | undefined,
    title: string,
    body: string,
    data?: Record<string, any>,
  ): Promise<PushResult> {
    if (!fcmToken || fcmToken.trim() === '') return 'skipped';
    if (!this.isInitialized) {
      this.logger.log(`[FCM Mock Push] To ${fcmToken.substring(0, 10)}… | "${title}" | "${body}"`);
      return 'skipped';
    }
    try {
      const id = await getMessaging().send({
        token: fcmToken,
        notification: { title, body },
        data: this.sanitizeData(data),
        ...this.platformOptions(),
      });
      this.logger.log(`FCM push sent (${id})`);
      return 'sent';
    } catch (error) {
      if (FcmService.isDeadTokenError(error)) {
        this.logger.warn(`FCM token no longer valid: ${fcmToken.substring(0, 10)}…`);
        return 'dead-token';
      }
      this.logger.error(`FCM push failed for ${fcmToken.substring(0, 10)}…`, error as Error);
      return 'failed';
    }
  }

  async sendTopicPushNotification(
    topic: string,
    title: string,
    body: string,
    data?: Record<string, any>,
  ): Promise<boolean> {
    if (!this.isInitialized) {
      this.logger.log(`[FCM Mock Topic Push] Topic "${topic}" | "${title}" | "${body}"`);
      return false;
    }
    try {
      const id = await getMessaging().send({
        topic,
        notification: { title, body },
        data: this.sanitizeData(data),
        ...this.platformOptions(),
      });
      this.logger.log(`FCM topic push sent to ${topic} (${id})`);
      return true;
    } catch (error) {
      this.logger.error(`FCM topic push failed for ${topic}`, error as Error);
      return false;
    }
  }

  /** Push to many devices; returns the tokens that are dead so the caller can forget them. */
  async sendMulticastPushNotification(
    tokens: string[],
    title: string,
    body: string,
    data?: Record<string, any>,
  ): Promise<{ successCount: number; failureCount: number; deadTokens: string[] }> {
    const valid = (tokens || []).filter((t) => t && t.trim() !== '');
    if (valid.length === 0) return { successCount: 0, failureCount: 0, deadTokens: [] };
    if (!this.isInitialized) {
      this.logger.log(`[FCM Mock Multicast] ${valid.length} devices | "${title}" | "${body}"`);
      return { successCount: valid.length, failureCount: 0, deadTokens: [] };
    }

    // FCM accepts at most 500 tokens per multicast call.
    let successCount = 0;
    let failureCount = 0;
    const deadTokens: string[] = [];
    for (let i = 0; i < valid.length; i += 500) {
      const chunk = valid.slice(i, i + 500);
      const message: MulticastMessage = {
        tokens: chunk,
        notification: { title, body },
        data: this.sanitizeData(data),
        ...this.platformOptions(),
      };
      try {
        const res = await getMessaging().sendEachForMulticast(message);
        successCount += res.successCount;
        failureCount += res.failureCount;
        res.responses.forEach((r, idx) => {
          if (!r.success && FcmService.isDeadTokenError(r.error)) deadTokens.push(chunk[idx]);
        });
      } catch (error) {
        this.logger.error('FCM multicast failed', error as Error);
        failureCount += chunk.length;
      }
    }
    this.logger.log(`FCM multicast: ${successCount} sent, ${failureCount} failed`);
    return { successCount, failureCount, deadTokens };
  }
}
