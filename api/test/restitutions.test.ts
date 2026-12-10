import assert from 'node:assert/strict';
import { after, before, beforeEach, describe, it } from 'node:test';
import { UserModel } from '../src/modules/auth/user.model.ts';
import { RestitutionModel } from '../src/modules/restitutions/restitution.model.ts';
import {
  api,
  bearer,
  closeTestDatabase,
  connectTestDatabase,
  registerUser,
  resetDatabase,
} from './helpers.ts';

describe('Public restitution history and disputes API', () => {
  let ownerToken: string;
  let claimantToken: string;
  let outsiderToken: string;
  let adminToken: string;
  let recordId: string;

  before(connectTestDatabase);
  beforeEach(async () => {
    await resetDatabase();

    ownerToken = (await registerUser('history-owner@univ.fr')).accessToken;
    await UserModel.updateOne(
      { email: 'history-owner@univ.fr' },
      { $set: { name: 'Alice Trouveuse' } },
    );
    const item = await api
      .post('/api/v1/items')
      .set(bearer(ownerToken))
      .send({
        title: 'Sac bleu',
        description: 'Trouvé près de la bibliothèque',
        type: 'FOUND',
        category: 'BAGS',
        location: 'Bibliothèque',
        proofQuestion: 'Que contient la poche avant ?',
        imageData: 'data:image/png;base64,aGVsbG8=',
      });
    assert.equal(item.status, 201);

    claimantToken = (await registerUser('history-claimant@univ.fr')).accessToken;
    await UserModel.updateOne(
      { email: 'history-claimant@univ.fr' },
      { $set: { name: 'Bob Réclamant' } },
    );
    const claim = await api
      .post('/api/v1/claims')
      .set(bearer(claimantToken))
      .send({ itemId: item.body.data._id as string, proofAnswer: 'Un carnet rouge' });
    assert.equal(claim.status, 201);

    const accepted = await api
      .patch(`/api/v1/claims/${claim.body.data._id as string}/status`)
      .set(bearer(ownerToken))
      .send({ status: 'accepted' });
    assert.equal(accepted.status, 200);

    await api
      .post(`/api/v1/claims/${claim.body.data._id as string}/confirm-return`)
      .set(bearer(claimantToken));
    await api
      .post(`/api/v1/claims/${claim.body.data._id as string}/confirm-return`)
      .set(bearer(ownerToken));

    outsiderToken = (await registerUser('history-reader@univ.fr')).accessToken;
    await UserModel.updateOne(
      { email: 'history-reader@univ.fr' },
      { $set: { name: 'Charlie Signalant' } },
    );
    adminToken = (await registerUser('history-admin@univ.fr')).accessToken;
    await UserModel.updateOne(
      { email: 'history-admin@univ.fr' },
      { $set: { role: 'admin' } },
    );
  });
  after(closeTestDatabase);

  it('expose un historique anonymisé à tous les étudiants connectés', async () => {
    const response = await api
      .get('/api/v1/restitutions')
      .set(bearer(outsiderToken));

    assert.equal(response.status, 200);
    assert.equal(response.body.data.length, 1);
    const record = response.body.data[0] as Record<string, unknown>;
    recordId = record._id as string;
    assert.equal(record.itemTitle, 'Sac bleu');
    assert.equal(record.itemType, 'FOUND');
    assert.equal(record.category, 'BAGS');
    assert.equal(record.imageData, 'data:image/png;base64,aGVsbG8=');
    assert.ok(record.returnedAt);
    assert.equal(record.proofAnswer, undefined);
    assert.equal(record.timeline, undefined);
    assert.equal(record.reporter, undefined);
    assert.equal(record.finderName, undefined);
    assert.equal(record.claimantName, undefined);

    const filtered = await api
      .get('/api/v1/restitutions?type=LOST')
      .set(bearer(outsiderToken));
    assert.equal(filtered.status, 200);
    assert.equal(filtered.body.data.length, 0);
  });

  it('permet à un étudiant de signaler puis à l’admin de traiter le litige', async () => {
    const history = await api
      .get('/api/v1/restitutions')
      .set(bearer(claimantToken));
    recordId = history.body.data[0]._id as string;

    const report = await api
      .post(`/api/v1/restitutions/${recordId}/reports`)
      .set(bearer(outsiderToken))
      .send({
        reason: 'WRONG_OWNER',
        details: 'Le sac appartient à une autre étudiante de ma promotion.',
      });
    assert.equal(report.status, 201);
    assert.equal(report.body.data.status, 'pending');

    const duplicate = await api
      .post(`/api/v1/restitutions/${recordId}/reports`)
      .set(bearer(outsiderToken))
      .send({
        reason: 'WRONG_OWNER',
        details: 'Je confirme le même signalement avec plus de détails.',
      });
    assert.equal(duplicate.status, 409);
    assert.equal(duplicate.body.error, 'REPORT_ALREADY_EXISTS');

    const queue = await api
      .get('/api/v1/admin/restitution-reports?status=pending')
      .set(bearer(adminToken));
    assert.equal(queue.status, 200);
    assert.equal(queue.body.data.length, 1);
    assert.equal(queue.body.data[0].reason, 'WRONG_OWNER');
    assert.equal(queue.body.data[0].record.itemTitle, 'Sac bleu');
    assert.equal(queue.body.data[0].record.imageData, 'data:image/png;base64,aGVsbG8=');
    assert.equal(queue.body.data[0].record.finderName, 'Alice Trouveuse');
    assert.equal(queue.body.data[0].record.claimantName, 'Bob Réclamant');
    assert.equal(queue.body.data[0].reporter.name, 'Charlie Signalant');

    const reportId = queue.body.data[0]._id as string;
    const resolved = await api
      .patch(`/api/v1/admin/restitution-reports/${reportId}`)
      .set(bearer(adminToken))
      .send({ status: 'resolved', note: 'Propriétaire incorrect confirmé.' });
    assert.equal(resolved.status, 200);
    assert.equal(resolved.body.data.status, 'resolved');

    const pending = await api
      .get('/api/v1/admin/restitution-reports?status=pending')
      .set(bearer(adminToken));
    assert.equal(pending.body.data.length, 0);
  });

  it('reconstruit la photo et les noms des restitutions antérieures', async () => {
    const history = await api
      .get('/api/v1/restitutions')
      .set(bearer(outsiderToken));
    const oldRecordId = history.body.data[0]._id as string;
    await RestitutionModel.updateOne(
      { _id: oldRecordId },
      {
        $unset: {
          imageData: 1,
          finderName: 1,
          claimantName: 1,
          recipientName: 1,
        },
      },
    );

    const report = await api
      .post(`/api/v1/restitutions/${oldRecordId}/reports`)
      .set(bearer(outsiderToken))
      .send({
        reason: 'OTHER',
        details: 'Ancienne restitution à vérifier par administration.',
      });
    assert.equal(report.status, 201);

    const refreshed = await api
      .get('/api/v1/restitutions')
      .set(bearer(outsiderToken));
    assert.equal(
      refreshed.body.data[0].imageData,
      'data:image/png;base64,aGVsbG8=',
    );

    const queue = await api
      .get('/api/v1/admin/restitution-reports?status=pending')
      .set(bearer(adminToken));
    const record = queue.body.data[0].record;
    assert.equal(record.finderName, 'Alice Trouveuse');
    assert.equal(record.claimantName, 'Bob Réclamant');
  });
});
