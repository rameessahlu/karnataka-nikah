/**
 * Cloud Functions for the nikah app.
 *
 * Everything that needs special power lives here, so the app itself can
 * never do it on its own:
 *  - the Rishta Coordinator creates logins, resets passwords and changes a profile's status
 *  - a family sends an interest (at most 5 a day), accepts or declines one
 *  - a family deletes its own account (Play Store and DPDP Act rule)
 *
 * Plain reads (browse, search, my interests) go straight to Firestore and are
 * guarded by firestore.rules.
 */
import { initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, Timestamp, getFirestore } from "firebase-admin/firestore";
import { setGlobalOptions } from "firebase-functions/v2";
import { CallableRequest, HttpsError, onCall } from "firebase-functions/v2/https";
import { randomInt } from "node:crypto";

initializeApp();
setGlobalOptions({ region: "asia-south1", maxInstances: 5 });

const db = getFirestore();
const auth = getAuth();

/**
 * Usernames are turned into a fake email so Firebase's normal
 * email + password login can be used. ".invalid" is a reserved domain,
 * so no email can ever be sent to these addresses.
 * Never change this once real families have logins.
 */
export const LOGIN_DOMAIN = "members.nikah.invalid";
export const DAILY_INTEREST_LIMIT = 5;
const IST_OFFSET_MS = 5.5 * 60 * 60 * 1000;

export const PROFILE_STATUSES = ["active", "engaged", "on_hold", "married", "removed"] as const;
type ProfileStatus = (typeof PROFILE_STATUSES)[number];
const GENDERS = ["male", "female"] as const;
const MARITAL = ["never_married", "divorced", "widowed"] as const;

// ---------- small helpers ----------

export function usernameToEmail(username: string): string {
  return `${username.trim().toLowerCase()}@${LOGIN_DOMAIN}`;
}

/** Day number in India time, used for the 5-a-day limit. */
export function istDay(now = Date.now()): number {
  return Math.floor((now + IST_OFFSET_MS) / 86_400_000);
}

/** Easy-to-read temporary password: no 0/O or 1/l/I. */
export function tempPassword(): string {
  const letters = "abcdefghjkmnpqrstuvwxyz";
  const digits = "23456789";
  let out = "";
  for (let i = 0; i < 4; i++) out += letters[randomInt(letters.length)];
  for (let i = 0; i < 4; i++) out += digits[randomInt(digits.length)];
  return out;
}

export function ageOn(dob: Date, now = new Date()): number {
  let age = now.getUTCFullYear() - dob.getUTCFullYear();
  const m = now.getUTCMonth() - dob.getUTCMonth();
  if (m < 0 || (m === 0 && now.getUTCDate() < dob.getUTCDate())) age--;
  return age;
}

/** Legal marriage age in India: 21 for men, 18 for women. */
export function minAge(gender: string): number {
  return gender === "male" ? 21 : 18;
}

async function requireAdmin(req: CallableRequest): Promise<string> {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Please log in.");
  const admin = await db.doc(`admins/${uid}`).get();
  if (!admin.exists) throw new HttpsError("permission-denied", "Only the Rishta Coordinator can do this.");
  return uid;
}

async function requireMember(req: CallableRequest) {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Please log in.");
  const user = await db.doc(`users/${uid}`).get();
  if (!user.exists || user.get("active") !== true) {
    throw new HttpsError("permission-denied", "This login is not active.");
  }
  return { uid, user };
}

function str(v: unknown, field: string, { required = false, max = 2000 } = {}): string {
  if (v === undefined || v === null || v === "") {
    if (required) throw new HttpsError("invalid-argument", `${field} is required.`);
    return "";
  }
  if (typeof v !== "string") throw new HttpsError("invalid-argument", `${field} must be text.`);
  const s = v.trim();
  if (s.length > max) throw new HttpsError("invalid-argument", `${field} is too long.`);
  if (required && !s) throw new HttpsError("invalid-argument", `${field} is required.`);
  return s;
}

function oneOf<T extends string>(v: unknown, field: string, allowed: readonly T[]): T {
  if (typeof v !== "string" || !allowed.includes(v as T)) {
    throw new HttpsError("invalid-argument", `${field} must be one of ${allowed.join(", ")}.`);
  }
  return v as T;
}

