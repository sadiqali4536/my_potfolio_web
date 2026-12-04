/**
 * Trusted server-side / local Admin SDK script to grant or revoke the
 * `admin: true` custom claim on a Firebase Authentication user.
 *
 * Prerequisites:
 *   1. Download a Service Account JSON key from Firebase Console:
 *      Project Settings -> Service accounts -> Generate new private key
 *   2. Save it locally as `scripts/serviceAccountKey.json` (gitignored).
 *   3. Run:
 *        cd scripts
 *        npm install
 *        node set_admin_claim.js <ADMIN_EMAIL>
 */
const fs = require('fs');
const path = require('path');
const admin = require('firebase-admin');

const keyPath = path.join(__dirname, 'serviceAccountKey.json');
if (!fs.existsSync(keyPath)) {
  console.error('❌ Missing scripts/serviceAccountKey.json');
  console.error(
    'Download it from Firebase Console -> Project Settings -> Service accounts.'
  );
  process.exit(1);
}

const email = process.argv[2];
const revoke = process.argv.includes('--revoke');

if (!email) {
  console.error('Usage: node set_admin_claim.js <admin-email> [--revoke]');
  process.exit(1);
}

const serviceAccount = require(keyPath);

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount),
  projectId: 'task-192a1',
});

async function run() {
  const user = await admin.auth().getUserByEmail(email);
  const claims = revoke ? { admin: false } : { admin: true };
  await admin.auth().setCustomUserClaims(user.uid, claims);

  if (!revoke) {
    await admin
      .firestore()
      .collection('admins')
      .doc(user.uid)
      .set(
        {
          uid: user.uid,
          email: user.email || email,
          role: 'admin',
          updatedAt: admin.firestore.FieldValue.serverTimestamp(),
        },
        { merge: true }
      );
  }

  console.log(
    `✅ Successfully ${revoke ? 'revoked' : 'granted'} admin custom claim for ${user.email} (uid: ${user.uid}).`
  );
  console.log(
    'ℹ️ Ask the user to sign out and sign back in (or refresh their ID token) for the claim to take effect.'
  );
  process.exit(0);
}

run().catch((err) => {
  console.error('❌ Failed to update custom claims:', err);
  process.exit(1);
});
