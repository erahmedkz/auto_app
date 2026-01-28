/**
 * Auth Routes - Аутентификация
 * Security Enhanced Version
 */

const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const { body, validationResult } = require('express-validator');
const { query } = require('../db');

// Import rate limiter from middleware
const { authLimiter } = require('../middleware/rateLimiter');

const router = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'AutoMarketplaceSecret2026!';
const JWT_EXPIRES_IN = process.env.JWT_EXPIRES_IN || '7d';

// Validation middleware
const validateRequest = (req, res, next) => {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
        return res.status(400).json({ errors: errors.array() });
    }
    next();
};

// Password strength validation
const passwordValidator = body('password')
    .isLength({ min: 8 })
    .withMessage('Пароль должен содержать минимум 8 символов')
    .matches(/[A-Z]/)
    .withMessage('Пароль должен содержать хотя бы одну заглавную букву')
    .matches(/[0-9]/)
    .withMessage('Пароль должен содержать хотя бы одну цифру');

// Register with rate limiting
router.post('/register', authLimiter, [
    body('email').isEmail().normalizeEmail().withMessage('Некорректный email'),
    passwordValidator,
    body('name').trim().isLength({ min: 2 }).withMessage('Имя должно содержать минимум 2 символа'),
    body('phone').optional().trim()
], validateRequest, async (req, res) => {
    try {
        const { email, password, name, phone } = req.body;

        // Check if user exists
        const existingUser = await query('SELECT id FROM users WHERE email = $1', [email]);
        if (existingUser.rows.length > 0) {
            return res.status(400).json({ error: 'Пользователь с таким email уже существует' });
        }

        // Hash password
        const salt = await bcrypt.genSalt(10);
        const passwordHash = await bcrypt.hash(password, salt);

        // Create user
        const result = await query(
            `INSERT INTO users (email, password_hash, name, phone) 
       VALUES ($1, $2, $3, $4) 
       RETURNING id, email, name, phone, created_at`,
            [email, passwordHash, name, phone]
        );

        const user = result.rows[0];

        // Generate token
        const token = jwt.sign({ userId: user.id, email: user.email }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

        res.status(201).json({
            message: 'Регистрация успешна',
            user: { id: user.id, email: user.email, name: user.name },
            token
        });
    } catch (error) {
        console.error('Register error:', error);
        res.status(500).json({ error: 'Ошибка регистрации' });
    }
});

// Login with rate limiting
router.post('/login', authLimiter, [
    body('email').isEmail().normalizeEmail().withMessage('Некорректный email'),
    body('password').exists().withMessage('Пароль обязателен')
], validateRequest, async (req, res) => {
    try {
        const { email, password } = req.body;

        // Find user with all needed fields
        const result = await query(
            `SELECT id, email, password_hash, name, surname, phone, photo_url, 
                    is_verified, is_dealer, city, theme, language_code, created_at
             FROM users WHERE email = $1`,
            [email]
        );

        if (result.rows.length === 0) {
            return res.status(401).json({ error: 'Неверный email или пароль' });
        }

        const user = result.rows[0];

        // Check password
        const isValid = await bcrypt.compare(password, user.password_hash);
        if (!isValid) {
            return res.status(401).json({ error: 'Неверный email или пароль' });
        }

        // Update last_seen
        await query('UPDATE users SET last_seen = NOW() WHERE id = $1', [user.id]);

        // Generate token
        const token = jwt.sign({ userId: user.id, email: user.email }, JWT_SECRET, { expiresIn: JWT_EXPIRES_IN });

        res.json({
            message: 'Вход успешен',
            user: {
                id: user.id,
                email: user.email,
                name: user.name,
                surname: user.surname,
                phone: user.phone,
                photoUrl: user.photo_url,
                isVerified: user.is_verified,
                isDealer: user.is_dealer,
                city: user.city,
                theme: user.theme || 'dark',
                languageCode: user.language_code || 'ru',
                createdAt: user.created_at
            },
            token
        });
    } catch (error) {
        console.error('Login error:', error);
        res.status(500).json({ error: 'Ошибка входа' });
    }
});

// Get current user
router.get('/me', async (req, res) => {
    try {
        const authHeader = req.headers.authorization;
        if (!authHeader || !authHeader.startsWith('Bearer ')) {
            return res.status(401).json({ error: 'Токен не предоставлен' });
        }

        const token = authHeader.split(' ')[1];
        const decoded = jwt.verify(token, JWT_SECRET);

        const result = await query(
            `SELECT id, email, name, surname, phone, photo_url, is_verified, is_dealer, 
              total_ads, active_ads, sold_cars, rating, reviews_count, bio, city, 
              language_code, theme, created_at
       FROM users WHERE id = $1`,
            [decoded.userId]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Пользователь не найден' });
        }

        const user = result.rows[0];
        res.json({
            id: user.id,
            email: user.email,
            name: user.name,
            surname: user.surname,
            phone: user.phone,
            photoUrl: user.photo_url,
            isVerified: user.is_verified,
            isDealer: user.is_dealer,
            totalAds: user.total_ads,
            activeAds: user.active_ads,
            soldCars: user.sold_cars,
            rating: parseFloat(user.rating || 0),
            reviewsCount: user.reviews_count,
            bio: user.bio,
            city: user.city,
            languageCode: user.language_code || 'ru',
            theme: user.theme || 'dark',
            createdAt: user.created_at
        });
    } catch (error) {
        if (error.name === 'JsonWebTokenError') {
            return res.status(401).json({ error: 'Недействительный токен' });
        }
        console.error('Get me error:', error);
        res.status(500).json({ error: 'Ошибка получения данных' });
    }
});

// Logout (client-side token removal, just acknowledge)
router.post('/logout', (req, res) => {
    res.json({ message: 'Выход выполнен' });
});

module.exports = router;