/** Profile fields the Rishta Coordinator can set. Phone numbers never go here. */
export function cleanProfile(input: Record<string, unknown>) {
  const gender = oneOf(input.gender, "gender", GENDERS);
  const dobStr = str(input.dob, "dob", { required: true, max: 10 });
  if (!/^\d{4}-\d{2}-\d{2}$/.test(dobStr)) throw new HttpsError("invalid-argument", "dob must be YYYY-MM-DD.");
  const dob = new Date(`${dobStr}T00:00:00Z`);
  if (Number.isNaN(dob.getTime())) throw new HttpsError("invalid-argument", "dob is not a real date.");
  const age = ageOn(dob);
  if (age < minAge(gender)) {
    throw new HttpsError("failed-precondition", `Too young: must be at least ${minAge(gender)}.`);
  }
  if (age > 80) throw new HttpsError("invalid-argument", "Please check the date of birth.");
  const height = input.heightCm === undefined || input.heightCm === null || input.heightCm === "" ? null : Number(input.heightCm);
  if (height !== null && (!Number.isInteger(height) || height < 120 || height > 220)) {
    throw new HttpsError("invalid-argument", "heightCm must be between 120 and 220.");
  }
  return {
    name: str(input.name, "name", { required: true, max: 80 }),
    gender,
    dob: Timestamp.fromDate(dob),
    heightCm: height,
    maritalStatus: oneOf(input.maritalStatus ?? "never_married", "maritalStatus", MARITAL),
    sect: str(input.sect, "sect", { max: 60 }),
    community: str(input.community, "community", { max: 60 }),
    motherTongue: str(input.motherTongue, "motherTongue", { max: 60 }),
    education: str(input.education, "education", { max: 200 }),
    occupation: str(input.occupation, "occupation", { max: 200 }),
    income: str(input.income, "income", { max: 100 }),
    city: str(input.city, "city", { required: true, max: 80 }),
    district: str(input.district, "district", { max: 80 }),
    familyDetails: str(input.familyDetails, "familyDetails"),
    religiousPractice: str(input.religiousPractice, "religiousPractice", { max: 500 }),
    about: str(input.about, "about"),
    partnerPreferences: str(input.partnerPreferences, "partnerPreferences"),
  };
}

function cleanPrivate(input: Record<string, unknown>) {
  return {
    phone: str(input.phone, "phone", { required: true, max: 20 }),
    guardianName: str(input.guardianName, "guardianName", { max: 80 }),
    guardianRelation: str(input.guardianRelation, "guardianRelation", { max: 40 }),
    guardianPhone: str(input.guardianPhone, "guardianPhone", { max: 20 }),
    idCheckNote: str(input.idCheckNote, "idCheckNote", { max: 300 }),
    notes: str(input.notes, "notes"),
  };
}

// ---------- Rishta Coordinator (admin) functions ----------

/**
 * The Rishta Coordinator adds a verified profile and makes its login in one step.
 * Returns the username and a first password to send on WhatsApp.
 */
export const createMember = onCall(async (req) => {
  const adminUid = await requireAdmin(req);
  const data = (req.data ?? {}) as Record<string, unknown>;
  const username = str(data.username, "username", { required: true, max: 20 }).toLowerCase();
  if (!/^[a-z0-9][a-z0-9._]{3,19}$/.test(username)) {
    throw new HttpsError("invalid-argument", "Username: 4 to 20 letters or numbers, no spaces.");
  }
  const profile = cleanProfile((data.profile ?? {}) as Record<string, unknown>);
  const priv = cleanPrivate((data.private ?? {}) as Record<string, unknown>);
  if (data.verified !== true) {
    throw new HttpsError("failed-precondition", "Only verified profiles can be added.");
  }

  const taken = await db.collection("users").where("username", "==", username).limit(1).get();
  if (!taken.empty) throw new HttpsError("already-exists", "This username is taken.");

  const password = tempPassword();
  let authUser;
  try {
    authUser = await auth.createUser({ email: usernameToEmail(username), password, displayName: profile.name });
  } catch (e: unknown) {
    const code = (e as { code?: string }).code;
    if (code === "auth/email-already-exists") throw new HttpsError("already-exists", "This username is taken.");
    throw e;
  }

  const profileRef = db.collection("profiles").doc();
  const counterRef = db.doc("counters/profiles");
  const now = FieldValue.serverTimestamp();
  let code = "";
  try {
    await db.runTransaction(async (tx) => {
      const counter = await tx.get(counterRef);
      const next = (counter.exists ? (counter.get("next") as number) : 1001);
      code = `${profile.gender === "male" ? "G" : "B"}${next}`;
      tx.set(counterRef, { next: next + 1 });
      tx.set(profileRef, {
        ...profile,
        code,
        status: "active",
        ownerUid: authUser.uid,
        createdAt: now,
        updatedAt: now,
        verifiedAt: now,
        verifiedBy: adminUid,
      });
      tx.set(db.doc(`private/${profileRef.id}`), { ...priv, username, uid: authUser.uid, createdAt: now });
      tx.set(db.doc(`users/${authUser.uid}`), {
        username,
        profileId: profileRef.id,
        active: true,
        mustChangePassword: true,
        termsAcceptedAt: null,
        blockedProfileIds: [],
        createdAt: now,
      });
    });
  } catch (e) {
    await auth.deleteUser(authUser.uid).catch(() => undefined);
    throw e;
  }
  return { uid: authUser.uid, profileId: profileRef.id, code, username, password };
});

