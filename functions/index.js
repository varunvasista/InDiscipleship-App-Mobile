const functions = require('firebase-functions');
const admin = require('firebase-admin');
const crypto = require('crypto');

admin.initializeApp();
const db = admin.firestore();

function generateSalt() {
  return crypto.randomBytes(16).toString('hex');
}

function hashPassword(password, salt) {
  return crypto.createHash('sha256').update(salt + password, 'utf8').digest('hex');
}

// Helper to check block status
function isBlocked(data) {
  if (data.verificationBlockedUntil) {
    const blockedUntil = data.verificationBlockedUntil.toDate();
    if (blockedUntil > new Date()) {
      const minutesLeft = Math.ceil((blockedUntil - new Date()) / 60000);
      throw new functions.https.HttpsError('resource-exhausted', `Too many failed attempts. Please try again in ${minutesLeft+1} minute(s).`);
    }
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

async function getUserByUsername(username) {
  const normalisedUsername = username.trim().toLowerCase();
  const users = db.collection('users');
  const docRef = users.doc(normalisedUsername);
  const doc = await docRef.get();
  if (doc.exists) {
    return { docRef, data: doc.data(), username: doc.id };
  }

  for (const field of ['usernameLower', 'username']) {
    const matches = await users
      .where(field, '==', normalisedUsername)
      .limit(1)
      .get();
    if (!matches.empty) {
      const match = matches.docs[0];
      return { docRef: match.ref, data: match.data(), username: match.id };
    }
  }

  if (!doc.exists) {
    throw new functions.https.HttpsError('not-found', 'User not found');
  }
}

async function getUserByFirebaseUid(firebaseUid) {
  const querySnapshot = await db.collection('users').where('firebaseUid', '==', firebaseUid).limit(1).get();
  if (querySnapshot.empty) {
    throw new functions.https.HttpsError('not-found', 'User not found for the given Firebase UID');
  }
  const doc = querySnapshot.docs[0];
  return { docRef: doc.ref, data: doc.data(), username: doc.id };
}

async function createFirebaseUserIfMissing(firebaseUid, username, fullName) {
  if (firebaseUid) return firebaseUid;
  try {
    const userRecord = await admin.auth().createUser({
      displayName: fullName || username,
    });
    return userRecord.uid;
  } catch (error) {
    throw new functions.https.HttpsError('internal', 'Failed to create Firebase authentication user.');
  }
}

async function generateCustomToken(firebaseUid) {
  return await admin.auth().createCustomToken(firebaseUid);
}

// ---------------------------------------------------------------------------
// loginUser
//
// This function authenticates a user using their username and password.
// To integrate securely with Firebase Authentication, it generates a Custom Token.
// We use a dedicated `firebaseUid` instead of the username for the Custom Token
// to prevent collisions and securely decouple the identity layer from the
// Firestore document structure (which uses username as the ID).
// 
// Backward Compatibility:
// If an existing user logs in and does not have a `firebaseUid`, this function
// automatically creates a Firebase Auth user for them, saves the `firebaseUid` 
// to their Firestore document, and continues the login process seamlessly.
// ---------------------------------------------------------------------------
exports.loginUser = functions.https.onCall(async (data, context) => {
  const username = (data.username || '').trim().toLowerCase();
  const password = data.password || '';

  if (!username) {
    throw new functions.https.HttpsError('invalid-argument', 'Username is required');
  }

  const { docRef, data: userData } = await getUserByUsername(username);

  // Rate limiting (simple)
  isBlocked(userData);

  const storedHash = userData.passwordHash;
  const salt = userData.salt;

  const inputHash = hashPassword(password, salt);

  if (inputHash === storedHash) {
    if (userData.isActive === false) {
      throw new functions.https.HttpsError(
        'failed-precondition',
        'Invalid username and password.'
      );
    }

    // Backward compatibility: if an existing user lacks a firebaseUid, create an Auth user for them.
    const firebaseUid = await createFirebaseUserIfMissing(userData.firebaseUid, username, userData.fullName);

    // Reset failed attempts on success and save firebaseUid
    await docRef.update({
      lastLoginAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      failedVerificationAttempts: 0,
      verificationBlockedUntil: null,
      firebaseUid: firebaseUid, // Store UID inside document
    });

    // Generate Custom Token using the secure Firebase UID instead of username
    const token = await generateCustomToken(firebaseUid);
    
    return {
      success: true,
      token: token,
      role: userData.role || 'disciple',
      username: username,
      firebaseUid: firebaseUid
    };
  } else {
    // Increment failed attempts
    const currentAttempts = userData.failedVerificationAttempts || 0;
    const newAttempts = currentAttempts + 1;
    if (newAttempts >= 5) {
      await docRef.update({
        failedVerificationAttempts: 0,
        verificationBlockedUntil: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 15 * 60000))
      });
      throw new functions.https.HttpsError('resource-exhausted', 'Too many failed attempts. Please try again in 15 minute(s).');
    } else {
      await docRef.update({ failedVerificationAttempts: newAttempts });
      throw new functions.https.HttpsError('unauthenticated', 'Invalid credentials');
    }
  }
});

