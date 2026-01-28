/**
 * Cars Routes - Объявления автомобилей
 */

const express = require('express');
const { body, query: queryValidator, validationResult } = require('express-validator');
const { query } = require('../db');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// Get all cars (with filters)
router.get('/', async (req, res) => {
    try {
        const {
            brand, model, city,
            minPrice, maxPrice,
            minYear, maxYear,
            transmission, bodyType, fuelType,
            sortBy = 'created_at',
            order = 'desc',
            limit = 20,
            offset = 0
        } = req.query;

        let sql = 'SELECT * FROM cars WHERE is_active = true';
        const params = [];
        let paramIndex = 1;

        if (brand) { sql += ` AND brand = $${paramIndex++}`; params.push(brand); }
        if (model) { sql += ` AND model ILIKE $${paramIndex++}`; params.push(`%${model}%`); }
        if (city) { sql += ` AND city = $${paramIndex++}`; params.push(city); }
        if (minPrice) { sql += ` AND price >= $${paramIndex++}`; params.push(minPrice); }
        if (maxPrice) { sql += ` AND price <= $${paramIndex++}`; params.push(maxPrice); }
        if (minYear) { sql += ` AND year >= $${paramIndex++}`; params.push(minYear); }
        if (maxYear) { sql += ` AND year <= $${paramIndex++}`; params.push(maxYear); }
        if (transmission) { sql += ` AND transmission = $${paramIndex++}`; params.push(transmission); }
        if (bodyType) { sql += ` AND body_type = $${paramIndex++}`; params.push(bodyType); }
        if (fuelType) { sql += ` AND fuel_type = $${paramIndex++}`; params.push(fuelType); }

        const validSortColumns = ['created_at', 'price', 'year', 'mileage', 'views_count'];
        const sortColumn = validSortColumns.includes(sortBy) ? sortBy : 'created_at';
        const sortOrder = order.toLowerCase() === 'asc' ? 'ASC' : 'DESC';

        sql += ` ORDER BY ${sortColumn} ${sortOrder}`;
        sql += ` LIMIT $${paramIndex++} OFFSET $${paramIndex++}`;
        params.push(parseInt(limit), parseInt(offset));

        const result = await query(sql, params);

        // Get total count
        let countSql = 'SELECT COUNT(*) FROM cars WHERE is_active = true';
        const countParams = [];
        let countParamIndex = 1;

        if (brand) { countSql += ` AND brand = $${countParamIndex++}`; countParams.push(brand); }
        if (city) { countSql += ` AND city = $${countParamIndex++}`; countParams.push(city); }

        const countResult = await query(countSql, countParams);
        const total = parseInt(countResult.rows[0].count);

        res.json({
            cars: result.rows.map(formatCar),
            total,
            limit: parseInt(limit),
            offset: parseInt(offset)
        });
    } catch (error) {
        console.error('Get cars error:', error);
        res.status(500).json({ error: 'Ошибка получения объявлений' });
    }
});

// Get featured cars
router.get('/featured', async (req, res) => {
    try {
        const result = await query(
            `SELECT * FROM cars WHERE is_active = true AND is_featured = true 
       ORDER BY created_at DESC LIMIT 10`
        );
        res.json(result.rows.map(formatCar));
    } catch (error) {
        console.error('Get featured cars error:', error);
        res.status(500).json({ error: 'Ошибка получения рекомендуемых объявлений' });
    }
});

// Get recent cars
router.get('/recent', async (req, res) => {
    try {
        const limit = parseInt(req.query.limit) || 10;
        const result = await query(
            `SELECT * FROM cars WHERE is_active = true 
       ORDER BY created_at DESC LIMIT $1`,
            [limit]
        );
        res.json(result.rows.map(formatCar));
    } catch (error) {
        console.error('Get recent cars error:', error);
        res.status(500).json({ error: 'Ошибка получения последних объявлений' });
    }
});

