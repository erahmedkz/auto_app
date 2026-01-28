/**
 * Rate Limiters - Защита от DDoS и брутфорса
 * ==========================================
 */

const rateLimit = require('express-rate-limit');

// Global API rate limiter
const globalLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 минут
    max: 100, // 100 запросов на окно
    message: {
        error: 'Слишком много запросов. Попробуйте позже.',
        retryAfter: '15 минут'
    },
    standardHeaders: true,
    legacyHeaders: false,
});

// Auth rate limiter (более строгий)
const authLimiter = rateLimit({
    windowMs: 15 * 60 * 1000, // 15 минут
    max: 5, // 5 попыток login/register
    message: {
        error: 'Слишком много попыток входа. Попробуйте через 15 минут.',
        retryAfter: '15 минут'
    },
    standardHeaders: true,
    legacyHeaders: false,
});

module.exports = {
    globalLimiter,
    authLimiter
};