/** The Rishta Coordinator resets a forgotten password. Returns a new first password. */
export const resetPassword = onCall(async (req) => {
  await requireAdmin(req);
  const profileId = str(req.data?.profileId, "profileId", { required: true, max: 64 });
  const priv = await db.doc(`private/${profileId}`).get();
  if (!priv.exists) throw new HttpsError("not-found", "Profile not found.");
  const uid = priv.get("uid") as string;
  const password = tempPassword();
  await auth.updateUser(uid, { password });
  await auth.revokeRefreshTokens(uid);
  await db.doc(`users/${uid}`).update({ mustChangePassword: true });
  return { username: priv.get("username"), password };
});

/**
 * The Rishta Coordinator changes a profile's status.
 * active: listed. engaged / on_hold: hidden, login still works.
 * married / removed (scammer): hidden and the login is switched off.
 */
export const setProfileStatus = onCall(async (req) => {
  const adminUid = await requireAdmin(req);
  const profileId = str(req.data?.profileId, "profileId", { required: true, max: 64 });
  const status: ProfileStatus = oneOf(req.data?.status, "status", PROFILE_STATUSES);
  const note = str(req.data?.note, "note", { max: 300 });
  const ref = db.doc(`profiles/${profileId}`);
  const snap = await ref.get();
  if (!snap.exists) throw new HttpsError("not-found", "Profile not found.");
  const uid = snap.get("ownerUid") as string;
  const loginOn = status !== "married" && status !== "removed";

  await auth.updateUser(uid, { disabled: !loginOn });
  if (!loginOn) await auth.revokeRefreshTokens(uid);
  const batch = db.batch();
  batch.update(ref, { status, updatedAt: FieldValue.serverTimestamp() });
  batch.update(db.doc(`users/${uid}`), { active: loginOn });
  batch.set(db.collection("statusLog").doc(), {
    profileId,
    status,
    note,
    by: adminUid,
    at: FieldValue.serverTimestamp(),
  });
  await batch.commit();
  return { ok: true };
});

/** The Rishta Coordinator deletes a profile and its login for good. */
export const deleteMember = onCall(async (req) => {
  await requireAdmin(req);
  const profileId = str(req.data?.profileId, "profileId", { required: true, max: 64 });
  const snap = await db.doc(`profiles/${profileId}`).get();
  if (!snap.exists) throw new HttpsError("not-found", "Profile not found.");
  await purgeMember(snap.get("ownerUid") as string, profileId);
  return { ok: true };
});

// ---------- family functions ----------

/** A family deletes its own account and profile (Play Store rule). */
export const deleteMyAccount = onCall(async (req) => {
  const uid = req.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "Please log in.");
  const user = await db.doc(`users/${uid}`).get();
  await purgeMember(uid, user.exists ? (user.get("profileId") as string) : null);
  return { ok: true };
});

async function purgeMember(uid: string, profileId: string | null) {
  const refs = [db.doc(`users/${uid}`), db.doc(`limits/${uid}`)];
  if (profileId) {
    refs.push(db.doc(`profiles/${profileId}`), db.doc(`private/${profileId}`));
    const [sent, got] = await Promise.all([
      db.collection("interests").where("fromProfileId", "==", profileId).get(),
      db.collection("interests").where("toProfileId", "==", profileId).get(),
    ]);
    for (const d of [...sent.docs, ...got.docs]) refs.push(d.ref);
  }
  const mine = await db.collection("reports").where("reporterUid", "==", uid).get();
  for (const d of mine.docs) refs.push(d.ref);
  for (let i = 0; i < refs.length; i += 400) {
    const batch = db.batch();
    for (const r of refs.slice(i, i + 400)) batch.delete(r);
    await batch.commit();
  }
  await auth.deleteUser(uid).catch((e: { code?: string }) => {
    if (e.code !== "auth/user-not-found") throw e;
  });
}

