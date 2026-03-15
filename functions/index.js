const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendNewOrderNotification = functions.firestore
    .document("orders/{orderId}")
    .onCreate(async (snap) => {
      const order = snap.data();

      const payload = {
        notification: {
          title: "Новый заказ",
          body: `${order.service} • ${order.price} тг`,
        },
      };

      const usersSnapshot = await admin.firestore().collection("users").get();

      const tokens = [];

      usersSnapshot.forEach((doc) => {
        const data = doc.data();
        if (data.fcmToken) {
          tokens.push(data.fcmToken);
        }
      });

      if (tokens.length === 0) {
        return null;
      }

      return admin.messaging().sendEachForMulticast({
        tokens: tokens,
        notification: payload.notification,
      });
    });