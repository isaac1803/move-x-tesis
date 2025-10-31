import { Injectable, OnModuleInit, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import * as admin from 'firebase-admin';
import { App } from 'firebase-admin/app';
import { getFirestore, Firestore } from 'firebase-admin/firestore';
import { getMessaging, Messaging } from 'firebase-admin/messaging';

@Injectable()
export class FirebaseService implements OnModuleInit {
  private readonly logger = new Logger(FirebaseService.name);
  private firestore: Firestore;
  private messaging: Messaging;
  private app: App;

  constructor(private configService: ConfigService) {}

  async onModuleInit() {
    try {
      // Obtener credenciales desde variables de entorno
      const projectId = this.configService.get<string>('FIREBASE_PROJECT_ID');
      const clientEmail = this.configService.get<string>('FIREBASE_CLIENT_EMAIL');
      const privateKey = this.configService.get<string>('FIREBASE_PRIVATE_KEY')?.replace(/\\n/g, '\n');

      if (!projectId || !clientEmail || !privateKey) {
        throw new Error('Firebase credentials are not properly configured in environment variables');
      }

      const serviceAccount = {
        projectId,
        clientEmail,
        privateKey,
      };

      // Inicializar Firebase Admin
      this.app = admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        databaseURL: this.configService.get<string>('FIREBASE_DATABASE_URL'),
      });

      // Inicializar Firestore
      this.firestore = getFirestore(this.app);

      // Inicializar Firebase Cloud Messaging
      this.messaging = getMessaging(this.app);

      this.logger.log('Firebase Admin SDK initialized successfully');
    } catch (error) {
      this.logger.error('Failed to initialize Firebase Admin SDK', error.stack);
      throw error;
    }
  }

  getFirestore(): Firestore {
    return this.firestore;
  }

  getMessaging(): Messaging {
    return this.messaging;
  }

  getApp(): App {
    return this.app;
  }

  // Métodos helper para Firestore
  async getCollection(collectionName: string) {
    return this.firestore.collection(collectionName);
  }

  async getDocument(collectionName: string, documentId: string) {
    const docRef = this.firestore.collection(collectionName).doc(documentId);
    const doc = await docRef.get();
    return doc.exists ? { id: doc.id, ...doc.data() } : null;
  }

  async addDocument(collectionName: string, data: any) {
    const docRef = await this.firestore.collection(collectionName).add({
      ...data,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return { id: docRef.id, ...data };
  }

  async updateDocument(collectionName: string, documentId: string, data: any) {
    const docRef = this.firestore.collection(collectionName).doc(documentId);
    await docRef.update({
      ...data,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    return { id: documentId, ...data };
  }

  async deleteDocument(collectionName: string, documentId: string) {
    await this.firestore.collection(collectionName).doc(documentId).delete();
    return { id: documentId };
  }

  async queryDocuments(collectionName: string, field: string, operator: any, value: any) {
    const snapshot = await this.firestore
      .collection(collectionName)
      .where(field, operator, value)
      .get();

    return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
  }

  // Métodos helper para Push Notifications
  async sendPushNotification(token: string, notification: { title: string; body: string; }, data?: any) {
    try {
      const message = {
        notification,
        data: data || {},
        token,
      };

      const response = await this.messaging.send(message);
      this.logger.log(`Successfully sent push notification: ${response}`);
      return response;
    } catch (error) {
      this.logger.error(`Error sending push notification: ${error.message}`);
      throw error;
    }
  }

  async sendMulticastNotification(tokens: string[], notification: { title: string; body: string; }, data?: any) {
    try {
      const message = {
        notification,
        data: data || {},
        tokens,
      };

      const response = await this.messaging.sendEachForMulticast(message);
      this.logger.log(`Successfully sent ${response.successCount} notifications`);

      if (response.failureCount > 0) {
        this.logger.warn(`Failed to send ${response.failureCount} notifications`);
      }

      return response;
    } catch (error) {
      this.logger.error(`Error sending multicast notification: ${error.message}`);
      throw error;
    }
  }

  async sendTopicNotification(topic: string, notification: { title: string; body: string; }, data?: any) {
    try {
      const message = {
        notification,
        data: data || {},
        topic,
      };

      const response = await this.messaging.send(message);
      this.logger.log(`Successfully sent topic notification: ${response}`);
      return response;
    } catch (error) {
      this.logger.error(`Error sending topic notification: ${error.message}`);
      throw error;
    }
  }

  async subscribeToTopic(tokens: string[], topic: string) {
    try {
      const response = await this.messaging.subscribeToTopic(tokens, topic);
      this.logger.log(`Successfully subscribed ${response.successCount} tokens to topic: ${topic}`);
      return response;
    } catch (error) {
      this.logger.error(`Error subscribing to topic: ${error.message}`);
      throw error;
    }
  }

  async unsubscribeFromTopic(tokens: string[], topic: string) {
    try {
      const response = await this.messaging.unsubscribeFromTopic(tokens, topic);
      this.logger.log(`Successfully unsubscribed ${response.successCount} tokens from topic: ${topic}`);
      return response;
    } catch (error) {
      this.logger.error(`Error unsubscribing from topic: ${error.message}`);
      throw error;
    }
  }
}
