const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

/**
 * Cloud Function untuk mengirim push notification saat aktivitas dibuat
 * Trigger: Firestore create event pada collection aktivitas_riwayat
 */
exports.sendAktivitasNotification = functions.firestore
  .document("aktivitas_riwayat/{docId}")
  .onCreate(async (snap, context) => {
    const aktivitas = snap.data();
    const docId = context.params.docId;

    try {
      // Get sender info
      const senderDoc = await admin
        .firestore()
        .collection("users")
        .doc(aktivitas.createdBy)
        .get();

      const senderName = senderDoc.data()?.nama || "Unknown";
      const senderRole = senderDoc.data()?.role || "warga";

      let targetUsers = [];
      let notificationTitle = "Aktivitas Baru";
      let notificationBody = aktivitas.deskripsi;
      let priority = "high";

      // Determine target users based on activity type
      if (aktivitas.tipe === "Pengumuman") {
        // Broadcast ke semua user
        const usersSnapshot = await admin
          .firestore()
          .collection("users")
          .get();
        targetUsers = usersSnapshot.docs
          .filter((doc) => doc.id !== aktivitas.createdBy)
          .map((doc) => ({
            id: doc.id,
            token: doc.data().fcmToken,
          }));
        notificationTitle = "Pengumuman Baru";
        priority = "high";
      } else if (
        aktivitas.tipe === "Rapat" ||
        aktivitas.tipe === "Aktivitas RW"
      ) {
        // Send ke RT/RW/Admin
        const rtRwSnapshot = await admin
          .firestore()
          .collection("users")
          .where("role", "in", ["rt", "rw", "admin"])
          .get();
        targetUsers = rtRwSnapshot.docs
          .filter((doc) => doc.id !== aktivitas.createdBy)
          .map((doc) => ({
            id: doc.id,
            token: doc.data().fcmToken,
          }));
        notificationTitle = "Aktivitas " + aktivitas.tipe;
      } else if (aktivitas.tipe === "Aktivitas RT") {
        // Send ke semua warga untuk awareness
        const usersSnapshot = await admin
          .firestore()
          .collection("users")
          .where("role", "==", "warga")
          .get();
        targetUsers = usersSnapshot.docs
          .filter((doc) => doc.id !== aktivitas.createdBy)
          .map((doc) => ({
            id: doc.id,
            token: doc.data().fcmToken,
          }));
        notificationTitle = "Aktivitas RT Baru";
      }

      // Filter out users tanpa FCM token
      const validTargets = targetUsers.filter((user) => user.token);

      if (validTargets.length === 0) {
        console.log("No valid FCM tokens found for activity: " + docId);
        return null;
      }

      // Prepare message
      const message = {
        notification: {
          title: notificationTitle,
          body: notificationBody,
        },
        data: {
          aktivitasId: docId,
          type: aktivitas.tipe,
          senderName: senderName,
          senderRole: senderRole,
        },
      };

      // Send to each user
      const promises = validTargets.map((user) =>
        admin
          .messaging()
          .sendToDevice(user.token, message)
          .catch((error) => {
            console.error(`Failed to send to user ${user.id}:`, error);
            // Optionally remove invalid token
            if (error.code === "messaging/invalid-registration-token") {
              admin
                .firestore()
                .collection("users")
                .doc(user.id)
                .update({ fcmToken: admin.firestore.FieldValue.delete() });
            }
          })
      );

      await Promise.all(promises);
      console.log(
        `Notifications sent successfully for activity: ${docId} to ${validTargets.length} users`
      );

      return null;
    } catch (error) {
      console.error("Error sending notifications for activity: " + docId, error);
      return null; // Don't throw to avoid repeated function invocation
    }
  });

/**
 * Cloud Function untuk mengirim notifikasi saat aktivitas di-update
 */
