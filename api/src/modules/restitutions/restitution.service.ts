import { isValidObjectId, Types } from 'mongoose';
import { AppError } from '../../shared/errors.ts';
import { recordActivity } from '../admin/activity.service.ts';
import { RestitutionModel } from './restitution.model.ts';
import { RestitutionReportModel } from './restitution-report.model.ts';
import type {
  ResolveRestitutionReportInput,
  RestitutionQueryInput,
  RestitutionReportInput,
  RestitutionReportQueryInput,
} from './restitution.schemas.ts';

type RestitutionRecordInput = {
  claimId: string;
  itemTitle: string;
  itemType: 'FOUND' | 'LOST';
  category: string;
  returnedAt: Date;
};

export async function recordRestitution(input: RestitutionRecordInput) {
  if (!isValidObjectId(input.claimId)) return;
  await RestitutionModel.findOneAndUpdate(
    { claim: input.claimId },
    {
      $setOnInsert: {
        claim: input.claimId,
        itemTitle: input.itemTitle,
        itemType: input.itemType,
        category: input.category,
        returnedAt: input.returnedAt,
      },
    },
    { upsert: true, new: true },
  );
}

export async function listRestitutions(query: RestitutionQueryInput) {
  const filter: Record<string, unknown> = {};
  if (query.type) filter.itemType = query.type;
  if (query.category) filter.category = query.category;
  if (query.search) {
    const escaped = query.search.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    const expression = new RegExp(escaped, 'i');
    filter.$or = [{ itemTitle: expression }, { category: expression }];
  }

  const [records, total] = await Promise.all([
    RestitutionModel.find(filter)
      .select('itemTitle itemType category returnedAt reportsCount createdAt')
      .sort({ returnedAt: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean(),
    RestitutionModel.countDocuments(filter),
  ]);
  return { records, total };
}

export async function createRestitutionReport(
  recordId: string,
  reporterId: string,
  input: RestitutionReportInput,
) {
  if (!isValidObjectId(recordId)) {
    throw new AppError('Restitution introuvable.', 404, 'RESTITUTION_NOT_FOUND');
  }
  const record = await RestitutionModel.findById(recordId).select('_id itemTitle').lean();
  if (!record) {
    throw new AppError('Restitution introuvable.', 404, 'RESTITUTION_NOT_FOUND');
  }

  let report;
  try {
    report = await RestitutionReportModel.create({
      record: recordId,
      reporter: reporterId,
      reason: input.reason,
      details: input.details,
    });
  } catch (error) {
    if (
      typeof error === 'object' && error !== null &&
      'code' in error && error.code === 11000
    ) {
      throw new AppError(
        'Vous avez déjà signalé cette restitution.',
        409,
        'REPORT_ALREADY_EXISTS',
      );
    }
    throw error;
  }

  await RestitutionModel.updateOne({ _id: recordId }, { $inc: { reportsCount: 1 } });
  await recordActivity({
    type: 'admin.restitution.report',
    actorId: reporterId,
    summary: `A signalé la restitution « ${record.itemTitle} »`,
    targetType: 'restitution',
    targetId: recordId,
  });
  return report;
}

export async function listRestitutionReports(query: RestitutionReportQueryInput) {
  const filter = query.status ? { status: query.status } : {};
  const [reports, total] = await Promise.all([
    RestitutionReportModel.find(filter)
      .select('record reporter reason details status resolutionNote resolvedAt createdAt')
      .populate('record', 'itemTitle itemType category returnedAt')
      .populate('reporter', 'name email matricule')
      .sort({ createdAt: -1 })
      .skip((query.page - 1) * query.limit)
      .limit(query.limit)
      .lean(),
    RestitutionReportModel.countDocuments(filter),
  ]);
  return { reports, total };
}

export async function resolveRestitutionReport(
  reportId: string,
  adminId: string,
  input: ResolveRestitutionReportInput,
) {
  if (!isValidObjectId(reportId)) {
    throw new AppError('Signalement introuvable.', 404, 'REPORT_NOT_FOUND');
  }
  const report = await RestitutionReportModel.findById(reportId);
  if (!report) throw new AppError('Signalement introuvable.', 404, 'REPORT_NOT_FOUND');
  if (report.status !== 'pending') {
    throw new AppError('Ce signalement est déjà traité.', 409, 'REPORT_ALREADY_RESOLVED');
  }

  report.status = input.status;
  report.resolutionNote = input.note;
  report.resolvedBy = new Types.ObjectId(adminId);
  report.resolvedAt = new Date();
  await report.save();

  await recordActivity({
    type: 'admin.restitution.report.resolved',
    actorId: adminId,
    summary: `A traité un signalement de restitution (${input.status})`,
    targetType: 'restitution-report',
    targetId: report.id,
  });
  return report;
}
