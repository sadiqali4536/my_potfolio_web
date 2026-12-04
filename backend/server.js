require('dotenv').config();
const express = require('express');
const cors = require('cors');
const multer = require('multer');
const admin = require('firebase-admin');
const {
  verifyAdminRequest,
  validateFileBuffer,
  uploadToImageKit,
  deleteFromImageKit,
  MAX_PDF_BYTES,
} = require('./imagekit_service');

const app = express();
const port = Number(process.env.PORT || 8787);

const allowedOriginsRaw = process.env.ALLOWED_ORIGINS || '*';
const allowedOrigins = allowedOriginsRaw
  .split(',')
  .map((s) => s.trim())
  .filter(Boolean);

app.use(
  cors({
    origin: allowedOrigins.includes('*') ? true : allowedOrigins,
    methods: ['GET', 'POST', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization'],
  })
);
app.use(express.json({ limit: '15mb' }));

const upload = multer({
  storage: multer.memoryStorage(),
  limits: { fileSize: MAX_PDF_BYTES },
});

app.get('/api/health', (_req, res) => {
  const configured = Boolean((process.env.IMAGEKIT_PRIVATE_KEY || '').trim());
  res.json({
    ok: true,
    service: 'portfolio-imagekit-backend',
    urlEndpoint:
      process.env.IMAGEKIT_URL_ENDPOINT || 'https://ik.imagekit.io/ymugeqxzm',
    imageKitConfigured: configured,
  });
});

app.post(
  '/api/imagekit/upload',
  upload.single('file'),
  async (req, res) => {
    try {
      await verifyAdminRequest(admin, req.headers.authorization);

      let buffer = req.file?.buffer;
      let originalName = req.file?.originalname || req.body?.fileName || 'upload';
      const folder = req.body?.folder || 'portfolio/general';
      const allowPdf =
        String(req.body?.allowPdf || '').toLowerCase() === 'true';

      if (!buffer && typeof req.body?.fileBase64 === 'string') {
        buffer = Buffer.from(req.body.fileBase64, 'base64');
      }

      const validated = validateFileBuffer({
        buffer,
        originalName,
        allowPdf,
      });

      const result = await uploadToImageKit({
        buffer,
        fileName: validated.fileName,
        folder,
        contentType: validated.contentType,
      });

      return res.status(200).json(result);
    } catch (err) {
      const status = err.statusCode || 500;
      return res.status(status).json({
        error: err.message || 'Image upload failed.',
      });
    }
  }
);

app.post('/api/imagekit/delete', async (req, res) => {
  try {
    await verifyAdminRequest(admin, req.headers.authorization);
    const fileId = req.body?.fileId || req.body?.imageKitFileId;
    const result = await deleteFromImageKit(fileId);
    return res.status(200).json(result);
  } catch (err) {
    const status = err.statusCode || 500;
    return res.status(status).json({
      error: err.message || 'Image deletion failed.',
    });
  }
});

app.use((err, _req, res, _next) => {
  if (err && err.code === 'LIMIT_FILE_SIZE') {
    return res.status(413).json({
      error: 'Uploaded file exceeds the maximum allowed server size limit.',
    });
  }
  return res.status(500).json({ error: err?.message || 'Unexpected error.' });
});

app.listen(port, () => {
  console.log(
    `Portfolio ImageKit backend listening on http://localhost:${port}`
  );
});
