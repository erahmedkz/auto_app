-- ============================================
-- Auto Marketplace - PostgreSQL Database Setup
-- ============================================
-- ОПЕРАЦИЯ "НЕЗАВИСИМОСТЬ" - Свой склад данных
-- ============================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- 1. USERS TABLE - Пользователи
-- ============================================
CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    name VARCHAR(100) NOT NULL,
    surname VARCHAR(100),
    phone VARCHAR(20),
    photo_url TEXT,
    is_verified BOOLEAN DEFAULT false,
    is_dealer BOOLEAN DEFAULT false,
    total_ads INTEGER DEFAULT 0,
    active_ads INTEGER DEFAULT 0,
    sold_cars INTEGER DEFAULT 0,
    rating DECIMAL(3,2) DEFAULT 0.0,
    reviews_count INTEGER DEFAULT 0,
    bio TEXT,
    city VARCHAR(100),
    address TEXT,
    birth_date DATE,
    language_code VARCHAR(5) DEFAULT 'ru',
    theme VARCHAR(10) DEFAULT 'dark',
    notifications_enabled BOOLEAN DEFAULT true,
    email_notifications BOOLEAN DEFAULT true,
    sms_notifications BOOLEAN DEFAULT false,
    last_seen TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_city ON users(city);

-- ============================================
-- 2. CARS TABLE - Автомобили
-- ============================================
CREATE TABLE IF NOT EXISTS cars (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    brand VARCHAR(50) NOT NULL,
    model VARCHAR(100) NOT NULL,
    year INTEGER NOT NULL CHECK (year >= 1900 AND year <= 2100),
    price NUMERIC(12,2) NOT NULL CHECK (price >= 0),
    mileage INTEGER NOT NULL CHECK (mileage >= 0),
    engine_volume NUMERIC(3,1) NOT NULL,
    transmission VARCHAR(20) NOT NULL,
    body_type VARCHAR(30) NOT NULL,
    fuel_type VARCHAR(20) NOT NULL,
    drive_type VARCHAR(10) NOT NULL,
    color VARCHAR(50) NOT NULL,
    condition VARCHAR(20) NOT NULL,
    description TEXT NOT NULL,
    location TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    image_urls TEXT[] NOT NULL DEFAULT '{}',
    main_image_url TEXT NOT NULL,
    is_active BOOLEAN DEFAULT true,
    is_featured BOOLEAN DEFAULT false,
    views_count INTEGER DEFAULT 0,
    vin VARCHAR(17),
    plate_number VARCHAR(20),
    owners INTEGER,
    has_accident BOOLEAN DEFAULT false,
    is_exchange_possible BOOLEAN DEFAULT false,
    is_credit_possible BOOLEAN DEFAULT false,
    features JSONB DEFAULT '{}'::jsonb,
    technical_inspection JSONB DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_cars_user_id ON cars(user_id);
CREATE INDEX idx_cars_brand_model ON cars(brand, model);
CREATE INDEX idx_cars_price ON cars(price);
CREATE INDEX idx_cars_year ON cars(year);
CREATE INDEX idx_cars_city ON cars(city);
CREATE INDEX idx_cars_is_active ON cars(is_active);
CREATE INDEX idx_cars_created_at ON cars(created_at DESC);
CREATE INDEX idx_cars_search ON cars USING gin(to_tsvector('russian', brand || ' ' || model || ' ' || description));

-- ============================================
-- 3. FAVORITES TABLE - Избранное
-- ============================================
CREATE TABLE IF NOT EXISTS favorites (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    car_id UUID NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(user_id, car_id)
);

CREATE INDEX idx_favorites_user_id ON favorites(user_id);
CREATE INDEX idx_favorites_car_id ON favorites(car_id);

-- ============================================
-- 4. CHATS TABLE - Чаты
-- ============================================
CREATE TABLE IF NOT EXISTS chats (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    car_id UUID REFERENCES cars(id) ON DELETE SET NULL,
    car_title VARCHAR(200),
    car_image_url TEXT,
    car_price NUMERIC(12,2),
    last_message TEXT,
    last_message_time TIMESTAMP WITH TIME ZONE,
    last_message_sender_id UUID,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_chats_car_id ON chats(car_id);
CREATE INDEX idx_chats_last_message_time ON chats(last_message_time DESC);

-- ============================================
-- 5. CHAT_PARTICIPANTS - Участники чатов
-- ============================================
CREATE TABLE IF NOT EXISTS chat_participants (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    chat_id UUID NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    unread_count INTEGER DEFAULT 0,
    joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    UNIQUE(chat_id, user_id)
);

CREATE INDEX idx_chat_participants_chat_id ON chat_participants(chat_id);
CREATE INDEX idx_chat_participants_user_id ON chat_participants(user_id);

-- ============================================
-- 6. MESSAGES TABLE - Сообщения
-- ============================================
CREATE TABLE IF NOT EXISTS messages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    chat_id UUID NOT NULL REFERENCES chats(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    message_type VARCHAR(20) NOT NULL DEFAULT 'text',
    status VARCHAR(20) NOT NULL DEFAULT 'sent',
    image_urls TEXT[],
    reply_to_id UUID REFERENCES messages(id) ON DELETE SET NULL,
    read_at TIMESTAMP WITH TIME ZONE,
    edited_at TIMESTAMP WITH TIME ZONE,
    deleted_at TIMESTAMP WITH TIME ZONE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_messages_chat_id ON messages(chat_id);
CREATE INDEX idx_messages_sender_id ON messages(sender_id);
CREATE INDEX idx_messages_created_at ON messages(created_at DESC);

-- ============================================
-- 7. SAVED_SEARCHES - Сохранённые поиски
-- ============================================
CREATE TABLE IF NOT EXISTS saved_searches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    filters JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_saved_searches_user_id ON saved_searches(user_id);

-- ============================================
-- 8. REFRESH_TOKENS - JWT токены
-- ============================================
CREATE TABLE IF NOT EXISTS refresh_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_token_hash ON refresh_tokens(token_hash);

-- ============================================
-- TRIGGER: Update updated_at timestamp
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_cars_updated_at
    BEFORE UPDATE ON cars
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_chats_updated_at
    BEFORE UPDATE ON chats
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- DEMO DATA - Тестовые данные
-- ============================================

-- Demo user (password: Demo123456!)
INSERT INTO users (id, email, password_hash, name, phone, city, is_verified)
VALUES (
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'demo@automarket.kz',
    crypt('Demo123456!', gen_salt('bf')),
    'Демо Пользователь',
    '+7 700 123 45 67',
    'Алматы',
    true
) ON CONFLICT (email) DO NOTHING;

-- Demo cars
INSERT INTO cars (user_id, brand, model, year, price, mileage, engine_volume, transmission, body_type, fuel_type, drive_type, color, condition, description, location, city, phone_number, main_image_url, image_urls, is_featured)
VALUES 
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'Toyota', 'Camry 2.5', 2021, 12500000, 42000, 2.5, 'automatic', 'sedan', 'petrol', 'fwd',
    'Белый перламутр', 'used', 'Официальный дилерский автомобиль, своевременное ТО, без ДТП.',
    'Алматы, пр. Аль-Фараби', 'Алматы', '+7 700 555 44 11',
    'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=800',
    ARRAY['https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=800'],
    true
),
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'BMW', 'X5 xDrive30d', 2022, 32500000, 18000, 3.0, 'automatic', 'suv', 'diesel', 'awd',
    'Серый графит', 'used', 'Максимальная комплектация M Sport. Салон кожа Merino.',
    'Астана, ул. Туран', 'Астана', '+7 701 777 09 90',
    'https://images.unsplash.com/photo-1503736334956-4c8f8e92946d?w=800',
    ARRAY['https://images.unsplash.com/photo-1503736334956-4c8f8e92946d?w=800'],
    true
),
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'Tesla', 'Model 3 Long Range', 2023, 29800000, 9000, 0.0, 'automatic', 'sedan', 'electric', 'awd',
    'Красный мультилейер', 'new', 'Официальная поставка, гарантия 4 года.',
    'Алматы, ТРЦ Dostyk Plaza', 'Алматы', '+7 778 003 33 22',
    'https://images.unsplash.com/photo-1502877338535-766e1452684a?w=800',
    ARRAY['https://images.unsplash.com/photo-1502877338535-766e1452684a?w=800'],
    true
),
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'Lexus', 'RX 350 Signature', 2020, 26500000, 52000, 3.5, 'automatic', 'suv', 'petrol', 'awd',
    'Чёрный оникс', 'used', 'Обслужен у официального дилера, без ДТП.',
    'Астана, пр. Кабанбай батыра', 'Астана', '+7 775 455 77 33',
    'https://images.unsplash.com/photo-1549921296-3ecf9c6f3b9e?w=800',
    ARRAY['https://images.unsplash.com/photo-1549921296-3ecf9c6f3b9e?w=800'],
    false
),
(
    'a1b2c3d4-e5f6-7890-abcd-ef1234567890',
    'Hyundai', 'Solaris Comfort', 2019, 6300000, 68000, 1.6, 'automatic', 'sedan', 'petrol', 'fwd',
    'Синий океан', 'used', 'Отличный городской автомобиль. Один владелец.',
    'Шымкент, ул. Рыскулова', 'Шымкент', '+7 702 211 88 55',
    'https://images.unsplash.com/photo-1521737604893-d14cc237f11d?w=800',
    ARRAY['https://images.unsplash.com/photo-1521737604893-d14cc237f11d?w=800'],
    false
)
ON CONFLICT DO NOTHING;

-- ============================================
-- VERIFICATION
-- ============================================
SELECT 'База данных успешно инициализирована!' as status;
SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' ORDER BY table_name;
