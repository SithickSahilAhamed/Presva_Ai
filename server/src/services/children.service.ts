import { prisma } from '../db/prisma';
import type { ConsentScope } from '@prisma/client';
import { env } from '../config/env';

export interface RegisterChildInput {
  parentId: string;
  name: string;
  dateOfBirth: Date;
  avatarUrl?: string;
  consent: {
    scopes: ConsentScope[];
    retentionDays?: number;
    policyVersion: string;
    ipAddress?: string;
  };
}

export async function registerChildWithConsent(input: RegisterChildInput) {
  return prisma.$transaction(async (tx) => {
    const child = await tx.child.create({
      data: {
        parentId: input.parentId,
        name: input.name,
        dateOfBirth: input.dateOfBirth,
        avatarUrl: input.avatarUrl,
      },
    });

    const consent = await tx.consentRecord.create({
      data: {
        childId: child.id,
        parentId: input.parentId,
        scope: input.consent.scopes,
        retentionDays: input.consent.retentionDays ?? env.CONSENT_DEFAULT_RETENTION_DAYS,
        consentVersion: input.consent.policyVersion,
        ipAddress: input.consent.ipAddress,
      },
    });

    return { child, consent };
  });
}

export async function listChildrenForParent(parentId: string) {
  return prisma.child.findMany({ where: { parentId }, orderBy: { createdAt: 'asc' } });
}

/** Returns null (not just a Prisma "not found") if the child exists but isn't this parent's —
 * callers should map that to a 404, not a 403, to avoid confirming another household's child ID exists. */
export async function getChildForParent(childId: string, parentId: string) {
  return prisma.child.findFirst({ where: { id: childId, parentId } });
}