// ---------------------------------------------------------------------------
// deactivateAccount
//
// Only the signed-in owner can deactivate their own account.
// ---------------------------------------------------------------------------
exports.deactivateAccount = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      'unauthenticated',
      'You must be signed in to deactivate your account.'
    );
  }

  const username = (data.username || '').trim().toLowerCase();
  if (!username) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Username is required.'
    );
  }

  const { docRef, data: userData } = await getUserByUsername(username);
  if (userData.firebaseUid !== context.auth.uid) {
    throw new functions.https.HttpsError(
      'permission-denied',
      'You can only deactivate your own account.'
    );
  }

  await docRef.update({
    isActive: false,
    isOnline: false,
    fcmTokens: [],
    accountDeactivatedAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
  });

  return { success: true };
});

// ---------------------------------------------------------------------------
// registerUser
//
// Registers a new user with a username and password.
// It also creates a Firebase Authentication user via the Admin SDK.
// The generated `firebaseUid` is stored in the user's Firestore document.
// This allows us to issue Custom Tokens bound to a secure, unique Firebase ID 
// while keeping the Firestore document ID as the username for data modeling.
// ---------------------------------------------------------------------------
exports.registerUser = functions.https.onCall(async (data, context) => {
  const username = (data.username || '').trim().toLowerCase();
  const password = data.password || '';
  const fullName = (data.fullName || '').trim();
  const language = data.language || '';
  const ageGroup = data.ageGroup || '';
  const country = data.country || '';
  const acceptedTerms = !!data.acceptedTerms;
  const securityAnswers = data.securityAnswers || {};

  if (!username || !password) {
    throw new functions.https.HttpsError('invalid-argument', 'Username and password are required');
  }

  // Normalize security answers
  const normalizedSecurityAnswers = {};
  for (const [key, value] of Object.entries(securityAnswers)) {
    normalizedSecurityAnswers[key] = (value || '').trim().toLowerCase();
  }

  const docRef = db.collection('users').doc(username);

  // Check existence quickly before creating Auth user
  const initialCheck = await docRef.get();
  if (initialCheck.exists) {
    throw new functions.https.HttpsError('already-exists', 'Username not available');
  }

  // Create the secure Firebase Authentication user
  const firebaseUid = await createFirebaseUserIfMissing(null, username, fullName);

  let transactionSuccess = false;
  try {
    // We use a transaction to ensure username is strictly unique
    await db.runTransaction(async (transaction) => {
      const doc = await transaction.get(docRef);
      if (doc.exists) {
        throw new functions.https.HttpsError('already-exists', 'Username not available');
    }

    const salt = generateSalt();
    const passwordHash = hashPassword(password, salt);

    transaction.set(docRef, {
      fullName: fullName,
      username: username,
      usernameLower: username,
      firebaseUid: firebaseUid, // Save securely generated Auth UID
      passwordHash: passwordHash,
      salt: salt,
      language: language,
      ageGroup: ageGroup,
      country: country,
      role: 'disciple',
      acceptedTerms: acceptedTerms,
      acceptedTermsAt: admin.firestore.FieldValue.serverTimestamp(),
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      securityAnswers: normalizedSecurityAnswers,
      failedVerificationAttempts: 0,
      verificationBlockedUntil: null,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      lastLoginAt: admin.firestore.FieldValue.serverTimestamp(),
      isActive: true,
      profileImageUrl: '',
      mentorId: '',
      mentorName: '',
    });

    const progressDocRef = db.collection('user_progress').doc(username);
    transaction.set(progressDocRef, {
      uid: username,
      currentWeek: 1,
      currentDay: 1,
      currentLessonId: 'week01_day01',
      completedLessons: 0,
      totalLessonsCompleted: 0,
      programProgress: 0.0,
      dayStreak: 0,
      badgeCount: 0,
      startedAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
  });
  transactionSuccess = true;
} catch (error) {
    if (!transactionSuccess && firebaseUid) {
      // Clean up orphaned Firebase Auth user if Firestore transaction fails
      await admin.auth().deleteUser(firebaseUid).catch(() => {});
    }
    throw error;
  }

  // Generate Custom Token using the secure Firebase UID instead of username
  const token = await generateCustomToken(firebaseUid);
  
  return {
    success: true,
    token: token,
    role: 'disciple',
    username: username,
    firebaseUid: firebaseUid
  };
});

// ---------------------------------------------------------------------------
// verifySecurityQuestions
// ---------------------------------------------------------------------------
exports.verifySecurityQuestions = functions.https.onCall(async (data, context) => {
  const username = (data.username || '').trim().toLowerCase();
  const answers = data.answers || {};

  if (!username) {
    throw new functions.https.HttpsError('invalid-argument', 'Username is required');
  }

  const { docRef, data: userData } = await getUserByUsername(username);
  isBlocked(userData);

  const storedAnswers = userData.securityAnswers || {};

  // Fetch active questions

  const defaultQuestionsDoc = await db
    .collection('security_questions')
    .doc('default_questions')
    .get();

  if (!defaultQuestionsDoc.exists) {
    throw new functions.https.HttpsError(
      'internal',
      'Security questions configuration missing'
    );
  }

  const defaultQuestionsData = defaultQuestionsDoc.data() || {};
  const allQuestions = Array.isArray(defaultQuestionsData.questions)
    ? defaultQuestionsData.questions
    : [];

  // Match the Flutter repository: sort configured questions and use the first two.
  const requiredQuestions = [...allQuestions]
    .sort((a, b) => (a.order ?? 0) - (b.order ?? 0))
    .slice(0, 2);

  if (
    requiredQuestions.length !== 2 ||
    requiredQuestions.some(q => !q.key)
  ) {
    throw new functions.https.HttpsError(
      'internal',
      'Security questions configuration is invalid.'
    );
  }

  const requiredKeys = requiredQuestions.map(q => q.key);

  // const defaultQuestionsDoc = await db.collection('security_questions').doc('default_questions').get();
  // if (!defaultQuestionsDoc.exists) {
  //   throw new functions.https.HttpsError('internal', 'Security questions configuration missing');
  // }
  // const defaultQuestionsData = defaultQuestionsDoc.data() || {};
  // const activeQuestions = defaultQuestionsData.questions || [];
  // const requiredKeys = activeQuestions.map(q => q.key);


  let isMatch = true;
  console.log('Username:', username);
  console.log('Required question keys:', requiredKeys);
  console.log('Submitted answer keys:', Object.keys(answers));
  console.log('Stored answer keys:', Object.keys(storedAnswers));



  for (const key of requiredKeys) {
    const submittedAnswer = answers[key];
    const storedAnswer = storedAnswers[key];

    if (
      typeof submittedAnswer !== 'string' ||
      submittedAnswer.trim().length === 0
    ) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'All active security questions must be answered.'
      );
    }

    if (typeof storedAnswer !== 'string') {
      console.error('Missing stored security answer for key:', key);
      isMatch = false;
      break;
    }

    const submittedNormalized = submittedAnswer.trim().toLowerCase();
    const storedNormalized = storedAnswer.trim().toLowerCase();

    if (submittedNormalized !== storedNormalized) {
      isMatch = false;
      break;
    }
  }
  if (isMatch) {
    const resetToken = crypto.randomBytes(32).toString('hex');

    const resetTokenHash = crypto
      .createHash('sha256')
      .update(resetToken)
      .digest('hex');

    await docRef.update({
      failedVerificationAttempts: 0,
      verificationBlockedUntil: null,
      passwordResetTokenHash: resetTokenHash,
      passwordResetTokenExpiresAt: admin.firestore.Timestamp.fromDate(
        new Date(Date.now() + 10 * 60 * 1000)
      ),
    });

    return {
      success: true,
      resetToken: resetToken,
    };
  } else {
    const currentAttempts = userData.failedVerificationAttempts || 0;
    const newAttempts = currentAttempts + 1;
    if (newAttempts >= 5) {
      await docRef.update({
        failedVerificationAttempts: 0,
        verificationBlockedUntil: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 15 * 60000))
      });
      throw new functions.https.HttpsError('resource-exhausted', 'Too many failed attempts. Please try again in 15 minute(s).');
    } else {
      await docRef.update({ failedVerificationAttempts: newAttempts });
      throw new functions.https.HttpsError('unauthenticated', 'Invalid security answers');
    }
  }
});

