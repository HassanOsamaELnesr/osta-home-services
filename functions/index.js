// Sends a push notification to the customer whenever a booking's status changes.
// Deploy: cd functions && npm install && firebase deploy --only functions
const { onDocumentUpdated } = require('firebase-functions/v2/firestore');
const { initializeApp } = require('firebase-admin/app');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');
const { getMessaging } = require('firebase-admin/messaging');

initializeApp();

const COPY = {
  confirmed: ['Visit confirmed', 'اتأكدت الزيارة', 'accepted your booking', 'قبل الحجز'],
  onTheWay: ['Your osta is on the way', 'الأسطى في الطريق', 'is heading to you now', 'في الطريق ليك دلوقتي'],
  inProgress: ['Work started', 'الشغل بدأ', 'has started the job', 'بدأ الشغل'],
  completed: ['Job done — rate your visit', 'الشغلانة خلصت — قيّم الزيارة', 'finished the job', 'خلّص الشغل'],
};

exports.notifyBookingStatus = onDocumentUpdated('bookings/{bookingId}', async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  if (!before || !after || before.status === after.status) return;
  const copy = COPY[after.status];
  if (!copy) return;

  const db = getFirestore();
  const user = await db.collection('users').doc(after.userId).get();
  const tokens = (user.data() && user.data().fcmTokens) || [];
  if (tokens.length === 0) return;

  const ar = (user.data().locale || 'en') === 'ar';
  const res = await getMessaging().sendEachForMulticast({
    tokens,
    notification: {
      title: ar ? copy[1] : copy[0],
      body: ar ? `${after.proNameAr} ${copy[3]}` : `${after.proName} ${copy[2]}`,
    },
    data: { bookingId: event.params.bookingId, status: after.status },
  });

  // Drop tokens that are no longer valid.
  const stale = res.responses
    .map((r, i) => (!r.success ? tokens[i] : null))
    .filter(Boolean);
  if (stale.length) {
    await user.ref.update({ fcmTokens: FieldValue.arrayRemove(...stale) });
  }
});
