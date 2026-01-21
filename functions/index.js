/**
 * Import function triggers from their respective submodules:
 *
 * const {onCall} = require("firebase-functions/v2/https");
 * const {onDocumentWritten} = require("firebase-functions/v2/firestore");
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

// Create and deploy your first functions
// https://firebase.google.com/docs/functions/get-started

// exports.helloWorld = onRequest((request, response) => {
//   logger.info("Hello logs!", {structuredData: true});
//   response.send("Hello from Firebase!");
// });

const functions = require("firebase-functions");
const nodemailer = require("nodemailer");
const admin = require("firebase-admin");
admin.initializeApp();

// ✅ Configure email details
const transporter = nodemailer.createTransport({
  service: "gmail", // Or use your email service provider
  auth: {
    user: "your-email@gmail.com", // Replace with your email
    pass: "your-email-app-password", // Use App Password if 2FA is on
  },
});

exports.sendPasswordEmail = functions.https.onCall(async (data, context) => {
  const email = data.email;
  const password = data.password;

  const mailOptions = {
    from: "Daan Setu <your-email@gmail.com>",
    to: email,
    subject: "Your Volunteer Account Password",
    text: `Hello, thank you for registering as a volunteer!\n\nYour password is: ${password}\n\nPlease keep it secure.`,
  };

  try {
    await transporter.sendMail(mailOptions);
    return { success: true };
  } catch (error) {
    console.error("Email error:", error);
    throw new functions.https.HttpsError("internal", "Failed to send email");
  }
});