// ---------------------------------------------------------------------------
// resetPassword
// ---------------------------------------------------------------------------
exports.resetPassword = functions.https.onCall(async (data, context) => {
  const username = (data.username || '').trim().toLowerCase();
  const newPassword = data.newPassword || '';
  const resetToken = data.resetToken || '';
  if (
    typeof newPassword !== 'string' ||
    newPassword.length < 4
  ) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Password must be at least 4 characters.'
    );
  }

  if (!username || !newPassword || !resetToken) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Username, new password, and reset token are required.'
    );
  }

 

  const { docRef } = await getUserByUsername(username);

  const submittedTokenHash = crypto
    .createHash('sha256')
    .update(resetToken)
    .digest('hex');

  const salt = generateSalt();
  const passwordHash = hashPassword(newPassword, salt);

  await db.runTransaction(async (transaction) => {
    const snapshot = await transaction.get(docRef);

    if (!snapshot.exists) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Invalid or expired reset authorization.'
      );
    }

    const userData = snapshot.data();
    const storedTokenHash = userData.passwordResetTokenHash;
    const expiresAt = userData.passwordResetTokenExpiresAt;

    if (
      typeof storedTokenHash !== 'string' ||
      storedTokenHash !== submittedTokenHash ||
      !expiresAt ||
      typeof expiresAt.toDate !== 'function' ||
      expiresAt.toDate().getTime() <= Date.now()
    ) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'Invalid or expired reset authorization. Verify your answers again.'
      );
    }

    transaction.update(docRef, {
      passwordHash: passwordHash,
      salt: salt,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      passwordResetTokenHash: admin.firestore.FieldValue.delete(),
      passwordResetTokenExpiresAt: admin.firestore.FieldValue.delete(),
    });
  });

  return { success: true };
});

