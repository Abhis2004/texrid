importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-app.js");
importScripts("https://www.gstatic.com/firebasejs/8.10.0/firebase-messaging.js");

firebase.initializeApp({
    apiKey: "AIzaSyCG-z5I1yub9JcCg18zL1NzeNYknUh_T_Y",
    authDomain: "texrid.firebaseapp.com",
    projectId: "texrid",
    storageBucket: "texrid.appspot.com",
    messagingSenderId: "156463859886",
    appId: "1:156463859886:web:5448d1ffb57d3a8098c53f",
    measurementId: "G-XZSR40K0NM"
});

const messaging = firebase.messaging();

// Optional:
messaging.onBackgroundMessage((message) => {
  console.log("onBackgroundMessage", message);
});