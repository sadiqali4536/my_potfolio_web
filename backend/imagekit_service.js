const fs = require('fs');
const path = require('path');

const MAX_IMAGE_BYTES = 5 * 1024 * 1024; // 5 MB
const MAX_PDF_BYTES = 10 * 1024 * 1024; // 10 MB

const ALLOWED_IMAGE_MIME = new Set([
  'image/png',
  'image/jpeg',
  'image/webp',
  'image/gif',
]);

const ALLOWED_PDF_MIME = new Set(['application/pdf']);

let adminAppInitialized = false;

function initFirebaseAdmin(admin) {
  if (adminAppInitialized || admin.apps.length > 0) {
    adminAppInitialized = true;
    return admin;
  }

  const projectId = process.env.FIREBASE_PROJECT_ID || 'task-192a1';
  const rawJson = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
  const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;

  if (rawJson && rawJson.trim()) {
    const cert = JSON.parse(rawJson);
    admin.initializeApp({
      credential: admin.credential.cert(cert),
      projectId: cert.project_id || projectId,
    });
  } else if (serviceAccountPath) {
    const resolved = path.isAbsolute(serviceAccountPath)
      ? serviceAccountPath
      : path.resolve(__dirname, serviceAccountPath);
    if (fs.existsSync(resolved)) {
      const cert = require(resolved);
      admin.initializeApp({
        credential: admin.credential.cert(cert),
        projectId: cert.project_id || projectId,
      });
    } else {
      admin.initializeApp({ projectId });
    }
  } else {
    admin.initializeApp({ projectId });
  }

  adminAppInitialized = true;
  return admin;
}

async function verifyAdminRequest(admin, authHeader) {
  initFirebaseAdmin(admin);
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    const err = new Error('Missing or invalid Authorization Bearer token.');
    err.statusCode = 401;
    throw err;
  }

  const idToken = authHeader.slice('Bearer '.length).trim();
  if (!idToken) {
    const err = new Error('Empty Firebase ID token.');
    err.statusCode = 401;
    throw err;
  }

  let decoded;
  try {
    decoded = await admin.auth().verifyIdToken(idToken, true);
  } catch (e) {
    const err = new Error(`Invalid or expired Firebase ID token: ${e.message}`);
    err.statusCode = 401;
    throw err;
  }

  if (decoded.admin !== true) {
    const err = new Error(
      'Forbidden: administrator custom claim (admin == true) is required.'
    );
    err.statusCode = 403;
    throw err;
  }

  return decoded;
}

function detectMagicMimeType(buffer) {
  if (!Buffer.isBuffer(buffer) || buffer.length < 4) return null;

  // PNG: 89 50 4E 47
  if (
    buffer[0] === 0x89 &&
    buffer[1] === 0x50 &&
    buffer[2] === 0x4e &&
    buffer[3] === 0x47
  ) {
    return 'image/png';
  }
  // JPEG: FF D8 FF
  if (buffer[0] === 0xff && buffer[1] === 0xd8 && buffer[2] === 0xff) {
    return 'image/jpeg';
  }
  // GIF: GIF8
  if (
    buffer[0] === 0x47 &&
    buffer[1] === 0x49 &&
    buffer[2] === 0x46 &&
    buffer[3] === 0x38
  ) {
    return 'image/gif';
  }
  // WEBP: RIFF....WEBP
  if (
    buffer.length >= 12 &&
    buffer.toString('ascii', 0, 4) === 'RIFF' &&
    buffer.toString('ascii', 8, 12) === 'WEBP'
  ) {
    return 'image/webp';
  }
  // PDF: %PDF-
  if (buffer.length >= 5 && buffer.toString('ascii', 0, 5) === '%PDF-') {
    return 'application/pdf';
  }

  return null;
}

function sanitizeFileName(name) {
  const cleaned = String(name || 'file')
    .replace(/[^a-zA-Z0-9._-]/g, '_')
    .replace(/^_+/, '');
  return cleaned || `upload_${Date.now()}`;
}

function sanitizeFolder(folder) {
  const raw = String(folder || 'portfolio/general')
    .replace(/\\/g, '/')
    .replace(/[^a-zA-Z0-9/_-]/g, '')
    .replace(/\/+/g, '/')
    .replace(/^\/+|\/+$/g, '');
  const safe = raw || 'portfolio/general';
  return `/${safe}`;
}