// ---------------------------------------------------------------------------
// changePassword
// ---------------------------------------------------------------------------
exports.changePassword = functions.https.onCall(async (data, context) => {
  // Requires authentication
  if (!context.auth || !context.auth.uid) {
    throw new functions.https.HttpsError('unauthenticated', 'Must be authenticated');
  }

  const firebaseUid = context.auth.uid;
  const currentPassword = data.currentPassword || '';
  const newPassword = data.newPassword || '';

  const { docRef, data: userData } = await getUserByFirebaseUid(firebaseUid);
  
  isBlocked(userData);

  const storedHash = userData.passwordHash;
  const salt = userData.salt;
  const inputHash = hashPassword(currentPassword, salt);

  if (inputHash === storedHash) {
    const newSalt = generateSalt();
    const newHash = hashPassword(newPassword, newSalt);

    await docRef.update({
      passwordHash: newHash,
      salt: newSalt,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
      failedVerificationAttempts: 0,
      verificationBlockedUntil: null,
    });
    return { success: true };
  } else {
    // Increment failed attempts
    const currentAttempts = userData.failedVerificationAttempts || 0;
    const newAttempts = currentAttempts + 1;
    if (newAttempts >= 5) {
      await docRef.update({
        failedVerificationAttempts: 0,
        verificationBlockedUntil: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 15 * 60000))
      });
      throw new functions.https.HttpsError('resource-exhausted', 'Too many failed attempts. Please try again in 15 minute(s).');
    } else {
      await docRef.update({ failedVerificationAttempts: newAttempts });
      throw new functions.https.HttpsError('unauthenticated', 'Invalid current password');
    }
  }
});

