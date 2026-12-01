import { Router } from 'express';
import { authenticate } from '../../shared/authenticate.ts';
import { requireActiveUser } from '../../shared/require-active-user.ts';
import { paramsWithRecordId } from '../../shared/params.ts';
import { validateBody, validateParams } from '../../shared/validate.ts';
import { getRestitutions, postRestitutionReport } from './restitution.controller.ts';
import { restitutionReportSchema } from './restitution.schemas.ts';

const router = Router();

router.use(authenticate, requireActiveUser);
router.get('/', getRestitutions);
router.post(
  '/:recordId/reports',
  validateParams(paramsWithRecordId),
  validateBody(restitutionReportSchema),
  postRestitutionReport,
);

export default router;
