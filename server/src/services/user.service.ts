import { prisma } from '../db/prisma';
import type { DecodedIdToken } from 'firebase-admin/auth';

export async function registerParentUser(token: DecodedIdToken) {
  return prisma.user.upsert({
    where: { firebaseUid: token.uid },
    update: {},
    create: {
      firebaseUid: token.uid,
      email: token.email ?? null,
      // Hardcoded server-side — only parents self-register in this model.
      // Never trust a client-supplied role field here.
      role: 'PARENT',
      displayName: token.name ?? null,
    },
  });
}

export async function getUserWithChildren(userId: string) {
  return prisma.user.findUnique({
    where: { id: userId },
    include: { children: true },
  });
}
