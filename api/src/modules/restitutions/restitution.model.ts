import { model, Schema } from 'mongoose';

const restitutionSchema = new Schema(
  {
    claim: { type: Schema.Types.ObjectId, ref: 'Claim', required: true, unique: true },
    itemTitle: { type: String, required: true, trim: true, maxlength: 160 },
    itemType: { type: String, enum: ['FOUND', 'LOST'], required: true },
    category: { type: String, required: true, trim: true },
    returnedAt: { type: Date, required: true },
    reportsCount: { type: Number, default: 0, min: 0 },
  },
  { timestamps: true },
);

restitutionSchema.index({ returnedAt: -1 });
restitutionSchema.index({ itemType: 1, category: 1, returnedAt: -1 });

export const RestitutionModel = model('Restitution', restitutionSchema);
