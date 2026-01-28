/**
 * Users Routes - Пользователи
 */

const express = require('express');
const { query } = require('../db');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// Get user profile by ID
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;

        const result = await query(
            `SELECT id, name, surname, photo_url, is_verified, is_dealer, 
              total_ads, active_ads, sold_cars, rating, reviews_count, 
              bio, city, created_at
       FROM users WHERE id = $1`,
            [id]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Пользователь не найден' });
        }

        const user = result.rows[0];
        res.json({
            id: user.id,
            name: user.name,
            surname: user.surname,
            photoUrl: user.photo_url,
            isVerified: user.is_verified,
            isDealer: user.is_dealer,
            totalAds: user.total_ads,
            activeAds: user.active_ads,
            soldCars: user.sold_cars,
            rating: parseFloat(user.rating),
            reviewsCount: user.reviews_count,
            bio: user.bio,
            city: user.city,
            createdAt: user.created_at
        });
    } catch (error) {
        console.error('Get user error:', error);
        res.status(500).json({ error: 'Ошибка получения профиля' });
    }
});

// Get user's cars
router.get('/:id/cars', async (req, res) => {
    try {
        const { id } = req.params;
        const { active = 'true' } = req.query;

        let sql = 'SELECT * FROM cars WHERE user_id = $1';
        if (active === 'true') {
            sql += ' AND is_active = true';
        }
        sql += ' ORDER BY created_at DESC';

        const result = await query(sql, [id]);

        res.json(result.rows.map(car => ({
            id: car.id,
            brand: car.brand,
            model: car.model,
            year: car.year,
            price: parseFloat(car.price),
            mileage: car.mileage,
            city: car.city,
            mainImageUrl: car.main_image_url,
            isActive: car.is_active,
            isFeatured: car.is_featured,
            viewsCount: car.views_count,
            createdAt: car.created_at
        })));
    } catch (error) {
        console.error('Get user cars error:', error);
        res.status(500).json({ error: 'Ошибка получения объявлений' });
    }
});

// Update own profile
router.patch('/me', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const { name, surname, phone, bio, city, languageCode, theme } = req.body;

        const updates = [];
        const values = [];
        let paramIndex = 1;

        if (name !== undefined) { updates.push(`name = $${paramIndex++}`); values.push(name); }
        if (surname !== undefined) { updates.push(`surname = $${paramIndex++}`); values.push(surname); }
        if (phone !== undefined) { updates.push(`phone = $${paramIndex++}`); values.push(phone); }
        if (bio !== undefined) { updates.push(`bio = $${paramIndex++}`); values.push(bio); }
        if (city !== undefined) { updates.push(`city = $${paramIndex++}`); values.push(city); }
        if (languageCode !== undefined) { updates.push(`language_code = $${paramIndex++}`); values.push(languageCode); }
        if (theme !== undefined) { updates.push(`theme = $${paramIndex++}`); values.push(theme); }

        if (updates.length === 0) {
            return res.status(400).json({ error: 'Нет данных для обновления' });
        }

        values.push(userId);
        const sql = `UPDATE users SET ${updates.join(', ')}, updated_at = NOW() WHERE id = $${paramIndex} RETURNING *`;

        const result = await query(sql, values);
        const user = result.rows[0];

        res.json({
            id: user.id,
            name: user.name,
            surname: user.surname,
            phone: user.phone,
            bio: user.bio,
            city: user.city,
            languageCode: user.language_code,
            theme: user.theme
        });
    } catch (error) {
        console.error('Update profile error:', error);
        res.status(500).json({ error: 'Ошибка обновления профиля' });
    }
});

// Update theme only
router.patch('/me/theme', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const { theme } = req.body;

        if (!theme || !['light', 'dark', 'system'].includes(theme)) {
            return res.status(400).json({ error: 'Недопустимая тема. Используйте: light, dark, system' });
        }

        const result = await query(
            'UPDATE users SET theme = $1, updated_at = NOW() WHERE id = $2 RETURNING theme',
            [theme, userId]
        );

        res.json({ theme: result.rows[0].theme });
    } catch (error) {
        console.error('Update theme error:', error);
        res.status(500).json({ error: 'Ошибка обновления темы' });
    }
});

// Get user's saved searches
router.get('/:id/saved-searches', async (req, res) => {
    try {
        const { id } = req.params;

        const result = await query(
            `SELECT id, name, filters, created_at 
             FROM saved_searches 
             WHERE user_id = $1 
             ORDER BY created_at DESC`,
            [id]
        );

        res.json(result.rows.map(search => ({
            id: search.id,
            name: search.name,
            filters: search.filters || {},
            createdAt: search.created_at
        })));
    } catch (error) {
        console.error('Get saved searches error:', error);
        // Return empty array instead of error for better UX
        res.json([]);
    }
});

// Create saved search
router.post('/:id/saved-searches', authMiddleware, async (req, res) => {
    try {
        const { id } = req.params;
        const userId = req.user.userId;

        // Verify user owns this resource
        if (id !== userId) {
            return res.status(403).json({ error: 'Доступ запрещен' });
        }

        const { name, filters } = req.body;

        const result = await query(
            `INSERT INTO saved_searches (user_id, name, filters) 
             VALUES ($1, $2, $3) 
             RETURNING id, name, filters, created_at`,
            [userId, name, JSON.stringify(filters || {})]
        );

        const search = result.rows[0];
        res.status(201).json({
            id: search.id,
            name: search.name,
            filters: search.filters || {},
            createdAt: search.created_at
        });
    } catch (error) {
        console.error('Create saved search error:', error);
        res.status(500).json({ error: 'Ошибка сохранения поиска' });
    }
});

// Delete saved search
router.delete('/:id/saved-searches/:searchId', authMiddleware, async (req, res) => {
    try {
        const { id, searchId } = req.params;
        const userId = req.user.userId;

        // Verify user owns this resource
        if (id !== userId) {
            return res.status(403).json({ error: 'Доступ запрещен' });
        }

        await query(
            'DELETE FROM saved_searches WHERE id = $1 AND user_id = $2',
            [searchId, userId]
        );

        res.json({ message: 'Поиск удален' });
    } catch (error) {
        console.error('Delete saved search error:', error);
        res.status(500).json({ error: 'Ошибка удаления поиска' });
    }
});

module.exports = router;