// ---------------------------------------------------------------------------
// isUsernameAvailable
// ---------------------------------------------------------------------------
exports.isUsernameAvailable = functions.https.onCall(async (data, context) => {
  const username = (data.username || '').trim().toLowerCase();
  if (!username) {
    return { available: false };
  }

  try {
    await getUserByUsername(username);
    return { available: false };
  } catch (error) {
    if (error.code === 'not-found') {
      return { available: true };
    }
    throw error;
  }
});

// Inactive accounts are intentionally hidden from password recovery.
exports.accountExistsForRecovery = functions.https.onCall(async (data, context) => {
  const username = (data.username || '').trim().toLowerCase();
  if (!username) {
    throw new functions.https.HttpsError(
      'invalid-argument',
      'Username is required'
    );
  }

  try {
    const { data: userData } = await getUserByUsername(username);
    return { exists: userData.isActive !== false };
  } catch (error) {
    if (error.code === 'not-found') {
      return { exists: false };
    }
    throw error;
  }
});

// ==========================================
// TEMPORARY MIGRATION: Fix old mentor invites
// ==========================================
exports.migrateInvites = functions.https.onRequest(async (req, res) => {
  try {
    const invitesSnapshot = await db.collection('mentor_invites').get();
    let count = 0;
    for (const doc of invitesSnapshot.docs) {
      const data = doc.data();
      if (!data.discipleName) {
        const discipleId = data.discipleId;
        const userSnapshot = await db.collection('users').doc(discipleId).get();
        const progressSnapshot = await db.collection('user_progress').doc(discipleId).get();
        
        let discipleName = 'Disciple';
        let profileImageUrl = null;
        let journeyLevel = 'Level 1';
        
        if (userSnapshot.exists) {
          discipleName = userSnapshot.data().fullName || 'Disciple';
          profileImageUrl = userSnapshot.data().profileImageUrl || null;
        }
        
        if (progressSnapshot.exists) {
          const week = progressSnapshot.data().currentWeek || 1;
          journeyLevel = 'Level ' + week;
        }
        
        await doc.ref.update({
          discipleName: discipleName,
          profileImageUrl: profileImageUrl,
          journeyLevel: journeyLevel
        });
        count++;
      }
    }
    res.status(200).send(`Migration complete. Updated ${count} old invites!`);
  } catch (error) {
    console.error("Migration failed:", error);
    res.status(500).send(`Migration failed: ${error.message}`);
  }
});