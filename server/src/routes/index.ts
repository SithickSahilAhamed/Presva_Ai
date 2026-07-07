import { Router } from 'express';
import { healthRouter } from './health.route';
import { authRouter } from './auth.route';
import { childrenRouter } from './children.route';

export const v1Router = Router();

v1Router.use(healthRouter);
v1Router.use(authRouter);
v1Router.use(childrenRouter);
