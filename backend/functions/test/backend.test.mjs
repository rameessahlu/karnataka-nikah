// End-to-end checks of the Cloud Functions and firestore.rules against the
// Firebase emulators. Run with: npm test (inside backend/functions).
import { test, before } from "node:test";
import assert from "node:assert/strict";
import { initializeApp as adminInit } from "firebase-admin/app";
import { getAuth as adminAuth } from "firebase-admin/auth";
import { getFirestore as adminDb, Timestamp } from "firebase-admin/firestore";
import { initializeApp, deleteApp } from "firebase/app";
import { getAuth, connectAuthEmulator, signInWithEmailAndPassword, signOut } from "firebase/auth";
import {
  getFirestore, connectFirestoreEmulator, doc, getDoc, getDocs, collection, query, where,
  updateDoc, addDoc, serverTimestamp, setDoc,
} from "firebase/firestore";
import { getFunctions, connectFunctionsEmulator, httpsCallable } from "firebase/functions";

const PROJECT = "demo-nikah";
const DOMAIN = "members.nikah.invalid";
adminInit({ projectId: PROJECT });
const aDb = adminDb();
const aAuth = adminAuth();

let n = 0;
function client() {
  const app = initializeApp({ projectId: PROJECT, apiKey: "fake-key", appId: "1:1:web:1" }, `c${n++}`);
  const auth = getAuth(app);
  connectAuthEmulator(auth, "http://127.0.0.1:9099", { disableWarnings: true });
  const db = getFirestore(app);
  connectFirestoreEmulator(db, "127.0.0.1", 8080);
  const fns = getFunctions(app, "asia-south1");
  connectFunctionsEmulator(fns, "127.0.0.1", 5001);
  const call = (name, data) => httpsCallable(fns, name)(data).then((r) => r.data);
  return { app, auth, db, call };
}

async function login(c, username, password) {
  await signInWithEmailAndPassword(c.auth, `${username}@${DOMAIN}`, password);
}

function dobForAge(age) {
  const d = new Date();
  d.setUTCFullYear(d.getUTCFullYear() - age);
  d.setUTCDate(d.getUTCDate() - 3);
  return d.toISOString().slice(0, 10);
}

const coordinator = client();
const members = {};

async function addMember(username, gender, age, extra = {}) {
  const res = await coordinator.call("createMember", {
    username,
    verified: true,
    profile: { name: username, gender, dob: dobForAge(age), city: "Shivamogga", education: "B.Com", ...extra },
    private: { phone: "+919900000000", guardianName: "Father" },
  });
  members[username] = res;
  return res;
}

before(async () => {
  const u = await aAuth.createUser({ email: `coordinator@${DOMAIN}`, password: "coordinator-pass-1" });
  await aDb.doc(`admins/${u.uid}`).set({ name: "Rishta Coordinator" });
  await aDb.doc("config/app").set({ freeUntil: Timestamp.fromMillis(Date.now() + 86400000 * 180), connectFeeInr: 100 });
  await login(coordinator, "coordinator", "coordinator-pass-1");
});

test("coordinator adds verified profiles and gets a first password", async () => {
  const a = await addMember("ayesha01", "female", 22);
  assert.match(a.password, /^[a-z]{4}[2-9]{4}$/);
  assert.match(a.code, /^B\d{4}$/);
  const b = await addMember("imran01", "male", 27);
  assert.match(b.code, /^G\d{4}$/);
  await addMember("zubair01", "male", 30);
  await addMember("farhan01", "male", 25);
  for (let i = 0; i < 6; i++) await addMember(`girl${i}x`, "female", 21);
});

test("too young or unverified profiles are refused", async () => {
  await assert.rejects(addMember("young01", "male", 20), /at least 21/);
  await assert.rejects(addMember("young02", "female", 17), /at least 18/);
  await assert.rejects(
    coordinator.call("createMember", { username: "nover01", profile: { name: "x", gender: "male", dob: dobForAge(30), city: "x" }, private: { phone: "1" } }),
    /verified/,
  );
  await assert.rejects(addMember("ayesha01", "female", 22), /taken/);
});

