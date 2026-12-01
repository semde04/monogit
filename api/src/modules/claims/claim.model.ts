import { model, Schema, type InferSchemaType } from 'mongoose';

const claimTimelineTypes = [
  'claim.created',
  'claim.status',
  'claim.return.confirmation',
  'claim.returned',
] as const;

const claimTimelineRoles = ['claimant', 'owner', 'system'] as const;

const claimTimelineSchema = new Schema(
  {
    type: { type: String, enum: claimTimelineTypes, required: true },
    actorRole: { type: String, enum: claimTimelineRoles, required: true },
    actorName: { type: String, required: true, maxlength: 120 },
    summary: { type: String, required: true, maxlength: 300 },
    at: { type: Date, required: true, default: Date.now },
  },
  { _id: false },
);

const claimSchema = new Schema(
  {
    item: { type: Schema.Types.ObjectId, ref: 'Item', required: true, index: true },
    claimant: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    proofAnswer: { type: String, required: true, trim: true, maxlength: 2000 },
    status: { type: String, enum: ['pending', 'accepted', 'rejected', 'returned'], default: 'pending' },
    itemTitleSnapshot: { type: String, required: true },
    itemTypeSnapshot: { type: String, enum: ['FOUND', 'LOST'], required: true },
    itemOwnerSnapshot: { type: Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    ownerConfirmedReturnAt: { type: Date },
    claimantConfirmedReturnAt: { type: Date },
    returnedAt: { type: Date },
    returnReceipt: {
      itemTitle: { type: String },
      itemType: { type: String, enum: ['FOUND', 'LOST'] },
      finder: { type: Schema.Types.ObjectId, ref: 'User' },
      finderName: { type: String },
      recipient: { type: Schema.Types.ObjectId, ref: 'User' },
      recipientName: { type: String },
      confirmedAt: { type: Date },
    },
    timeline: { type: [claimTimelineSchema], default: [] },
  },
  { timestamps: true },
);

claimSchema.index({ status: 1, createdAt: -1 });
claimSchema.index({ item: 1, status: 1 });
claimSchema.index(
  { item: 1, claimant: 1 },
  { unique: true, partialFilterExpression: { status: 'pending' } },
);

export type Claim = InferSchemaType<typeof claimSchema>;
export const ClaimModel = model('Claim', claimSchema);
