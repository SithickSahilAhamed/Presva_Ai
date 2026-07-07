import { moderationService } from '../src/services/moderation/moderation.service';

async function main() {
  const text = process.argv.slice(2).join(' ');
  if (!text) {
    console.error('Usage: npm run moderation:check -- "<text to check>"');
    process.exit(1);
  }

  const result = await moderationService.moderateText(text);
  console.log(JSON.stringify(result, null, 2));
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
