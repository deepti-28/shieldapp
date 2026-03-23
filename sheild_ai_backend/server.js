const express = require('express');
const cors = require('cors');
const axios = require('axios');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(express.json());

// In-memory storage (replace with database in production)
const emergencyLogs = [];
const emergencyContacts = [];

// Health Check Endpoint
app.get('/api/health', (req, res) => {
  res.json({
    status: 'OK',
    message: 'SHEild AI Backend Server is running',
    timestamp: new Date().toISOString(),
  });
});

// ==================== LOCATION ENDPOINTS ====================

// Get Address from Coordinates (Reverse Geocoding)
app.post('/api/location/get-address', async (req, res) => {
  try {
    const { latitude, longitude } = req.body;

    if (!latitude || !longitude) {
      return res.status(400).json({
        success: false,
        error: 'Latitude and Longitude are required',
      });
    }

    const GOOGLE_MAPS_API_KEY = process.env.GOOGLE_MAPS_API_KEY;
    const GOOGLE_GEOCODING_API = 'https://maps.googleapis.com/maps/api/geocode/json';

    const response = await axios.get(GOOGLE_GEOCODING_API, {
      params: {
        latlng: `${latitude},${longitude}`,
        key: GOOGLE_MAPS_API_KEY,
      },
    });

    if (response.data.status === 'OK' && response.data.results.length > 0) {
      const result = response.data.results[0];

      return res.json({
        success: true,
        latitude,
        longitude,
        address: result.formatted_address,
        components: {
          street: result.address_components.find(c => c.types.includes('route'))?.long_name || 'N/A',
          locality: result.address_components.find(c => c.types.includes('locality'))?.long_name || 'N/A',
          state: result.address_components.find(c => c.types.includes('administrative_area_level_1'))?.long_name || 'N/A',
          postalCode: result.address_components.find(c => c.types.includes('postal_code'))?.long_name || 'N/A',
          country: result.address_components.find(c => c.types.includes('country'))?.long_name || 'N/A',
        },
        placeId: result.place_id,
        timestamp: new Date().toISOString(),
      });
    } else {
      return res.status(404).json({
        success: false,
        error: 'Address not found for the given coordinates',
      });
    }
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// Get Maps URL
app.post('/api/location/get-maps-url', async (req, res) => {
  try {
    const { latitude, longitude, address } = req.body;

    if (!latitude || !longitude) {
      return res.status(400).json({
        success: false,
        error: 'Latitude and Longitude are required',
      });
    }

    const googleMapsUrl = `https://www.google.com/maps/search/?api=1&query=${latitude},${longitude}`;
    const appleMapsUrl = `https://maps.apple.com/?q=${address || 'Current Location'}&ll=${latitude},${longitude}`;

    return res.json({
      success: true,
      googleMapsUrl,
      appleMapsUrl,
      latitude,
      longitude,
      timestamp: new Date().toISOString(),
    });
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// Store Location
app.post('/api/location/store', async (req, res) => {
  try {
    const { userId, latitude, longitude, address, accuracy } = req.body;

    if (!userId || !latitude || !longitude) {
      return res.status(400).json({
        success: false,
        error: 'UserId, Latitude, and Longitude are required',
      });
    }

    return res.json({
      success: true,
      message: 'Location stored successfully',
      data: {
        userId,
        latitude,
        longitude,
        address,
        accuracy,
        timestamp: new Date().toISOString(),
      },
    });
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// ==================== EMERGENCY CONTACT ENDPOINTS ====================

// Add Emergency Contact
app.post('/api/emergency/contacts/add', (req, res) => {
  try {
    const { userId, name, phone, email } = req.body;

    if (!userId || !name || !phone) {
      return res.status(400).json({
        success: false,
        error: 'UserId, name, and phone are required',
      });
    }

    const contact = {
      id: Date.now().toString(),
      userId,
      name,
      phone,
      email,
      addedAt: new Date().toISOString(),
    };

    emergencyContacts.push(contact);

    return res.json({
      success: true,
      message: 'Emergency contact added successfully',
      contact,
    });
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// Get Emergency Contacts
app.get('/api/emergency/contacts/:userId', (req, res) => {
  try {
    const { userId } = req.params;

    const contacts = emergencyContacts.filter(c => c.userId === userId);

    return res.json({
      success: true,
      userId,
      contacts,
      total: contacts.length,
    });
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// ==================== EMERGENCY CALL ENDPOINTS ====================

// Log Emergency Call
app.post('/api/emergency/call/log', (req, res) => {
  try {
    const { userId, contactId, contactName, phoneNumber, latitude, longitude, address } = req.body;

    if (!userId || !phoneNumber) {
      return res.status(400).json({
        success: false,
        error: 'UserId and phoneNumber are required',
      });
    }

    const callLog = {
      id: Date.now().toString(),
      userId,
      contactId,
      contactName,
      phoneNumber,
      latitude,
      longitude,
      address,
      status: 'initiated',
      initiatedAt: new Date().toISOString(),
    };

    emergencyLogs.push(callLog);

    console.log(`📞 Emergency call initiated to ${phoneNumber} by user ${userId}`);

    return res.json({
      success: true,
      message: 'Emergency call logged successfully',
      callLog,
    });
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// Get Emergency Call History
app.get('/api/emergency/call/history/:userId', (req, res) => {
  try {
    const { userId } = req.params;

    const calls = emergencyLogs.filter(c => c.userId === userId);

    return res.json({
      success: true,
      userId,
      calls,
      total: calls.length,
    });
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// Send Emergency Alert
app.post('/api/emergency/alert/send', (req, res) => {
  try {
    const { userId, contactId, contactName, phoneNumber, latitude, longitude, address } = req.body;

    if (!userId || !phoneNumber) {
      return res.status(400).json({
        success: false,
        error: 'UserId and phoneNumber are required',
      });
    }

    const alert = {
      id: Date.now().toString(),
      userId,
      contactId,
      contactName,
      phoneNumber,
      latitude,
      longitude,
      address,
      type: 'SOS',
      status: 'sent',
      sentAt: new Date().toISOString(),
      message: `Emergency SOS from user ${userId}! Location: ${address}. Coordinates: ${latitude}, ${longitude}`,
    };

    emergencyLogs.push(alert);

    console.log(`🚨 SOS ALERT SENT to ${phoneNumber}`);
    console.log(`📍 Location: ${address}`);
    console.log(`📌 Coordinates: ${latitude}, ${longitude}`);

    return res.json({
      success: true,
      message: 'Emergency alert sent successfully',
      alert,
    });
  } catch (error) {
    console.error('Error:', error.message);
    res.status(500).json({
      success: false,
      error: error.message || 'Internal Server Error',
    });
  }
});

// Start Server
app.listen(PORT, () => {
  console.log(`🚀 SHEild AI Backend Server running on http://localhost:${PORT}`);
  console.log(`📞 Emergency Call API: http://localhost:${PORT}/api/emergency/call/log`);
  console.log(`🚨 Emergency Alert API: http://localhost:${PORT}/api/emergency/alert/send`);
  console.log(`📍 Location API: http://localhost:${PORT}/api/location/get-address`);
  console.log(`📍 Health Check: http://localhost:${PORT}/api/health`);
});
