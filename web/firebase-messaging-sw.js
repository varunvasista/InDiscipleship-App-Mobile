importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/10.7.1/firebase-messaging-compat.js');

firebase.initializeApp({
  apiKey: "AIzaSyAGtiJlqYkcIqli3NKA8HLa1s5vYTadulQ",
  authDomain: "indiscipleship-cb71a.firebaseapp.com",
  projectId: "indiscipleship-cb71a",
  storageBucket: "indiscipleship-cb71a.firebasestorage.app",
  messagingSenderId: "987636562974",
  appId: "1:987636562974:web:74cef2b97a2dca6900820f",
  measurementId: "G-6KGWN1CM5B"
});

const messaging = firebase.messaging();