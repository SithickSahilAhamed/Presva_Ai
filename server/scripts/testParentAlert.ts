import { createParentAlert } from '../src/services/alerts/parentAlert.service';
import type { ParentAlertCategory } from '@prisma/client';

function parseArgs() {
  const args = process.argv.slice(2);
  const out: Record<string, string> = {};
  for (const arg of args) {
    const match = arg.match(/^--([^=]+)=(.*)$/);
    if (match) out[match[1]] = match[2];
  }
  return out;
}

async function main() {
  const { childId, category } = parseArgs();
  if (!childId || !category) {
    console.error('Usage: npm run alert:test -- --childId=<id> --category=DISTRESS');
    process.exit(1);
  }

  const alert = await createParentAlert({
    childId,
    category: category as ParentAlertCategory,
  });
  console.log(JSON.stringify(alert, null, 2));
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
