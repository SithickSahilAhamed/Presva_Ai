export interface ModerationResult {
  flagged: boolean;
  categories: string[];
  provider: 'openai' | 'noop';
  raw?: unknown;
}

export interface ModerationProvider {
  moderateText(text: string): Promise<ModerationResult>;
}
