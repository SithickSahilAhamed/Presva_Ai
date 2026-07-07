import { z } from 'zod';
import dotenv from 'dotenv';

dotenv.config();

const envSchema = z.object({
  NODE_ENV: z.enum(['development', 'test', 'production']).default('development'),
  PORT: z.coerce.number().default(4000),

  // Hard requirements — no safe no-op equivalent for persistence or identity verification.
  DATABASE_URL: z.string().min(1, 'DATABASE_URL is required'),
  GOOGLE_APPLICATION_CREDENTIALS: z.string().min(1, 'GOOGLE_APPLICATION_CREDENTIALS is required'),
  FIREBASE_PROJECT_ID: z.string().min(1, 'FIREBASE_PROJECT_ID is required'),

  // Optional for now — moderation falls back to a no-op provider with a startup warning.
  OPENAI_API_KEY: z.string().optional(),

  CONSENT_DEFAULT_RETENTION_DAYS: z.coerce.number().default(90),
  CONSENT_POLICY_VERSION: z.string().default('v1-draft'),

  CORS_ORIGIN: z.string().default('http://localhost:5000'),
});

function loadEnv() {
  const parsed = envSchema.safeParse(process.env);
  if (!parsed.success) {
    console.error('Invalid environment configuration:');
    for (const issue of parsed.error.issues) {
      console.error(`  - ${issue.path.join('.')}: ${issue.message}`);
    }
    process.exit(1);
  }
  return parsed.data;
}

export const env = loadEnv();
