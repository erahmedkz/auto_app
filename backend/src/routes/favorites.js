/**
 * Favorites Routes - Избранное
 */

const express = require('express');
const { query } = require('../db');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// Get user's favorites
router.get('/', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;

        const result = await query(
            `SELECT c.*, f.created_at as favorited_at
       FROM favorites f
       JOIN cars c ON f.car_id = c.id
       WHERE f.user_id = $1
       ORDER BY f.created_at DESC`,
            [userId]
        );

        res.json(result.rows.map(car => ({
            ...formatCar(car),
            favoritedAt: car.favorited_at
        })));
    } catch (error) {
        console.error('Get favorites error:', error);
        res.status(500).json({ error: 'Ошибка получения избранного' });
    }
});

// Add to favorites
router.post('/:carId', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const { carId } = req.params;

        // Check if car exists
        const carResult = await query('SELECT id FROM cars WHERE id = $1', [carId]);
        if (carResult.rows.length === 0) {
            return res.status(404).json({ error: 'Объявление не найдено' });
        }

        // Add to favorites (ignore if already exists)
        await query(
            `INSERT INTO favorites (user_id, car_id) 
       VALUES ($1, $2) 
       ON CONFLICT (user_id, car_id) DO NOTHING`,
            [userId, carId]
        );

        res.status(201).json({ message: 'Добавлено в избранное' });
    } catch (error) {
        console.error('Add favorite error:', error);
        res.status(500).json({ error: 'Ошибка добавления в избранное' });
    }
});

// Remove from favorites
router.delete('/:carId', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const { carId } = req.params;

        await query(
            'DELETE FROM favorites WHERE user_id = $1 AND car_id = $2',
            [userId, carId]
        );

        res.json({ message: 'Удалено из избранного' });
    } catch (error) {
        console.error('Remove favorite error:', error);
        res.status(500).json({ error: 'Ошибка удаления из избранного' });
    }
});

// Check if car is in favorites
router.get('/check/:carId', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const { carId } = req.params;

        const result = await query(
            'SELECT id FROM favorites WHERE user_id = $1 AND car_id = $2',
            [userId, carId]
        );

        res.json({ isFavorite: result.rows.length > 0 });
    } catch (error) {
        console.error('Check favorite error:', error);
        res.status(500).json({ error: 'Ошибка проверки избранного' });
    }
});

// Helper function
function formatCar(car) {
    return {
        id: car.id,
        userId: car.user_id,
        brand: car.brand,
        model: car.model,
        year: car.year,
        price: parseFloat(car.price),
        mileage: car.mileage,
        engineVolume: parseFloat(car.engine_volume),
        transmission: car.transmission,
        bodyType: car.body_type,
        fuelType: car.fuel_type,
        driveType: car.drive_type,
        color: car.color,
        condition: car.condition,
        description: car.description,
        location: car.location,
        city: car.city,
        phoneNumber: car.phone_number,
        imageUrls: car.image_urls || [],
        mainImageUrl: car.main_image_url,
        isActive: car.is_active,
        isFeatured: car.is_featured,
        viewsCount: car.views_count,
        createdAt: car.created_at,
        updatedAt: car.updated_at
    };
}

module.exports = router;
