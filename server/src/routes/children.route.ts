import { Router } from 'express';
import { z } from 'zod';
import { authenticate, requireRegisteredUser } from '../middleware/auth';
import { requireRole } from '../middleware/requireRole';
import {
  registerChildWithConsent,
  listChildrenForParent,
  getChildForParent,
} from '../services/children.service';

export const childrenRouter = Router();

childrenRouter.use(authenticate, requireRegisteredUser, requireRole('PARENT'));

const registerChildSchema = z.object({
  name: z.string().min(1),
  dateOfBirth: z.coerce.date(),
  avatarUrl: z.string().optional(),
  consent: z.object({
    // Mirrored server-side — never trust the client alone for the required scope.
    scopes: z
      .array(z.enum(['DATA_COLLECTION', 'AI_INTERACTION', 'VOICE_RECORDING', 'MEDIA_STORAGE']))
      .refine((scopes) => scopes.includes('DATA_COLLECTION'), {
        message: 'DATA_COLLECTION consent is required',
      }),
    retentionDays: z.number().int().positive().optional(),
    policyVersion: z.string().min(1),
  }),
});

childrenRouter.post('/children', async (req, res) => {
  const parsed = registerChildSchema.safeParse(req.body);
  if (!parsed.success) {
    return res.status(400).json({ error: parsed.error.flatten() });
  }

  const { name, dateOfBirth, avatarUrl, consent } = parsed.data;
  const result = await registerChildWithConsent({
    parentId: req.appUser!.id,
    name,
    dateOfBirth,
    avatarUrl,
    consent: {
      scopes: consent.scopes,
      retentionDays: consent.retentionDays,
      policyVersion: consent.policyVersion,
      ipAddress: req.ip,
    },
  });

  res.status(201).json(result);
});

childrenRouter.get('/children', async (req, res) => {
  const children = await listChildrenForParent(req.appUser!.id);
  res.json(children);
});

childrenRouter.get('/children/:id', async (req, res) => {
  const child = await getChildForParent(req.params.id, req.appUser!.id);
  if (!child) {
    // 404, not 403 — avoids confirming another household's child ID exists.
    return res.status(404).json({ error: 'Not found' });
  }
  res.json(child);
});
