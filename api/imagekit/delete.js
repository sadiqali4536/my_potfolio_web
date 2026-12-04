const admin = require('firebase-admin');
const {
  verifyAdminRequest,
  deleteFromImageKit,
} = require('../../backend/imagekit_service');

module.exports = async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, DELETE, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') return res.status(204).end();
  if (req.method !== 'POST' && req.method !== 'DELETE') {
    return res.status(405).json({ error: 'Method not allowed.' });
  }

  try {
    await verifyAdminRequest(admin, req.headers.authorization);
    const body =
      typeof req.body === 'string' ? JSON.parse(req.body || '{}') : req.body || {};
    const fileId = body.fileId || body.imageKitFileId;
    const result = await deleteFromImageKit(fileId);
    return res.status(200).json(result);
  } catch (err) {
    const status = err.statusCode || 500;
    return res.status(status).json({
      error: err.message || 'Image deletion failed.',
    });
  }
};
