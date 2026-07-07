import OpenAI from 'openai';
import type { ModerationProvider, ModerationResult } from './moderation.types';

export class OpenAIModerationProvider implements ModerationProvider {
  private client: OpenAI;

  constructor(apiKey: string) {
    this.client = new OpenAI({ apiKey });
  }

  async moderateText(text: string): Promise<ModerationResult> {
    const result = await this.client.moderations.create({ input: text });
    const [first] = result.results;

    const categories = Object.entries(first.categories)
      .filter(([, flagged]) => flagged)
      .map(([category]) => category);

    return {
      flagged: first.flagged,
      categories,
      provider: 'openai',
      raw: first,
    };
  }
}