// Get car by ID
router.get('/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const result = await query('SELECT * FROM cars WHERE id = $1', [id]);

        if (result.rows.length === 0) {
            return res.status(404).json({ error: 'Объявление не найдено' });
        }

        // Increment views
        await query('UPDATE cars SET views_count = views_count + 1 WHERE id = $1', [id]);

        res.json(formatCar(result.rows[0]));
    } catch (error) {
        console.error('Get car error:', error);
        res.status(500).json({ error: 'Ошибка получения объявления' });
    }
});

// Search cars
router.get('/search/query', async (req, res) => {
    try {
        const { q, limit = 20, offset = 0 } = req.query;

        if (!q || q.trim().length < 2) {
            return res.status(400).json({ error: 'Минимум 2 символа для поиска' });
        }

        const searchQuery = q.trim();
        const result = await query(
            `SELECT * FROM cars 
       WHERE is_active = true 
       AND (brand ILIKE $1 OR model ILIKE $1 OR description ILIKE $1 OR city ILIKE $1)
       ORDER BY created_at DESC
       LIMIT $2 OFFSET $3`,
            [`%${searchQuery}%`, parseInt(limit), parseInt(offset)]
        );

        res.json(result.rows.map(formatCar));
    } catch (error) {
        console.error('Search cars error:', error);
        res.status(500).json({ error: 'Ошибка поиска' });
    }
});

// Helper function to format car response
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
        vin: car.vin,
        plateNumber: car.plate_number,
        owners: car.owners,
        hasAccident: car.has_accident,
        isExchangePossible: car.is_exchange_possible,
        isCreditPossible: car.is_credit_possible,
        features: car.features,
        technicalInspection: car.technical_inspection,
        createdAt: car.created_at,
        updatedAt: car.updated_at
    };
}

// ============================================
// PROTECTED CRUD OPERATIONS (Require Auth)
// ============================================

// Create car (authenticated users only)
router.post('/', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const {
            brand, model, year, price, mileage, engineVolume,
            transmission, bodyType, fuelType, driveType, color,
            condition, description, location, city, phoneNumber,
            mainImageUrl, imageUrls, vin, owners, hasAccident,
            isExchangePossible, isCreditPossible, features
        } = req.body;

        // Validate required fields
        if (!brand || !model || !year || !price || !description || !city || !phoneNumber || !mainImageUrl) {
            return res.status(400).json({ error: 'Заполните все обязательные поля' });
        }

        const result = await query(
            `INSERT INTO cars (
                user_id, brand, model, year, price, mileage, engine_volume,
                transmission, body_type, fuel_type, drive_type, color,
                condition, description, location, city, phone_number,
                main_image_url, image_urls, vin, owners, has_accident,
                is_exchange_possible, is_credit_possible, features
            ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12, $13, $14, $15, $16, $17, $18, $19, $20, $21, $22, $23, $24, $25)
            RETURNING *`,
            [
                userId, brand, model, year, price, mileage || 0, engineVolume || 0,
                transmission || 'automatic', bodyType || 'sedan', fuelType || 'petrol',
                driveType || 'fwd', color || '', condition || 'used',
                description, location || city, city, phoneNumber,
                mainImageUrl, imageUrls || [], vin || null, owners || null,
                hasAccident || false, isExchangePossible || false,
                isCreditPossible || false, features || {}
            ]
        );

        // Update user's ad count
        await query('UPDATE users SET total_ads = total_ads + 1, active_ads = active_ads + 1 WHERE id = $1', [userId]);

        res.status(201).json({
            message: 'Объявление создано',
            car: formatCar(result.rows[0])
        });
    } catch (error) {
        console.error('Create car error:', error);
        res.status(500).json({ error: 'Ошибка при создании объявления' });
    }
});

