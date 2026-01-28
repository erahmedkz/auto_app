/**
 * Auto Marketplace API - Главный Командный Центр
 * ================================================
 * Операция "НЕЗАВИСИМОСТЬ" - PostgreSQL Backend
 * Security Enhanced Version
 * ================================================
 */

require('dotenv').config();
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const morgan = require('morgan');
const winston = require('winston');
const path = require('path');

const authRoutes = require('./routes/auth');
const carsRoutes = require('./routes/cars');
const favoritesRoutes = require('./routes/favorites');
const chatsRoutes = require('./routes/chats');
const usersRoutes = require('./routes/users');
const uploadRoutes = require('./routes/upload');
const { globalLimiter } = require('./middleware/rateLimiter');

// ============================================
// Logger Configuration
// ============================================
const logger = winston.createLogger({
    level: process.env.LOG_LEVEL || 'info',
    format: winston.format.combine(
        winston.format.timestamp(),
        winston.format.errors({ stack: true }),
        winston.format.json()
    ),
    defaultMeta: { service: 'auto-marketplace-api' },
    transports: [
        new winston.transports.Console({
            format: winston.format.combine(
                winston.format.colorize(),
                winston.format.simple()
            )
        })
    ]
});

// Add file transport in production
if (process.env.NODE_ENV === 'production') {
    logger.add(new winston.transports.File({ filename: 'logs/error.log', level: 'error' }));
    logger.add(new winston.transports.File({ filename: 'logs/combined.log' }));
}

// Export logger
module.exports.logger = logger;

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(helmet());
app.use(cors({
    origin: process.env.CORS_ORIGIN || '*',
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'],
    allowedHeaders: ['Content-Type', 'Authorization']
}));
app.use(morgan('combined'));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

// Health check (without rate limiting)
app.get('/health', (req, res) => {
    res.json({
        status: 'OK',
        timestamp: new Date().toISOString(),
        service: 'Auto Marketplace API',
        version: '1.1.0'
    });
});

// Apply global rate limiter to API routes
app.use('/api', globalLimiter);

// API Routes
app.use('/api/auth', authRoutes);
app.use('/api/cars', carsRoutes);
app.use('/api/favorites', favoritesRoutes);
app.use('/api/chats', chatsRoutes);
app.use('/api/users', usersRoutes);
app.use('/api/upload', uploadRoutes);

// Static files for uploaded images
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));

// API Info
app.get('/api', (req, res) => {
    res.json({
        name: 'Auto Marketplace API',
        version: '1.0.0',
        endpoints: {
            auth: '/api/auth',
            cars: '/api/cars',
            favorites: '/api/favorites',
            chats: '/api/chats',
            users: '/api/users'
        }
    });
});

// 404 Handler
app.use((req, res) => {
    res.status(404).json({ error: 'Endpoint not found' });
});

// Error Handler
app.use((err, req, res, next) => {
    console.error('Error:', err);
    res.status(err.status || 500).json({
        error: err.message || 'Internal server error'
    });
});

app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Auto Marketplace API запущен на порту ${PORT}`);
    console.log(`📊 Health: http://localhost:${PORT}/health`);
    console.log(`📋 API Info: http://localhost:${PORT}/api`);
});

module.exports = app;