test("a family cannot create logins", async () => {
  const c = client();
  await login(c, "imran01", members.imran01.password);
  await assert.rejects(c.call("createMember", { username: "hacker1" }), /Rishta Coordinator/);
  await deleteApp(c.app);
});

test("families see active profiles but never private details", async () => {
  const c = client();
  await login(c, "imran01", members.imran01.password);
  const me = await getDoc(doc(c.db, "users", c.auth.currentUser.uid));
  assert.equal(me.get("mustChangePassword"), true);
  const list = await getDocs(query(collection(c.db, "profiles"), where("status", "==", "active"), where("gender", "==", "female")));
  assert.ok(list.size >= 1);
  assert.equal(list.docs[0].get("phone"), undefined);
  await assert.rejects(getDoc(doc(c.db, "private", members.ayesha01.profileId)));
  await assert.rejects(getDocs(collection(c.db, "profiles")));
  // cannot edit profiles or switch own login back on
  await assert.rejects(updateDoc(doc(c.db, "profiles", members.ayesha01.profileId), { city: "X" }));
  await assert.rejects(updateDoc(doc(c.db, "users", c.auth.currentUser.uid), { username: "someoneelse" }));
  await assert.rejects(updateDoc(doc(c.db, "users", c.auth.currentUser.uid), { mustChangePassword: true, profileId: "x" }));
  await updateDoc(doc(c.db, "users", c.auth.currentUser.uid), { mustChangePassword: false, termsAcceptedAt: serverTimestamp() });
  await deleteApp(c.app);
});

test("on-hold profiles are hidden from others", async () => {
  await coordinator.call("setProfileStatus", { profileId: members.zubair01.profileId, status: "on_hold" });
  const c = client();
  await login(c, "ayesha01", members.ayesha01.password);
  await assert.rejects(getDoc(doc(c.db, "profiles", members.zubair01.profileId)));
  await assert.rejects(c.call("sendInterest", { toProfileId: members.zubair01.profileId }), /not-available/);
  await coordinator.call("setProfileStatus", { profileId: members.zubair01.profileId, status: "active" });
  const p = await getDoc(doc(c.db, "profiles", members.zubair01.profileId));
  assert.equal(p.get("status"), "active");
  await deleteApp(c.app);
});

test("interests: send, no repeats, same gender refused, accept and decline", async () => {
  const imran = client();
  await login(imran, "imran01", members.imran01.password);
  const r = await imran.call("sendInterest", { toProfileId: members.ayesha01.profileId });
  assert.equal(r.feeApplies, false);
  assert.equal(r.left, 4);
  await assert.rejects(imran.call("sendInterest", { toProfileId: members.ayesha01.profileId }), /already-sent/);
  await assert.rejects(imran.call("sendInterest", { toProfileId: members.zubair01.profileId }), /not-available/);

  const ayesha = client();
  await login(ayesha, "ayesha01", members.ayesha01.password);
  // she can't send back while his is waiting
  await assert.rejects(ayesha.call("sendInterest", { toProfileId: members.imran01.profileId }), /they-sent-you-one/);
  const got = await getDocs(query(collection(ayesha.db, "interests"), where("toUid", "==", ayesha.auth.currentUser.uid)));
  assert.equal(got.size, 1);
  // the sender can't accept his own
  await assert.rejects(imran.call("respondInterest", { id: r.id, accept: true }));
  // a family can't mark a fee as paid
  await assert.rejects(updateDoc(doc(ayesha.db, "interests", r.id), { feePaid: true }));
  await ayesha.call("respondInterest", { id: r.id, accept: true });
  await assert.rejects(ayesha.call("respondInterest", { id: r.id, accept: false }), /already-answered/);
  // the coordinator marks contacts shared
  await updateDoc(doc(coordinator.db, "interests", r.id), { contactsShared: true, feePaid: false });
  // a family can't read someone else's interests
  const farhan = client();
  await login(farhan, "farhan01", members.farhan01.password);
  await assert.rejects(getDoc(doc(farhan.db, "interests", r.id)));
  for (const c of [imran, ayesha, farhan]) await deleteApp(c.app);
});