/**
 * A family sends interest to a profile. At most 5 a day.
 * Interest id is "<from>_<to>", so the same pair can't send twice.
 */
export const sendInterest = onCall(async (req) => {
  const { uid, user } = await requireMember(req);
  const toProfileId = str(req.data?.toProfileId, "toProfileId", { required: true, max: 64 });
  const fromProfileId = user.get("profileId") as string;
  if (toProfileId === fromProfileId) throw new HttpsError("invalid-argument", "This is your own profile.");

  const [from, to, config] = await Promise.all([
    db.doc(`profiles/${fromProfileId}`).get(),
    db.doc(`profiles/${toProfileId}`).get(),
    db.doc("config/app").get(),
  ]);
  if (!from.exists || from.get("status") !== "active") {
    throw new HttpsError("failed-precondition", "your-profile-not-active");
  }
  if (!to.exists || to.get("status") !== "active") throw new HttpsError("not-found", "not-available");
  if (to.get("gender") === from.get("gender")) throw new HttpsError("invalid-argument", "not-available");

  const toUser = await db.doc(`users/${to.get("ownerUid")}`).get();
  const blockedByThem = ((toUser.get("blockedProfileIds") as string[]) ?? []).includes(fromProfileId);
  const blockedByMe = ((user.get("blockedProfileIds") as string[]) ?? []).includes(toProfileId);
  if (blockedByThem || blockedByMe) throw new HttpsError("not-found", "not-available");

  const freeUntil = config.get("freeUntil") as Timestamp | undefined;
  const feeInr = (config.get("connectFeeInr") as number | undefined) ?? 100;
  const feeApplies = freeUntil ? Date.now() > freeUntil.toMillis() : false;

  const id = `${fromProfileId}_${toProfileId}`;
  const reverseId = `${toProfileId}_${fromProfileId}`;
  const ref = db.doc(`interests/${id}`);
  const limitRef = db.doc(`limits/${uid}`);
  const today = istDay();
  let used = 0;

  await db.runTransaction(async (tx) => {
    const [existing, reverse, limit] = await Promise.all([
      tx.get(ref),
      tx.get(db.doc(`interests/${reverseId}`)),
      tx.get(limitRef),
    ]);
    if (existing.exists) throw new HttpsError("already-exists", "already-sent");
    if (reverse.exists && reverse.get("status") === "pending") {
      throw new HttpsError("already-exists", "they-sent-you-one");
    }
    const count = limit.exists && limit.get("day") === today ? (limit.get("count") as number) : 0;
    if (count >= DAILY_INTEREST_LIMIT) throw new HttpsError("resource-exhausted", "daily-limit");
    used = count + 1;
    tx.set(limitRef, { day: today, count: used });
    tx.set(ref, {
      fromProfileId,
      toProfileId,
      fromUid: uid,
      toUid: to.get("ownerUid"),
      fromCode: from.get("code"),
      toCode: to.get("code"),
      status: "pending",
      feeApplies,
      feeInr: feeApplies ? feeInr : 0,
      feePaid: false,
      contactsShared: false,
      createdAt: FieldValue.serverTimestamp(),
      respondedAt: null,
    });
  });
  return { id, feeApplies, feeInr: feeApplies ? feeInr : 0, left: DAILY_INTEREST_LIMIT - used };
});

/** The receiving family accepts or declines. The sender only ever sees "not available" for a decline. */
export const respondInterest = onCall(async (req) => {
  const { uid } = await requireMember(req);
  const id = str(req.data?.id, "id", { required: true, max: 140 });
  const accept = req.data?.accept === true;
  const ref = db.doc(`interests/${id}`);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get("toUid") !== uid) throw new HttpsError("not-found", "not-found");
    if (snap.get("status") !== "pending") throw new HttpsError("failed-precondition", "already-answered");
    tx.update(ref, {
      status: accept ? "accepted" : "declined",
      respondedAt: FieldValue.serverTimestamp(),
    });
  });
  return { ok: true };
});

/** The sender takes back an interest that is still waiting. */
export const cancelInterest = onCall(async (req) => {
  const { uid } = await requireMember(req);
  const id = str(req.data?.id, "id", { required: true, max: 140 });
  const ref = db.doc(`interests/${id}`);
  await db.runTransaction(async (tx) => {
    const snap = await tx.get(ref);
    if (!snap.exists || snap.get("fromUid") !== uid) throw new HttpsError("not-found", "not-found");
    if (snap.get("status") !== "pending") throw new HttpsError("failed-precondition", "already-answered");
    tx.delete(ref);
  });
  return { ok: true };
});