// Update car (owner only)
router.put('/:id', authMiddleware, async (req, res) => {
    try {
        const { id } = req.params;
        const userId = req.user.userId;

        // Check ownership
        const ownerCheck = await query('SELECT user_id FROM cars WHERE id = $1', [id]);
        if (ownerCheck.rows.length === 0) {
            return res.status(404).json({ error: 'Объявление не найдено' });
        }
        if (ownerCheck.rows[0].user_id !== userId) {
            return res.status(403).json({ error: 'Нет прав на редактирование этого объявления' });
        }

        const {
            brand, model, year, price, mileage, engineVolume,
            transmission, bodyType, fuelType, driveType, color,
            condition, description, location, city, phoneNumber,
            mainImageUrl, imageUrls, isActive
        } = req.body;

        const result = await query(
            `UPDATE cars SET
                brand = COALESCE($1, brand),
                model = COALESCE($2, model),
                year = COALESCE($3, year),
                price = COALESCE($4, price),
                mileage = COALESCE($5, mileage),
                engine_volume = COALESCE($6, engine_volume),
                transmission = COALESCE($7, transmission),
                body_type = COALESCE($8, body_type),
                fuel_type = COALESCE($9, fuel_type),
                drive_type = COALESCE($10, drive_type),
                color = COALESCE($11, color),
                condition = COALESCE($12, condition),
                description = COALESCE($13, description),
                location = COALESCE($14, location),
                city = COALESCE($15, city),
                phone_number = COALESCE($16, phone_number),
                main_image_url = COALESCE($17, main_image_url),
                image_urls = COALESCE($18, image_urls),
                is_active = COALESCE($19, is_active),
                updated_at = NOW()
            WHERE id = $20
            RETURNING *`,
            [
                brand, model, year, price, mileage, engineVolume,
                transmission, bodyType, fuelType, driveType, color,
                condition, description, location, city, phoneNumber,
                mainImageUrl, imageUrls, isActive, id
            ]
        );

        res.json({
            message: 'Объявление обновлено',
            car: formatCar(result.rows[0])
        });
    } catch (error) {
        console.error('Update car error:', error);
        res.status(500).json({ error: 'Ошибка при обновлении объявления' });
    }
});

// Delete car (owner only)
router.delete('/:id', authMiddleware, async (req, res) => {
    try {
        const { id } = req.params;
        const userId = req.user.userId;

        // Check ownership
        const ownerCheck = await query('SELECT user_id, is_active FROM cars WHERE id = $1', [id]);
        if (ownerCheck.rows.length === 0) {
            return res.status(404).json({ error: 'Объявление не найдено' });
        }
        if (ownerCheck.rows[0].user_id !== userId) {
            return res.status(403).json({ error: 'Нет прав на удаление этого объявления' });
        }

        await query('DELETE FROM cars WHERE id = $1', [id]);

        // Update user's ad count
        const wasActive = ownerCheck.rows[0].is_active;
        if (wasActive) {
            await query('UPDATE users SET total_ads = total_ads - 1, active_ads = active_ads - 1 WHERE id = $1', [userId]);
        } else {
            await query('UPDATE users SET total_ads = total_ads - 1 WHERE id = $1', [userId]);
        }

        res.json({ message: 'Объявление удалено' });
    } catch (error) {
        console.error('Delete car error:', error);
        res.status(500).json({ error: 'Ошибка при удалении объявления' });
    }
});

// Toggle car status (owner only)
router.patch('/:id/status', authMiddleware, async (req, res) => {
    try {
        const { id } = req.params;
        const userId = req.user.userId;
        const { isActive } = req.body;

        // Check ownership
        const ownerCheck = await query('SELECT user_id, is_active FROM cars WHERE id = $1', [id]);
        if (ownerCheck.rows.length === 0) {
            return res.status(404).json({ error: 'Объявление не найдено' });
        }
        if (ownerCheck.rows[0].user_id !== userId) {
            return res.status(403).json({ error: 'Нет прав на изменение этого объявления' });
        }

        const wasActive = ownerCheck.rows[0].is_active;

        await query('UPDATE cars SET is_active = $1, updated_at = NOW() WHERE id = $2', [isActive, id]);

        // Update active_ads count
        if (wasActive && !isActive) {
            await query('UPDATE users SET active_ads = active_ads - 1 WHERE id = $1', [userId]);
        } else if (!wasActive && isActive) {
            await query('UPDATE users SET active_ads = active_ads + 1 WHERE id = $1', [userId]);
        }

        res.json({ message: isActive ? 'Объявление активировано' : 'Объявление деактивировано' });
    } catch (error) {
        console.error('Toggle car status error:', error);
        res.status(500).json({ error: 'Ошибка при изменении статуса' });
    }
});

module.exports = router;