exports.sendAktivitasUpdateNotification = functions.firestore
  .document("aktivitas_riwayat/{docId}")
  .onUpdate(async (change, context) => {
    const newAktivitas = change.after.data();
    const oldAktivitas = change.before.data();
    const docId = context.params.docId;

    // Only send notification jika ada significant changes
    if (newAktivitas.deskripsi === oldAktivitas.deskripsi) {
      return null;
    }

    try {
      const updaterDoc = await admin
        .firestore()
        .collection("users")
        .doc(newAktivitas.updatedBy)
        .get();

      const updaterName = updaterDoc.data()?.nama || "Unknown";

      // Get all users
      const usersSnapshot = await admin
        .firestore()
        .collection("users")
        .get();

      const message = {
        notification: {
          title: "Aktivitas Diperbarui",
          body: newAktivitas.deskripsi,
        },
        data: {
          aktivitasId: docId,
          type: "aktivitas_update",
          updaterName: updaterName,
        },
      };

      const validTargets = usersSnapshot.docs
        .filter((doc) => doc.data().fcmToken)
        .map((doc) => doc.data().fcmToken);

      const promises = validTargets.map((token) =>
        admin
          .messaging()
          .sendToDevice(token, message)
          .catch((error) => {
            console.error("Failed to send update notification:", error);
          })
      );

      await Promise.all(promises);
      console.log(
        `Update notifications sent for activity: ${docId} to ${validTargets.length} users`
      );

      return null;
    } catch (error) {
      console.error(
        "Error sending update notifications for activity: " + docId,
        error
      );
      return null;
    }
  });

/**
 * Cloud Function untuk mengirim notifikasi saat keuangan entry dibuat
 */
exports.sendKeuanganNotification = functions.firestore
  .document("keuangan/{docId}")
  .onCreate(async (snap, context) => {
    const keuangan = snap.data();
    const docId = context.params.docId;

    try {
      const senderDoc = await admin
        .firestore()
        .collection("users")
        .doc(keuangan.createdBy)
        .get();

      const senderName = senderDoc.data()?.nama || "Unknown";

      // Send ke bendahara dan admin
      const adminSnapshot = await admin
        .firestore()
        .collection("users")
        .where("role", "in", ["admin", "bendahara", "sekretaris"])
        .get();

      const validTargets = adminSnapshot.docs
        .filter((doc) => doc.data().fcmToken && doc.id !== keuangan.createdBy)
        .map((doc) => doc.data().fcmToken);

      if (validTargets.length === 0) {
        return null;
      }

      const message = {
        notification: {
          title: "Transaksi Keuangan Baru",
          body: `${keuangan.tipe}: Rp ${keuangan.nominal}`,
        },
        data: {
          keuanganId: docId,
          type: "keuangan",
          senderName: senderName,
        },
      };

      const promises = validTargets.map((token) =>
        admin.messaging().sendToDevice(token, message)
      );

      await Promise.all(promises);
      console.log(
        `Keuangan notifications sent for document: ${docId} to ${validTargets.length} users`
      );

      return null;
    } catch (error) {
      console.error("Error sending keuangan notifications:", error);
      return null;
    }
  });

/**
 * Cloud Function untuk mengirim notifikasi saat warga baru didaftarkan
 */
exports.sendWargaBaruNotification = functions.firestore
  .document("warga/{docId}")
  .onCreate(async (snap, context) => {
    const warga = snap.data();
    const docId = context.params.docId;

    try {
      const creatorDoc = await admin
        .firestore()
        .collection("users")
        .doc(warga.createdBy)
        .get();

      const creatorName = creatorDoc.data()?.nama || "Unknown";

      // Send ke RT/RW
      const rtRwSnapshot = await admin
        .firestore()
        .collection("users")
        .where("role", "in", ["rt", "rw", "admin"])
        .get();

      const validTargets = rtRwSnapshot.docs
        .filter((doc) => doc.data().fcmToken)
        .map((doc) => doc.data().fcmToken);

      if (validTargets.length === 0) {
        return null;
      }

      const message = {
        notification: {
          title: "Warga Baru Terdaftar",
          body: `${warga.nama} - No KK: ${warga.no_kk}`,
        },
        data: {
          wargaId: docId,
          type: "warga",
          creatorName: creatorName,
        },
      };

      const promises = validTargets.map((token) =>
        admin.messaging().sendToDevice(token, message)
      );

      await Promise.all(promises);
      console.log(
        `Warga notifications sent for resident: ${docId} to ${validTargets.length} users`
      );

      return null;
    } catch (error) {
      console.error("Error sending warga notifications:", error);
      return null;
    }
  });
