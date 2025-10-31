const express = require('express');
const cors = require('cors');
const axios = require('axios');

const app = express();
const PORT = 3000;

// CrossTrade endpoint - use local API when add-on is running
const USE_LOCAL_API = false; // Using cloud webhook - local API not available
const CROSSTRADE_LOCAL_API = 'http://localhost:9000/order'; // Try port 9000 first
const CROSSTRADE_WEBHOOK_URL = 'https://app.crosstrade.io/v1/send/xmWeGY7b/n3nBaESwVyBKl2SN_qsjdg';

// Select endpoint based on mode
const CROSSTRADE_ENDPOINT = USE_LOCAL_API ? CROSSTRADE_LOCAL_API : CROSSTRADE_WEBHOOK_URL;

// Enable CORS for all origins (Flutter web app)
app.use(cors());

// Parse text/plain body
app.use(express.text({ type: 'text/plain' }));

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ 
    status: 'ok', 
    message: 'CrossTrade relay server is running',
    timestamp: new Date().toISOString()
  });
});

// Relay endpoint for sending orders to CrossTrade
app.post('/send-order', async (req, res) => {
  console.log('\n=== RELAY: Received order from Flutter app ===');
  console.log('Timestamp:', new Date().toISOString());
  console.log('Payload:', req.body);
  
  try {
    // Forward the request to CrossTrade
    console.log('📤 Forwarding to CrossTrade...');
    console.log('Mode:', USE_LOCAL_API ? 'LOCAL API' : 'CLOUD WEBHOOK');
    console.log('URL:', CROSSTRADE_ENDPOINT);
    
    const response = await axios.post(
      CROSSTRADE_ENDPOINT,
      req.body,
      {
        headers: {
          'Content-Type': 'text/plain',
        },
        timeout: 10000, // 10 second timeout
      }
    );

    console.log('📥 Response from CrossTrade:');
    console.log('Status:', response.status);
    console.log('Data:', response.data);
    console.log('✅ Order forwarded successfully!\n');

    // Send CrossTrade response back to Flutter app
    res.status(response.status).json({
      success: true,
      statusCode: response.status,
      data: response.data,
      message: 'Order forwarded to CrossTrade successfully'
    });

  } catch (error) {
    console.error('❌ Error forwarding to CrossTrade:');
    console.error('Error:', error.message);
    
    if (error.response) {
      // CrossTrade responded with an error
      console.error('Response status:', error.response.status);
      console.error('Response data:', error.response.data);
      
      res.status(error.response.status).json({
        success: false,
        statusCode: error.response.status,
        error: error.response.data,
        message: 'CrossTrade returned an error'
      });
    } else if (error.request) {
      // Request was made but no response received
      console.error('No response received from CrossTrade');
      
      res.status(503).json({
        success: false,
        statusCode: 503,
        error: 'No response from CrossTrade',
        message: 'Could not reach CrossTrade webhook'
      });
    } else {
      // Error setting up the request
      console.error('Request setup error:', error.message);
      
      res.status(500).json({
        success: false,
        statusCode: 500,
        error: error.message,
        message: 'Internal server error'
      });
    }
    console.log('');
  }
});

// Start server
app.listen(PORT, () => {
  console.log('\n🚀 CrossTrade Relay Server Started!');
  console.log('================================');
  console.log(`Port: ${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/health`);
  console.log(`Order endpoint: http://localhost:${PORT}/send-order`);
  console.log(`Mode: ${USE_LOCAL_API ? 'LOCAL API' : 'CLOUD WEBHOOK'}`);
  console.log(`CrossTrade endpoint: ${CROSSTRADE_ENDPOINT}`);
  console.log('================================');
  console.log('Waiting for orders from Flutter app...\n');
});

// Graceful shutdown
process.on('SIGINT', () => {
  console.log('\n\n🛑 Shutting down relay server...');
  process.exit(0);
});
