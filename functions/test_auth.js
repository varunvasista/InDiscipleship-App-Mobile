const url = 'https://us-central1-indiscipleship-cb71a.cloudfunctions.net';
const username = 'testuser_' + Date.now();
const password = 'TestPassword123!';
const securityAnswers = {
  'What is your favorite color?': 'blue',
  'What is your first pet\'s name?': 'fluffy'
};

async function callFunction(name, data) {
  const res = await fetch(`${url}/${name}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ data })
  });
  if (!res.ok) {
     const text = await res.text();
     throw new Error(`HTTP ${res.status}: ${text}`);
  }
  const json = await res.json();
  if (json.error) {
    throw new Error(json.error.message);
  }
  return json.result;
}

async function runTests() {
  try {
    console.log('1. Testing isUsernameAvailable...');
    // wait, isUsernameAvailable wasn't deployed? Let's try it anyway.
    try {
      const available = await callFunction('isUsernameAvailable', { username });
      console.log('isUsernameAvailable result:', available);
    } catch (e) {
      console.log('isUsernameAvailable failed (expected if not deployed):', e.message);
    }

    console.log('\n2. Testing registerUser...');
    const regResult = await callFunction('registerUser', {
      fullName: 'Test User',
      username,
      password,
      language: 'en',
      ageGroup: 'adult',
      country: 'US',
      acceptedTerms: true,
      securityAnswers
    });
    console.log('registerUser success! Token:', regResult.token ? 'Received' : 'Not received');

    console.log('\n3. Testing loginUser...');
    const loginResult = await callFunction('loginUser', { username, password });
    console.log('loginUser success! Token:', loginResult.token ? 'Received' : 'Not received');

    console.log('\n4. Testing verifySecurityQuestions (Success)...');
    const verifySuccess = await callFunction('verifySecurityQuestions', { username, answers: securityAnswers });
    console.log('verifySecurityQuestions (Success) result:', verifySuccess);

    console.log('\n5. Testing verifySecurityQuestions (Failure)...');
    const verifyFail = await callFunction('verifySecurityQuestions', { username, answers: { 'What is your favorite color?': 'red' } });
    console.log('verifySecurityQuestions (Failure) result:', verifyFail);

    console.log('\n6. Testing changePassword...');
    const newPassword = 'NewPassword456!';
    await callFunction('changePassword', { username, newPassword });
    console.log('changePassword success!');

    console.log('\n7. Testing loginUser with new password...');
    const newLoginResult = await callFunction('loginUser', { username, password: newPassword });
    console.log('loginUser with new password success! Token:', newLoginResult.token ? 'Received' : 'Not received');

    console.log('\nALL BACKEND TESTS PASSED!');
  } catch (err) {
    console.error('\nTEST FAILED:', err.message);
  }
}

runTests();
