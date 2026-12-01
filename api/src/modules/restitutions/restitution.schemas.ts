import { z } from 'zod';
import { paginationSchema } from '../../shared/pagination.ts';
import { restitutionReportReasons, restitutionReportStatuses } from './restitution-report.model.ts';

export const restitutionQuerySchema = z.object({
  search: z.string().trim().max(100).optional(),
  category: z.string().trim().max(80).optional(),
  type: z.enum(['FOUND', 'LOST']).optional(),
}).extend(paginationSchema.shape);

export const restitutionReportSchema = z.object({
  reason: z.enum(restitutionReportReasons),
  details: z.string().trim().min(10).max(500),
});

export const restitutionReportQuerySchema = paginationSchema.extend({
  status: z.enum(restitutionReportStatuses).optional(),
});

export const resolveRestitutionReportSchema = z.object({
  status: z.enum(['resolved', 'dismissed']),
  note: z.string().trim().max(300).optional(),
}).refine(
  (data) => data.status !== 'resolved' || (data.note?.length ?? 0) >= 3,
  {
    message: 'Une note d’au moins 3 caractères est obligatoire pour traiter un signalement.',
    path: ['note'],
  },
);

export type RestitutionQueryInput = z.infer<typeof restitutionQuerySchema>;
export type RestitutionReportInput = z.infer<typeof restitutionReportSchema>;
export type RestitutionReportQueryInput = z.infer<typeof restitutionReportQuerySchema>;
export type ResolveRestitutionReportInput = z.infer<typeof resolveRestitutionReportSchema>;
