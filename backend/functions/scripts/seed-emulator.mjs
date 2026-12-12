// Fills the local emulator with a Rishta Coordinator, sample families and settings,
// so the app can be tried without a real Firebase project.
// Run while `npm run serve` is running:
//   node scripts/seed-emulator.mjs
// Logins: coordinator / coordinator-pass-1, and demo / demo-pass-1 (a family).
process.env.FIREBASE_AUTH_EMULATOR_HOST ??= "127.0.0.1:9099";
process.env.FIRESTORE_EMULATOR_HOST ??= "127.0.0.1:8080";
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore, Timestamp } from "firebase-admin/firestore";

const projectId = "demo-nikah";
initializeApp({ projectId });
const auth = getAuth();
const db = getFirestore();
const DOMAIN = "members.nikah.invalid";

async function login(username, password) {
  const email = `${username}@${DOMAIN}`;
  try {
    return await auth.getUserByEmail(email);
  } catch {
    return await auth.createUser({ email, password });
  }
}

const coordinator = await login("coordinator", "coordinator-pass-1");
await db.doc(`admins/${coordinator.uid}`).set({ name: "Rishta Coordinator", username: "coordinator" });
await db.doc("config/app").set({
  freeUntil: Timestamp.fromDate(new Date(Date.now() + 180 * 86400000)),
  connectFeeInr: 100,
  supportWhatsApp: "910000000000",
});

const people = [
  ["demo", "male", "1996-04-12", "Imran", "Shivamogga", "B.E. Civil", "Site engineer", "Dakhni", "Sunni", "never_married"],
  ["ayesha", "female", "2000-02-03", "Ayesha", "Shivamogga", "B.Com", "Accountant", "Dakhni", "Sunni", "never_married"],
  ["sana", "female", "1999-08-21", "Sana", "Bhadravati", "M.Sc Chemistry", "Teacher", "Dakhni", "Sunni", "never_married"],
  ["fathima", "female", "1997-11-30", "Fathima", "Sagar", "BUMS", "Doctor", "Navayath", "Sunni", "never_married"],
  ["rukhsar", "female", "1995-05-15", "Rukhsar", "Shikaripura", "B.A.", "Homemaker", "Dakhni", "Sunni", "divorced"],
  ["zoya", "female", "2002-01-09", "Zoya", "Siralkoppa", "PUC", "Tailoring", "Beary", "Sunni", "never_married"],
  ["farhan", "male", "1994-07-07", "Farhan", "Sorab", "Diploma", "Business", "Dakhni", "Sunni", "never_married"],
];
let next = 1001;
for (const [username, gender, dob, name, city, education, occupation, community, sect, marital] of people) {
  const u = await login(username, `${username}-pass-1`);
  const profileId = `p_${username}`;
  const code = `${gender === "male" ? "G" : "B"}${next++}`;
  const now = Timestamp.now();
  await db.doc(`profiles/${profileId}`).set({
    code, name, gender, dob: Timestamp.fromDate(new Date(`${dob}T00:00:00Z`)), heightCm: gender === "male" ? 175 : 160,
    maritalStatus: marital, sect, community, motherTongue: "Urdu", education, occupation, income: "",
    city, district: "Shivamogga",
    familyDetails: "Father runs a shop. Two brothers and one sister. Mother is a homemaker.",
    religiousPractice: "Prays five times. Wears hijab.".replace(gender === "male" ? " Wears hijab." : "", ""),
    about: "Simple, family-minded and kind.",
    partnerPreferences: "A practising, educated family from Shivamogga district.",
    status: "active", ownerUid: u.uid, createdAt: now, updatedAt: now, verifiedAt: now, verifiedBy: coordinator.uid,
  });
  await db.doc(`private/${profileId}`).set({ phone: "+910000000000", guardianName: "Father", username, uid: u.uid });
  await db.doc(`users/${u.uid}`).set({
    username, profileId, active: true, mustChangePassword: username !== "demo",
    termsAcceptedAt: username === "demo" ? now : null, blockedProfileIds: [], createdAt: now,
  });
}
await db.doc("counters/profiles").set({ next });
// Ayesha has already sent the demo family an interest.
const ay = await db.doc("profiles/p_ayesha").get();
const de = await db.doc("profiles/p_demo").get();
await db.doc("interests/p_ayesha_p_demo").set({
  fromProfileId: "p_ayesha", toProfileId: "p_demo", fromUid: ay.get("ownerUid"), toUid: de.get("ownerUid"),
  fromCode: ay.get("code"), toCode: de.get("code"), status: "pending", feeApplies: false, feeInr: 0,
  feePaid: false, contactsShared: false, createdAt: Timestamp.now(), respondedAt: null,
});
console.log("Seeded. Logins: coordinator / coordinator-pass-1, demo / demo-pass-1");
process.exit(0);
