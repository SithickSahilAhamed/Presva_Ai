import { prisma } from '../../db/prisma';
import type { ParentAlertCategory, ParentAlertSeverity } from '@prisma/client';

export interface CreateParentAlertInput {
  childId: string;
  category: ParentAlertCategory;
  severity?: ParentAlertSeverity;
  sourceExcerpt?: string;
}

/**
 * No callers in Phase 1 — no real conversation pipeline exists yet. Later phases call this
 * on a detected distress/safety signal, and once Notifications (FCM) exist, trigger a push from here.
 */
export async function createParentAlert(input: CreateParentAlertInput) {
  const child = await prisma.child.findUniqueOrThrow({ where: { id: input.childId } });

  return prisma.parentAlert.create({
    data: {
      childId: input.childId,
      parentId: child.parentId,
      category: input.category,
      severity: input.severity ?? 'MEDIUM',
      sourceExcerpt: input.sourceExcerpt,
    },
  });
}
