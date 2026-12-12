// Creates a Rishta Coordinator (admin) login.
//
// On the live project:
//   GOOGLE_APPLICATION_CREDENTIALS=service-account.json \
//     node scripts/make-admin.mjs <project-id> <username> <password> "<name>"
// On the emulator:
//   FIREBASE_AUTH_EMULATOR_HOST=127.0.0.1:9099 FIRESTORE_EMULATOR_HOST=127.0.0.1:8080 \
//     node scripts/make-admin.mjs demo-nikah coordinator coordinator-pass-1 "Rishta Coordinator"
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";

const [projectId, username, password, name = username] = process.argv.slice(2);
if (!projectId || !username || !password || password.length < 8) {
  console.error("Usage: node scripts/make-admin.mjs <project-id> <username> <password (8+ chars)> [name]");
  process.exit(1);
}
initializeApp({ projectId });
const email = `${username.toLowerCase()}@members.nikah.invalid`;
let user;
try {
  user = await getAuth().getUserByEmail(email);
  await getAuth().updateUser(user.uid, { password });
} catch {
  user = await getAuth().createUser({ email, password, displayName: name });
}
await getFirestore().doc(`admins/${user.uid}`).set({ name, username });
console.log(`Rishta Coordinator login ready: ${username} (uid ${user.uid})`);
process.exit(0);
