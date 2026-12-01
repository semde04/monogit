import { model, Schema } from 'mongoose';

export const restitutionReportReasons = [
  'WRONG_OWNER',
  'FAKE_ITEM',
  'IMPROPER_RETURN',
  'OTHER',
] as const;

export const restitutionReportStatuses = [
  'pending',
  'resolved',
  'dismissed',
] as const;

const restitutionReportSchema = new Schema(
  {
    record: { type: Schema.Types.ObjectId, ref: 'Restitution', required: true },
    reporter: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    reason: { type: String, enum: restitutionReportReasons, required: true },
    details: { type: String, required: true, trim: true, maxlength: 500 },
    status: { type: String, enum: restitutionReportStatuses, default: 'pending' },
    resolutionNote: { type: String, trim: true, maxlength: 300 },
    resolvedBy: { type: Schema.Types.ObjectId, ref: 'User' },
    resolvedAt: { type: Date },
  },
  { timestamps: true },
);

restitutionReportSchema.index({ record: 1, reporter: 1 }, { unique: true });
restitutionReportSchema.index({ status: 1, createdAt: -1 });
restitutionReportSchema.index({ createdAt: -1 });

export const RestitutionReportModel = model('RestitutionReport', restitutionReportSchema);