test("at most 5 interests a day", async () => {
  const c = client();
  await login(c, "farhan01", members.farhan01.password);
  for (let i = 0; i < 5; i++) await c.call("sendInterest", { toProfileId: members[`girl${i}x`].profileId });
  await assert.rejects(c.call("sendInterest", { toProfileId: members.girl5x.profileId }), /daily-limit/);
  // the sender can take one back while it waits
  await c.call("cancelInterest", { id: `${members.farhan01.profileId}_${members.girl0x.profileId}` });
  await deleteApp(c.app);
});

test("blocked families cannot send interest", async () => {
  const g = client();
  await login(g, "girl5x", members.girl5x.password);
  await updateDoc(doc(g.db, "users", g.auth.currentUser.uid), { blockedProfileIds: [members.zubair01.profileId] });
  const z = client();
  await login(z, "zubair01", members.zubair01.password);
  await assert.rejects(z.call("sendInterest", { toProfileId: members.girl5x.profileId }), /not-available/);
  for (const c of [g, z]) await deleteApp(c.app);
});

test("fee applies after the free period", async () => {
  await updateDoc(doc(coordinator.db, "config", "app"), { freeUntil: new Date(Date.now() - 1000) });
  const c = client();
  await login(c, "zubair01", members.zubair01.password);
  const r = await c.call("sendInterest", { toProfileId: members.girl1x.profileId });
  assert.equal(r.feeApplies, true);
  assert.equal(r.feeInr, 100);
  await deleteApp(c.app);
});

test("reports go to the coordinator only", async () => {
  const c = client();
  await login(c, "imran01", members.imran01.password);
  const ref = await addDoc(collection(c.db, "reports"), {
    reporterUid: c.auth.currentUser.uid, profileId: members.girl2x.profileId,
    reason: "money", details: "asked for money", status: "open", createdAt: serverTimestamp(),
  });
  await assert.rejects(getDoc(ref));
  await assert.rejects(addDoc(collection(c.db, "reports"), {
    reporterUid: "someone-else", profileId: "x", reason: "money", details: "", status: "open", createdAt: serverTimestamp(),
  }));
  const seen = await getDoc(doc(coordinator.db, "reports", ref.id));
  assert.equal(seen.get("reason"), "money");
  await deleteApp(c.app);
});

test("password reset gives a new first password", async () => {
  const r = await coordinator.call("resetPassword", { profileId: members.farhan01.profileId });
  const c = client();
  await assert.rejects(login(c, "farhan01", members.farhan01.password));
  await login(c, "farhan01", r.password);
  const me = await getDoc(doc(c.db, "users", c.auth.currentUser.uid));
  assert.equal(me.get("mustChangePassword"), true);
  members.farhan01.password = r.password;
  await deleteApp(c.app);
});

test("married profiles are hidden and the login is switched off", async () => {
  await coordinator.call("setProfileStatus", { profileId: members.zubair01.profileId, status: "married" });
  const c = client();
  await assert.rejects(login(c, "zubair01", members.zubair01.password), /disabled/);
  await deleteApp(c.app);
  // and it is not deleted
  const p = await aDb.doc(`profiles/${members.zubair01.profileId}`).get();
  assert.equal(p.get("status"), "married");
});

test("a family can delete its own account", async () => {
  const c = client();
  await login(c, "imran01", members.imran01.password);
  await c.call("deleteMyAccount", {});
  await signOut(c.auth);
  const p = await aDb.doc(`profiles/${members.imran01.profileId}`).get();
  assert.equal(p.exists, false);
  const priv = await aDb.doc(`private/${members.imran01.profileId}`).get();
  assert.equal(priv.exists, false);
  const sent = await aDb.collection("interests").where("fromProfileId", "==", members.imran01.profileId).get();
  assert.equal(sent.size, 0);
  await assert.rejects(login(c, "imran01", members.imran01.password));
  await deleteApp(c.app);
});
