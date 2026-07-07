import { Router } from 'express';
import { authenticate, requireRegisteredUser } from '../middleware/auth';
import { registerParentUser, getUserWithChildren } from '../services/user.service';

export const authRouter = Router();

authRouter.post('/auth/register', authenticate, async (req, res) => {
  const user = await registerParentUser(req.firebaseToken!);
  res.status(201).json(user);
});

authRouter.get('/auth/me', authenticate, requireRegisteredUser, async (req, res) => {
  const user = await getUserWithChildren(req.appUser!.id);
  res.json(user);
});
