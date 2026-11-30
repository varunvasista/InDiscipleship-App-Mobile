const admin = require('firebase-admin');
const crypto = require('crypto');

admin.initializeApp();
const db = admin.firestore();

async function auditUsers() {
  const snapshot = await db.collection('users').get();
  console.log(`Found ${snapshot.size} users.`);
  
  snapshot.forEach(doc => {
    const data = doc.data();
    console.log('---');
    console.log('Username:', data.username);
    console.log('Document Path:', doc.ref.path);
    console.log('Stored Salt:', data.salt);
    console.log('Stored Hash:', data.passwordHash);
    console.log('Failed Attempts:', data.failedVerificationAttempts);
    if (data.verificationBlockedUntil) {
      console.log('Blocked Until:', data.verificationBlockedUntil.toDate());
    }
  });
}

auditUsers().catch(console.error);