function validateFileBuffer({ buffer, originalName, allowPdf = false }) {
  if (!Buffer.isBuffer(buffer) || buffer.length === 0) {
    const err = new Error('Uploaded file buffer is empty.');
    err.statusCode = 400;
    throw err;
  }

  const detectedMime = detectMagicMimeType(buffer);
  if (!detectedMime) {
    const err = new Error(
      'Unsupported or unrecognized file format. Allowed: PNG, JPG, JPEG, WEBP, GIF' +
        (allowPdf ? ', PDF.' : '.')
    );
    err.statusCode = 400;
    throw err;
  }

  if (ALLOWED_IMAGE_MIME.has(detectedMime)) {
    if (buffer.length > MAX_IMAGE_BYTES) {
      const err = new Error('Image exceeds maximum allowed size of 5 MB.');
      err.statusCode = 413;
      throw err;
    }
  } else if (allowPdf && ALLOWED_PDF_MIME.has(detectedMime)) {
    if (buffer.length > MAX_PDF_BYTES) {
      const err = new Error('PDF exceeds maximum allowed size of 10 MB.');
      err.statusCode = 413;
      throw err;
    }
  } else {
    const err = new Error(
      `Disallowed content type "${detectedMime}". Only PNG, JPG, JPEG, WEBP, GIF${
        allowPdf ? ', PDF' : ''
      } allowed.`
    );
    err.statusCode = 400;
    throw err;
  }

  return {
    contentType: detectedMime,
    fileName: sanitizeFileName(originalName),
    fileSize: buffer.length,
  };
}

function getImageKitAuthHeader() {
  const privateKey = (process.env.IMAGEKIT_PRIVATE_KEY || '').trim();
  if (!privateKey) {
    const err = new Error(
      'Server misconfiguration: IMAGEKIT_PRIVATE_KEY environment variable is missing.'
    );
    err.statusCode = 500;
    throw err;
  }
  const encoded = Buffer.from(`${privateKey}:`).toString('base64');
  return `Basic ${encoded}`;
}

async function uploadToImageKit({ buffer, fileName, folder, contentType }) {
  const authHeader = getImageKitAuthHeader();
  const safeFolder = sanitizeFolder(folder);
  const safeName = sanitizeFileName(fileName);

  const form = new FormData();
  form.append(
    'file',
    new Blob([buffer], { type: contentType }),
    safeName
  );
  form.append('fileName', safeName);
  form.append('folder', safeFolder);
  form.append('useUniqueFileName', 'true');

  const response = await fetch('https://upload.imagekit.io/api/v1/files/upload', {
    method: 'POST',
    headers: {
      Authorization: authHeader,
    },
    body: form,
  });

  const payload = await response.json().catch(() => ({}));
  if (!response.ok || !payload.url || !payload.fileId) {
    const msg =
      payload.message || payload.help || `ImageKit upload failed (${response.status}).`;
    const err = new Error(msg);
    err.statusCode = response.status >= 400 && response.status < 500 ? 400 : 502;
    throw err;
  }

  return {
    imageUrl: payload.url,
    imageKitFileId: payload.fileId,
    imageKitFilePath: payload.filePath || `${safeFolder}/${payload.name || safeName}`,
    fileName: payload.name || safeName,
    contentType,
    fileSize: payload.size || buffer.length,
    thumbnailUrl: payload.thumbnailUrl || '',
  };
}

async function deleteFromImageKit(fileId) {
  const cleanId = String(fileId || '').trim();
  if (!cleanId || !/^[a-zA-Z0-9_-]{8,128}$/.test(cleanId)) {
    const err = new Error('Invalid or missing ImageKit fileId.');
    err.statusCode = 400;
    throw err;
  }

  const authHeader = getImageKitAuthHeader();
  const response = await fetch(
    `https://api.imagekit.io/v1/files/${encodeURIComponent(cleanId)}`,
    {
      method: 'DELETE',
      headers: {
        Authorization: authHeader,
      },
    }
  );

  if (response.status === 204 || response.ok) {
    return { deleted: true, fileId: cleanId };
  }

  const payload = await response.json().catch(() => ({}));
  if (response.status === 404) {
    return { deleted: true, notFound: true, fileId: cleanId };
  }

  const err = new Error(
    payload.message || `ImageKit delete failed with status ${response.status}.`
  );
  err.statusCode = 502;
  throw err;
}

module.exports = {
  initFirebaseAdmin,
  verifyAdminRequest,
  validateFileBuffer,
  uploadToImageKit,
  deleteFromImageKit,
  sanitizeFolder,
  sanitizeFileName,
  MAX_IMAGE_BYTES,
  MAX_PDF_BYTES,
};
