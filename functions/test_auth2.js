const fetch = require('node-fetch');

async function test() {
  const url = 'https://us-central1-indiscipleship-cb71a.cloudfunctions.net/loginUser';
  console.log('Sending request to', url);
  try {
    const res = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json'
      },
      body: JSON.stringify({
        data: {
          username: 'harshi',
          password: '1234567'
        }
      })
    });
    console.log('Status:', res.status, res.statusText);
    const text = await res.text();
    console.log('Response:', text);
  } catch (e) {
    console.error('Fetch error:', e);
  }
}
test();
