import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { initializeApp, cert, getApps } from 'firebase-admin/app';
import { getMessaging, Message, MulticastMessage } from 'firebase-admin/messaging';
import * as fs from 'fs';
import * as path from 'path';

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

  async sendPushNotification(
    fcmToken: string | null | undefined,
    title: string,
    body: string,
    data?: Record<string, any>,
  ): Promise<boolean> {
    if (!fcmToken || fcmToken.trim() === '') {
      return false;
    }

    if (!this.isInitialized) {
      this.logger.log(
        `[FCM Mock Push] To Token: ${fcmToken.substring(0, 10)}... | Title: "${title}" | Body: "${body}"`,
      );
      return false;
    }

    try {
      const message: Message = {
        token: fcmToken,
        notification: {
          title,
          body,
        },
        data: this.sanitizeData(data),
        android: {
          priority: 'high',
          notification: {
            sound: 'shopify_chaching',
            channelId: 'spurgo_chaching_v2',
          },
        },
        apns: {
          headers: {
            'apns-priority': '10',
            'apns-push-type': 'alert',
          },
          payload: {
            aps: {
              sound: 'shopify_chaching.wav',
              badge: 1,
              contentAvailable: true,
            },
          },
        },
      };

      const response = await getMessaging().send(message);
      this.logger.log(`✅ FCM Push Sent successfully! Message ID: ${response}`);
      return true;
    } catch (error) {
      this.logger.error(`❌ FCM Push failed for token ${fcmToken}:`, error);
      return false;
    }
  }

  async sendTopicPushNotification(
    topic: string,
    title: string,
    body: string,
    data?: Record<string, any>,
  ): Promise<boolean> {
    if (!this.isInitialized) {
      this.logger.log(
        `[FCM Mock Topic Push] Topic: "${topic}" | Title: "${title}" | Body: "${body}"`,
      );
      return false;
    }

    try {
      const message: Message = {
        topic,
        notification: {
          title,
          body,
        },
        data: this.sanitizeData(data),
        android: {
          priority: 'high',
          notification: {
            sound: 'shopify_chaching',
            channelId: 'spurgo_chaching_v2',
          },
        },
        apns: {
          headers: {
            'apns-priority': '10',
            'apns-push-type': 'alert',
          },
          payload: {
            aps: {
              sound: 'shopify_chaching.wav',
              badge: 1,
              contentAvailable: true,
            },
          },
        },
      };

      const response = await getMessaging().send(message);
      this.logger.log(`✅ FCM Topic Push Sent successfully! Topic: ${topic}, Message ID: ${response}`);
      return true;
    } catch (error) {
      this.logger.error(`❌ FCM Topic Push failed for topic ${topic}:`, error);
      return false;
    }
  }

  async sendMulticastPushNotification(
    tokens: string[],
    title: string,
    body: string,
    data?: Record<string, any>,
  ): Promise<{ successCount: number; failureCount: number }> {
    const validTokens = (tokens || []).filter((t) => t && t.trim() !== '');
    if (validTokens.length === 0) {
      return { successCount: 0, failureCount: 0 };
    }

    if (!this.isInitialized) {
      this.logger.log(
        `[FCM Mock Multicast] ${validTokens.length} devices | Title: "${title}" | Body: "${body}"`,
      );
      return { successCount: validTokens.length, failureCount: 0 };
    }

    try {
      const message: MulticastMessage = {
        tokens: validTokens,
        notification: {
          title,
          body,
        },
        data: this.sanitizeData(data),
        android: {
          priority: 'high',
          notification: {
            sound: 'shopify_chaching',
            channelId: 'spurgo_chaching_v2',
          },
        },
        apns: {
          headers: {
            'apns-priority': '10',
            'apns-push-type': 'alert',
          },
          payload: {
            aps: {
              sound: 'shopify_chaching.wav',
              badge: 1,
              contentAvailable: true,
            },
          },
        },
      };

      const response = await getMessaging().sendEachForMulticast(message);
      this.logger.log(
        `✅ FCM Multicast Sent! Success: ${response.successCount}, Failures: ${response.failureCount}`,
      );
      return {
        successCount: response.successCount,
        failureCount: response.failureCount,
      };
    } catch (error) {
      this.logger.error('❌ FCM Multicast failed:', error);
      return { successCount: 0, failureCount: validTokens.length };
    }
  }
}
