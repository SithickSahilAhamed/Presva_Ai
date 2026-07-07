import { env } from '../../config/env';
import { logger } from '../../utils/logger';
import type { ModerationProvider } from './moderation.types';
import { OpenAIModerationProvider } from './openaiModerationProvider';
import { NoopModerationProvider } from './noopModerationProvider';

function getModerationProvider(): ModerationProvider {
  if (env.OPENAI_API_KEY) {
    return new OpenAIModerationProvider(env.OPENAI_API_KEY);
  }
  logger.warn(
    'OPENAI_API_KEY not set — moderation running in NO-OP passthrough mode. ' +
      'All content treated as unflagged. Local Phase-1 scaffolding only; ' +
      'do not let this silently survive into a phase with real child conversation text.',
  );
  return new NoopModerationProvider();
}

// Module-level singleton, selected once at boot, warns once.
export const moderationService = getModerationProvider();
