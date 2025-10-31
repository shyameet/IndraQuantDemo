const axios = require('axios');

// Common CrossTrade local API ports
const PORTS_TO_TEST = [8080, 9000, 3000, 5000, 8888, 9999];

// Test payload
const testPayload = `key=8LTZCcoHZR-pjmHL21y2gbyaUCrQ4GJvXuVkwQoxGZQ;
command=PLACE;
account=sim101;
instrument=MNQ;
action=BUY;
qty=1;
order_type=MARKET;
tif=DAY;`;

async function testPort(port) {
  const endpoints = [
    `/api/order`,
    `/order`,
    `/api/v1/order`,
    `/v1/order`,
    `/trade`,
    `/api/trade`,
  ];

  for (const endpoint of endpoints) {
    const url = `http://localhost:${port}${endpoint}`;
    try {
      console.log(`Testing: ${url}`);
      const response = await axios.post(url, testPayload, {
        headers: { 'Content-Type': 'text/plain' },
        timeout: 2000,
      });
      console.log(`✅ SUCCESS! Port ${port}, Endpoint: ${endpoint}`);
      console.log(`   Status: ${response.status}`);
      console.log(`   Response:`, response.data);
      return { port, endpoint, success: true };
    } catch (error) {
      if (error.code === 'ECONNREFUSED') {
        // Port not listening, skip silently
      } else if (error.response) {
        console.log(`⚠️  Port ${port}${endpoint} responded with: ${error.response.status}`);
        console.log(`   Response:`, error.response.data);
      }
    }
  }
  return null;
}

async function findCrossTradeEndpoint() {
  console.log('🔍 Searching for CrossTrade local API endpoint...\n');
  
  for (const port of PORTS_TO_TEST) {
    const result = await testPort(port);
    if (result) {
      console.log('\n✅ Found working endpoint!');
      console.log(`   URL: http://localhost:${result.port}${result.endpoint}`);
      console.log('\nUpdate backend/server.js with:');
      console.log(`   const CROSSTRADE_LOCAL_API = 'http://localhost:${result.port}${result.endpoint}';`);
      return;
    }
  }
  
  console.log('\n❌ No CrossTrade local API found on common ports.');
  console.log('   Make sure CrossTrade add-on is running in NinjaTrader.');
  console.log('   Check CrossTrade documentation for the correct port.');
}

findCrossTradeEndpoint();
