import admin from 'firebase-admin';
import { env } from '../config/env';

if (!admin.apps.length) {
  // Uses Application Default Credentials — GOOGLE_APPLICATION_CREDENTIALS env var
  // points at the downloaded service-account JSON. Works on the free Spark plan.
  admin.initializeApp({
    credential: admin.credential.applicationDefault(),
    projectId: env.FIREBASE_PROJECT_ID,
  });
}

export const firebaseAuth = admin.auth();
