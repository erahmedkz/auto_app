/**
 * Upload Routes - Загрузка изображений
 * =====================================
 * Обработка загрузки, сжатия и хранения изображений
 */

const express = require('express');
const multer = require('multer');
const sharp = require('sharp');
const path = require('path');
const fs = require('fs').promises;
const { v4: uuidv4 } = require('uuid');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// Директории для хранения
const UPLOAD_DIR = path.join(__dirname, '../../uploads');
const THUMBNAILS_DIR = path.join(UPLOAD_DIR, 'thumbnails');

// Создание директорий при старте
(async () => {
    try {
        await fs.mkdir(UPLOAD_DIR, { recursive: true });
        await fs.mkdir(THUMBNAILS_DIR, { recursive: true });
        console.log('📁 Upload directories created');
    } catch (error) {
        console.error('Error creating upload directories:', error);
    }
})();

// Конфигурация Multer
const storage = multer.memoryStorage();

const fileFilter = (req, file, cb) => {
    const allowedTypes = ['image/jpeg', 'image/png', 'image/webp', 'image/heic'];
    if (allowedTypes.includes(file.mimetype)) {
        cb(null, true);
    } else {
        cb(new Error('Недопустимый формат файла. Разрешены: JPEG, PNG, WebP, HEIC'), false);
    }
};

const upload = multer({
    storage,
    fileFilter,
    limits: {
        fileSize: 10 * 1024 * 1024, // 10MB
        files: 10 // Максимум 10 файлов
    }
});

// ============================================
// Upload Single Image
// ============================================
router.post('/image', authMiddleware, upload.single('image'), async (req, res) => {
    try {
        if (!req.file) {
            return res.status(400).json({ error: 'Изображение не предоставлено' });
        }

        const imageId = uuidv4();
        const filename = `${imageId}.webp`;
        const thumbnailFilename = `${imageId}_thumb.webp`;

        // Путь для сохранения
        const imagePath = path.join(UPLOAD_DIR, filename);
        const thumbnailPath = path.join(THUMBNAILS_DIR, thumbnailFilename);

        // Обработка и сжатие главного изображения
        await sharp(req.file.buffer)
            .resize(1200, 900, {
                fit: 'inside',
                withoutEnlargement: true
            })
            .webp({ quality: 85 })
            .toFile(imagePath);

        // Создание миниатюры
        await sharp(req.file.buffer)
            .resize(400, 300, {
                fit: 'cover'
            })
            .webp({ quality: 75 })
            .toFile(thumbnailPath);

        // Получаем размер файла
        const stats = await fs.stat(imagePath);

        // URL для доступа к изображению
        const baseUrl = process.env.BASE_URL || `http://localhost:${process.env.PORT || 3000}`;
        const imageUrl = `${baseUrl}/uploads/${filename}`;
        const thumbnailUrl = `${baseUrl}/uploads/thumbnails/${thumbnailFilename}`;

        res.status(201).json({
            message: 'Изображение загружено',
            image: {
                id: imageId,
                url: imageUrl,
                thumbnailUrl: thumbnailUrl,
                filename: filename,
                size: stats.size,
                mimeType: 'image/webp'
            }
        });
    } catch (error) {
        console.error('Upload error:', error);
        res.status(500).json({ error: 'Ошибка при загрузке изображения' });
    }
});

// ============================================
// Upload Multiple Images
// ============================================
router.post('/images', authMiddleware, upload.array('images', 10), async (req, res) => {
    try {
        if (!req.files || req.files.length === 0) {
            return res.status(400).json({ error: 'Изображения не предоставлены' });
        }

        const baseUrl = process.env.BASE_URL || `http://localhost:${process.env.PORT || 3000}`;
        const uploadedImages = [];

        for (const file of req.files) {
            const imageId = uuidv4();
            const filename = `${imageId}.webp`;
            const thumbnailFilename = `${imageId}_thumb.webp`;

            const imagePath = path.join(UPLOAD_DIR, filename);
            const thumbnailPath = path.join(THUMBNAILS_DIR, thumbnailFilename);

            // Обработка главного изображения
            await sharp(file.buffer)
                .resize(1200, 900, {
                    fit: 'inside',
                    withoutEnlargement: true
                })
                .webp({ quality: 85 })
                .toFile(imagePath);

            // Создание миниатюры
            await sharp(file.buffer)
                .resize(400, 300, {
                    fit: 'cover'
                })
                .webp({ quality: 75 })
                .toFile(thumbnailPath);

            const stats = await fs.stat(imagePath);

            uploadedImages.push({
                id: imageId,
                url: `${baseUrl}/uploads/${filename}`,
                thumbnailUrl: `${baseUrl}/uploads/thumbnails/${thumbnailFilename}`,
                filename: filename,
                size: stats.size,
                mimeType: 'image/webp'
            });
        }

        res.status(201).json({
            message: `Загружено ${uploadedImages.length} изображений`,
            images: uploadedImages
        });
    } catch (error) {
        console.error('Multiple upload error:', error);
        res.status(500).json({ error: 'Ошибка при загрузке изображений' });
    }
});

// ============================================
// Delete Image
// ============================================
router.delete('/image/:id', authMiddleware, async (req, res) => {
    try {
        const { id } = req.params;

        const filename = `${id}.webp`;
        const thumbnailFilename = `${id}_thumb.webp`;

        const imagePath = path.join(UPLOAD_DIR, filename);
        const thumbnailPath = path.join(THUMBNAILS_DIR, thumbnailFilename);

        // Удаляем файлы
        try {
            await fs.unlink(imagePath);
            await fs.unlink(thumbnailPath);
        } catch (err) {
            // Файлы могут не существовать
            console.log('Files not found or already deleted:', err.message);
        }

        res.json({ message: 'Изображение удалено' });
    } catch (error) {
        console.error('Delete image error:', error);
        res.status(500).json({ error: 'Ошибка при удалении изображения' });
    }
});

// ============================================
// Get Image Info
// ============================================
router.get('/image/:id', async (req, res) => {
    try {
        const { id } = req.params;
        const filename = `${id}.webp`;
        const imagePath = path.join(UPLOAD_DIR, filename);

        try {
            const stats = await fs.stat(imagePath);
            const baseUrl = process.env.BASE_URL || `http://localhost:${process.env.PORT || 3000}`;

            res.json({
                id: id,
                url: `${baseUrl}/uploads/${filename}`,
                thumbnailUrl: `${baseUrl}/uploads/thumbnails/${id}_thumb.webp`,
                size: stats.size,
                createdAt: stats.birthtime
            });
        } catch {
            res.status(404).json({ error: 'Изображение не найдено' });
        }
    } catch (error) {
        console.error('Get image info error:', error);
        res.status(500).json({ error: 'Ошибка при получении информации' });
    }
});

// Multer error handler
router.use((error, req, res, next) => {
    if (error instanceof multer.MulterError) {
        if (error.code === 'LIMIT_FILE_SIZE') {
            return res.status(400).json({ error: 'Файл слишком большой. Максимум 10MB' });
        }
        if (error.code === 'LIMIT_FILE_COUNT') {
            return res.status(400).json({ error: 'Слишком много файлов. Максимум 10' });
        }
        return res.status(400).json({ error: error.message });
    }
    if (error.message) {
        return res.status(400).json({ error: error.message });
    }
    next(error);
});

module.exports = router;
