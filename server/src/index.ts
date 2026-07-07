import { env } from './config/env';
import { createApp } from './app';
import './db/firebaseAdmin';
import './services/moderation/moderation.service';
import { logger } from './utils/logger';

const app = createApp();

app.listen(env.PORT, () => {
  logger.info(`PRESVA server listening on port ${env.PORT} (${env.NODE_ENV})`);
  logger.info('Firebase Admin initialized');
});
