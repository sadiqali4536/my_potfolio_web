const { onRequest } = require('firebase-functions/v2/https');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');
const cors = require('cors')({ origin: true });
const {
  verifyAdminRequest,
  validateFileBuffer,
  uploadToImageKit,
  deleteFromImageKit,
} = require('../backend/imagekit_service');

const imageKitPrivateKey = defineSecret('IMAGEKIT_PRIVATE_KEY');

exports.imagekitUpload = onRequest(
  { secrets: [imageKitPrivateKey], maxInstances: 5 },
  (req, res) => {
    cors(req, res, async () => {
      if (req.method !== 'POST') {
        return res.status(405).json({ error: 'Method not allowed.' });
      }
      try {
        process.env.IMAGEKIT_PRIVATE_KEY = imageKitPrivateKey.value();
        await verifyAdminRequest(admin, req.headers.authorization);

        const body = req.body || {};
        if (!body.fileBase64 || typeof body.fileBase64 !== 'string') {
          return res.status(400).json({ error: 'Missing fileBase64 payload.' });
        }

        const buffer = Buffer.from(body.fileBase64, 'base64');
        const validated = validateFileBuffer({
          buffer,
          originalName: body.fileName || 'upload',
          allowPdf: Boolean(body.allowPdf),
        });

        const result = await uploadToImageKit({
          buffer,
          fileName: validated.fileName,
          folder: body.folder || 'portfolio/general',
          contentType: validated.contentType,
        });
        return res.status(200).json(result);
      } catch (err) {
        return res.status(err.statusCode || 500).json({
          error: err.message || 'Image upload failed.',
        });
      }
    });
  }
);

exports.imagekitDelete = onRequest(
  { secrets: [imageKitPrivateKey], maxInstances: 5 },
  (req, res) => {
    cors(req, res, async () => {
      if (req.method !== 'POST' && req.method !== 'DELETE') {
        return res.status(405).json({ error: 'Method not allowed.' });
      }
      try {
        process.env.IMAGEKIT_PRIVATE_KEY = imageKitPrivateKey.value();
        await verifyAdminRequest(admin, req.headers.authorization);

        const body = req.body || {};
        const fileId = body.fileId || body.imageKitFileId;
        const result = await deleteFromImageKit(fileId);
        return res.status(200).json(result);
      } catch (err) {
        return res.status(err.statusCode || 500).json({
          error: err.message || 'Image deletion failed.',
        });
      }
    });
  }
);
