/**
 * Chats Routes - Чаты
 */

const express = require('express');
const { query } = require('../db');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// Get user's chats
router.get('/', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;

        const result = await query(
            `SELECT c.*, cp.unread_count,
              (SELECT json_agg(json_build_object('id', u.id, 'name', u.name, 'photoUrl', u.photo_url))
               FROM chat_participants cp2
               JOIN users u ON cp2.user_id = u.id
               WHERE cp2.chat_id = c.id) as participants
       FROM chats c
       JOIN chat_participants cp ON c.id = cp.chat_id
       WHERE cp.user_id = $1 AND c.is_active = true
       ORDER BY c.last_message_time DESC NULLS LAST`,
            [userId]
        );

        res.json(result.rows.map(chat => ({
            id: chat.id,
            carId: chat.car_id,
            carTitle: chat.car_title,
            carImageUrl: chat.car_image_url,
            carPrice: parseFloat(chat.car_price) || null,
            lastMessage: chat.last_message,
            lastMessageTime: chat.last_message_time,
            lastMessageSenderId: chat.last_message_sender_id,
            unreadCount: chat.unread_count,
            participants: chat.participants,
            createdAt: chat.created_at
        })));
    } catch (error) {
        console.error('Get chats error:', error);
        res.status(500).json({ error: 'Ошибка получения чатов' });
    }
});

// Get chat messages
router.get('/:chatId/messages', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const { chatId } = req.params;
        const { limit = 50, offset = 0 } = req.query;

        // Check if user is participant
        const participantCheck = await query(
            'SELECT id FROM chat_participants WHERE chat_id = $1 AND user_id = $2',
            [chatId, userId]
        );

        if (participantCheck.rows.length === 0) {
            return res.status(403).json({ error: 'Доступ запрещён' });
        }

        const result = await query(
            `SELECT m.*, u.name as sender_name, u.photo_url as sender_photo_url
       FROM messages m
       JOIN users u ON m.sender_id = u.id
       WHERE m.chat_id = $1 AND m.deleted_at IS NULL
       ORDER BY m.created_at DESC
       LIMIT $2 OFFSET $3`,
            [chatId, parseInt(limit), parseInt(offset)]
        );

        // Mark messages as read
        await query(
            `UPDATE messages SET read_at = NOW() 
       WHERE chat_id = $1 AND sender_id != $2 AND read_at IS NULL`,
            [chatId, userId]
        );

        // Reset unread count
        await query(
            'UPDATE chat_participants SET unread_count = 0 WHERE chat_id = $1 AND user_id = $2',
            [chatId, userId]
        );

        res.json(result.rows.map(msg => ({
            id: msg.id,
            chatId: msg.chat_id,
            senderId: msg.sender_id,
            senderName: msg.sender_name,
            senderPhotoUrl: msg.sender_photo_url,
            content: msg.content,
            type: msg.message_type,
            status: msg.status,
            imageUrls: msg.image_urls,
            replyToId: msg.reply_to_id,
            readAt: msg.read_at,
            createdAt: msg.created_at
        })));
    } catch (error) {
        console.error('Get messages error:', error);
        res.status(500).json({ error: 'Ошибка получения сообщений' });
    }
});

// Send message
router.post('/:chatId/messages', authMiddleware, async (req, res) => {
    try {
        const userId = req.user.userId;
        const { chatId } = req.params;
        const { content, type = 'text', replyToId } = req.body;

        if (!content || content.trim().length === 0) {
            return res.status(400).json({ error: 'Сообщение не может быть пустым' });
        }

        // Check if user is participant
        const participantCheck = await query(
            'SELECT id FROM chat_participants WHERE chat_id = $1 AND user_id = $2',
            [chatId, userId]
        );

        if (participantCheck.rows.length === 0) {
            return res.status(403).json({ error: 'Доступ запрещён' });
        }

        // Insert message
        const result = await query(
            `INSERT INTO messages (chat_id, sender_id, content, message_type, reply_to_id)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
            [chatId, userId, content.trim(), type, replyToId]
        );

        // Update chat
        await query(
            `UPDATE chats SET 
         last_message = $1, 
         last_message_time = NOW(), 
         last_message_sender_id = $2,
         updated_at = NOW()
       WHERE id = $3`,
            [content.trim().substring(0, 100), userId, chatId]
        );

        // Increment unread count for other participants
        await query(
            `UPDATE chat_participants SET unread_count = unread_count + 1 
       WHERE chat_id = $1 AND user_id != $2`,
            [chatId, userId]
        );

        const message = result.rows[0];
        res.status(201).json({
            id: message.id,
            chatId: message.chat_id,
            senderId: message.sender_id,
            content: message.content,
            type: message.message_type,
            status: message.status,
            createdAt: message.created_at
        });
    } catch (error) {
        console.error('Send message error:', error);
        res.status(500).json({ error: 'Ошибка отправки сообщения' });
    }
});

module.exports = router;
