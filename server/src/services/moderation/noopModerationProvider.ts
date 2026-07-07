import type { ModerationProvider, ModerationResult } from './moderation.types';

export class NoopModerationProvider implements ModerationProvider {
  async moderateText(_text: string): Promise<ModerationResult> {
    return { flagged: false, categories: [], provider: 'noop' };
  }
}
