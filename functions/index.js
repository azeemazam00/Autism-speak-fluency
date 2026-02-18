const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();
const db = admin.firestore();

exports.saveRecordingResult = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "User must be signed in.");
  }

  const userId = context.auth.uid;
  const result = {
    transcript: data.transcript,
    fluencyScore: data.fluencyScore,
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
  };

  await db.collection("users").doc(userId).collection("recordings").add(result);
  return { success: true, message: "Recording saved successfully!" };
});
