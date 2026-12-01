import type { RequestHandler } from 'express';
import { AppError } from '../../shared/errors.ts';
import { paginationMeta } from '../../shared/pagination.ts';
import { routeParam } from '../../shared/route-param.ts';
import {
  createRestitutionReport,
  listRestitutions,
} from './restitution.service.ts';
import {
  restitutionQuerySchema,
  restitutionReportSchema,
} from './restitution.schemas.ts';

function currentUserId(req: Parameters<RequestHandler>[0]): string {
  if (!req.auth) throw new AppError('Authentification requise.', 401, 'UNAUTHORIZED');
  return req.auth.userId;
}

export const getRestitutions: RequestHandler = async (req, res) => {
  const query = restitutionQuerySchema.safeParse(req.query);
  if (!query.success) {
    throw new AppError('Filtres d’historique invalides.', 422, 'VALIDATION_ERROR', query.error.flatten());
  }
  const { records, total } = await listRestitutions(query.data);
  res.json({ data: records, meta: paginationMeta(total, query.data) });
};

export const postRestitutionReport: RequestHandler = async (req, res) => {
  const body = restitutionReportSchema.safeParse(req.body);
  if (!body.success) {
    throw new AppError('Signalement invalide.', 422, 'VALIDATION_ERROR', body.error.flatten());
  }
  const report = await createRestitutionReport(
    routeParam(req, 'recordId'),
    currentUserId(req),
    body.data,
  );
  res.status(201).json({ data: report });
};
