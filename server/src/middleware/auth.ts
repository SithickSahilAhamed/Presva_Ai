import type { Request, Response, NextFunction } from 'express';
import { firebaseAuth } from '../db/firebaseAdmin';
import { prisma } from '../db/prisma';

export async function authenticate(req: Request, res: Response, next: NextFunction) {
  const header = req.headers.authorization;
  if (!header?.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing or malformed Authorization header' });
  }

  const idToken = header.slice('Bearer '.length);
  try {
    req.firebaseToken = await firebaseAuth.verifyIdToken(idToken);
    next();
  } catch {
    return res.status(401).json({ error: 'Invalid or expired ID token' });
  }
}

export async function requireRegisteredUser(req: Request, res: Response, next: NextFunction) {
  if (!req.firebaseToken) {
    return res.status(401).json({ error: 'Not authenticated' });
  }

  const user = await prisma.user.findUnique({ where: { firebaseUid: req.firebaseToken.uid } });
  if (!user) {
    return res.status(404).json({ error: 'User not registered — call POST /api/v1/auth/register first' });
  }

  req.appUser = user;
  next();
}
