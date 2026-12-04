const admin = require('firebase-admin');
const {
  verifyAdminRequest,
  validateFileBuffer,
  uploadToImageKit,
} = require('../../backend/imagekit_service');

module.exports = async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');

  if (req.method === 'OPTIONS') return res.status(204).end();
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed.' });
  }

  try {
    await verifyAdminRequest(admin, req.headers.authorization);

    const body = typeof req.body === 'string' ? JSON.parse(req.body) : req.body;
    const rawBase64 = body?.fileBase64;
    if (!rawBase64 || typeof rawBase64 !== 'string') {
      return res.status(400).json({ error: 'Missing fileBase64 payload.' });
    }

    const buffer = Buffer.from(rawBase64, 'base64');
    const validated = validateFileBuffer({
      buffer,
      originalName: body?.fileName || 'upload',
      allowPdf: Boolean(body?.allowPdf),
    });

    const result = await uploadToImageKit({
      buffer,
      fileName: validated.fileName,
      folder: body?.folder || 'portfolio/general',
      contentType: validated.contentType,
    });

    return res.status(200).json(result);
  } catch (err) {
    const status = err.statusCode || 500;
    return res.status(status).json({
      error: err.message || 'Image upload failed.',
    });
  }
};
