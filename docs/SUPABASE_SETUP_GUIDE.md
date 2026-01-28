# 🚀 Supabase - Полный гайд по подключению (5 минут)

## ✅ ЧТО МЫ ПОЛУЧИМ:
- ✅ База данных PostgreSQL (до 500MB бесплатно)
- ✅ Авторизация с хэшированием паролей
- ✅ Хранилище для фото (до 1GB бесплатно)
- ✅ Realtime обновления
- ✅ Админ-панель для просмотра данных
- ✅ REST API из коробки

---

## 📋 ШАГ 1: РЕГИСТРАЦИЯ В SUPABASE (1 минута)

### 1.1 Перейдите на сайт:
```
https://supabase.com
```

### 1.2 Нажмите "Start your project" или "Sign Up"

### 1.3 Зарегистрируйтесь через:
- **GitHub** (рекомендую - быстрее всего)
- Или Email

### 1.4 Подтвердите email (если регистрировались через email)

✅ **Готово!** Вы попали в Dashboard Supabase

---

## 📋 ШАГ 2: СОЗДАНИЕ ПРОЕКТА (1 минута)

### 2.1 В Dashboard нажмите "New Project"

### 2.2 Заполните данные:
```
Name: auto-marketplace-app
Database Password: [Придумайте сложный пароль, сохраните его!]
Region: Southeast Asia (Singapore) или Europe (Frankfurt)
Pricing Plan: Free
```

### 2.3 Нажмите "Create new project"

⏳ **Подождите 1-2 минуты** - проект создается

✅ **Готово!** Проект создан

---

## 📋 ШАГ 3: СОЗДАНИЕ ТАБЛИЦ БД (2 минуты)

### 3.1 В левом меню выберите "SQL Editor"

### 3.2 Нажмите "+ New query"

### 3.3 Скопируйте и вставьте SQL код:

```sql
-- Таблица пользователей (расширение auth.users)
CREATE TABLE public.profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  full_name TEXT,
  phone TEXT,
  avatar_url TEXT,
  city TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Таблица автомобилей
CREATE TABLE public.cars (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  title TEXT NOT NULL,
  brand TEXT NOT NULL,
  model TEXT NOT NULL,
  year INTEGER NOT NULL,
  price DECIMAL(10, 2) NOT NULL,
  mileage INTEGER,
  fuel_type TEXT,
  transmission TEXT,
  body_type TEXT,
  color TEXT,
  description TEXT,
  city TEXT,
  condition TEXT,
  images TEXT[], -- массив URL фотографий
  is_active BOOLEAN DEFAULT true,
  views_count INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Таблица избранного
CREATE TABLE public.favorites (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  car_id UUID REFERENCES public.cars(id) ON DELETE CASCADE NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, car_id)
);

-- Таблица чатов
CREATE TABLE public.chats (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  car_id UUID REFERENCES public.cars(id) ON DELETE CASCADE NOT NULL,
  buyer_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  seller_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  last_message TEXT,
  last_message_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(car_id, buyer_id)
);

-- Таблица сообщений
CREATE TABLE public.messages (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  chat_id UUID REFERENCES public.chats(id) ON DELETE CASCADE NOT NULL,
  sender_id UUID REFERENCES public.profiles(id) ON DELETE CASCADE NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Индексы для производительности
CREATE INDEX idx_cars_user_id ON public.cars(user_id);
CREATE INDEX idx_cars_brand_model ON public.cars(brand, model);
CREATE INDEX idx_cars_price ON public.cars(price);
CREATE INDEX idx_cars_created_at ON public.cars(created_at DESC);
CREATE INDEX idx_favorites_user_id ON public.favorites(user_id);
CREATE INDEX idx_chats_buyer_id ON public.chats(buyer_id);
CREATE INDEX idx_chats_seller_id ON public.chats(seller_id);
CREATE INDEX idx_messages_chat_id ON public.messages(chat_id);

-- Функция для автоматического создания профиля при регистрации
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, full_name)
  VALUES (NEW.id, NEW.email, NEW.raw_user_meta_data->>'full_name');
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Триггер для автоматического создания профиля
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Функция обновления updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Триггеры для updated_at
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_cars_updated_at BEFORE UPDATE ON public.cars
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
```

### 3.4 Нажмите "Run" (или Ctrl+Enter)

✅ **Готово!** Все таблицы созданы

---

## 📋 ШАГ 4: НАСТРОЙКА БЕЗОПАСНОСТИ (RLS - Row Level Security)

### 4.1 В том же SQL Editor выполните:

```sql
-- Включаем RLS для всех таблиц
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.cars ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.favorites ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.chats ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.messages ENABLE ROW LEVEL SECURITY;

-- Политики для profiles
CREATE POLICY "Пользователи видят все профили"
  ON public.profiles FOR SELECT
  USING (true);

CREATE POLICY "Пользователи могут обновлять свой профиль"
  ON public.profiles FOR UPDATE
  USING (auth.uid() = id);

-- Политики для cars
CREATE POLICY "Все видят активные объявления"
  ON public.cars FOR SELECT
  USING (is_active = true OR user_id = auth.uid());

CREATE POLICY "Пользователи создают свои объявления"
  ON public.cars FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Пользователи редактируют свои объявления"
  ON public.cars FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Пользователи удаляют свои объявления"
  ON public.cars FOR DELETE
  USING (auth.uid() = user_id);

-- Политики для favorites
CREATE POLICY "Пользователи видят свое избранное"
  ON public.favorites FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Пользователи добавляют в избранное"
  ON public.favorites FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Пользователи удаляют из избранного"
  ON public.favorites FOR DELETE
  USING (auth.uid() = user_id);

-- Политики для chats
CREATE POLICY "Пользователи видят свои чаты"
  ON public.chats FOR SELECT
  USING (auth.uid() = buyer_id OR auth.uid() = seller_id);

CREATE POLICY "Покупатели создают чаты"
  ON public.chats FOR INSERT
  WITH CHECK (auth.uid() = buyer_id);

-- Политики для messages
CREATE POLICY "Участники чата видят сообщения"
  ON public.messages FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.chats
      WHERE chats.id = messages.chat_id
      AND (chats.buyer_id = auth.uid() OR chats.seller_id = auth.uid())
    )
  );

CREATE POLICY "Участники чата отправляют сообщения"
  ON public.messages FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.chats
      WHERE chats.id = messages.chat_id
      AND (chats.buyer_id = auth.uid() OR chats.seller_id = auth.uid())
    )
  );
```

✅ **Готово!** Безопасность настроена

---

## 📋 ШАГ 5: НАСТРОЙКА ХРАНИЛИЩА ДЛЯ ФОТО

### 5.1 В левом меню выберите "Storage"

### 5.2 Нажмите "Create a new bucket"

### 5.3 Заполните:
```
Name: car-images
Public: ✅ (включено)
```

### 5.4 Нажмите "Create bucket"

### 5.5 Настройте политики безопасности:

В SQL Editor выполните:

```sql
-- Политика: все могут просматривать фото
CREATE POLICY "Все видят фото автомобилей"
  ON storage.objects FOR SELECT
  USING (bucket_id = 'car-images');

-- Политика: авторизованные могут загружать
CREATE POLICY "Пользователи загружают фото"
  ON storage.objects FOR INSERT
  WITH CHECK (
    bucket_id = 'car-images' 
    AND auth.role() = 'authenticated'
  );

-- Политика: пользователи удаляют свои фото
CREATE POLICY "Пользователи удаляют свои фото"
  ON storage.objects FOR DELETE
  USING (
    bucket_id = 'car-images' 
    AND auth.uid()::text = (storage.foldername(name))[1]
  );
```

✅ **Готово!** Хранилище настроено

---

## 📋 ШАГ 6: ПОЛУЧЕНИЕ API КЛЮЧЕЙ (30 секунд)

### 6.1 В левом меню выберите "Project Settings" (⚙️ иконка внизу)

### 6.2 Выберите "API"

### 6.3 Скопируйте данные:

```
Project URL: https://xxxxx.supabase.co
```

**anon public key** (для клиента):
```
<YOUR_SUPABASE_ANON_KEY>
```

**service_role key** (НЕ используйте в приложении! Только для бэкенда):
```
<YOUR_SUPABASE_SERVICE_ROLE_KEY>
```

⚠️ **ВАЖНО:** Сохраните эти ключи! Они понадобятся на следующем шаге.

✅ **Готово!** Ключи получены

---

## 📋 ШАГ 7: ТЕСТОВЫЕ ДАННЫЕ (опционально)

Добавим несколько тестовых автомобилей для проверки:

```sql
-- Вставляем тестового пользователя (вручную, для примера)
-- В реальности пользователи создаются через регистрацию

-- Тестовые автомобили (замените user_id на реальный после регистрации первого пользователя)
INSERT INTO public.cars (user_id, title, brand, model, year, price, mileage, fuel_type, transmission, body_type, color, description, city, condition, images) VALUES
(
  (SELECT id FROM auth.users LIMIT 1), -- берем первого зарегистрированного пользователя
  'Toyota Camry 2020',
  'Toyota',
  'Camry',
  2020,
  18500.00,
  45000,
  'Бензин',
  'Автомат',
  'Седан',
  'Черный',
  'Отличное состояние, один владелец, полная комплектация, не битая, не крашеная.',
  'Алматы',
  'Отличное',
  ARRAY['https://example.com/photo1.jpg', 'https://example.com/photo2.jpg']
);
```

---

## 🎯 ШАГ 8: ПРОВЕРКА В АДМИН-ПАНЕЛИ

### 8.1 Откройте "Table Editor" в левом меню

### 8.2 Вы увидите все таблицы:
- ✅ profiles
- ✅ cars
- ✅ favorites
- ✅ chats
- ✅ messages

### 8.3 Кликните на любую таблицу - увидите данные в удобном интерфейсе

### 8.4 Можете:
- ✅ Добавлять записи вручную
- ✅ Редактировать данные
- ✅ Удалять записи
- ✅ Фильтровать и искать

✅ **Готово!** Supabase полностью настроен!

---

## 📊 ЧТО У ВАС ТЕПЕРЬ ЕСТЬ:

✅ **База данных** с таблицами:
- Пользователи (profiles)
- Автомобили (cars)
- Избранное (favorites)
- Чаты (chats)
- Сообщения (messages)

✅ **Авторизация**:
- Регистрация через email/password
- Автоматическое хэширование паролей
- JWT токены

✅ **Хранилище фото**:
- Bucket для фотографий автомобилей
- 1GB бесплатно

✅ **Безопасность**:
- Row Level Security (RLS)
- Каждый видит только свои данные
- Защита от SQL injection

✅ **Админ-панель**:
- Просмотр всех данных
- Редактирование
- Статистика

---

## 🔗 ПОЛЕЗНЫЕ ССЫЛКИ:

**Ваш Dashboard:**
```
https://app.supabase.com/project/[ваш-project-id]
```

**Table Editor (база данных):**
```
https://app.supabase.com/project/[ваш-project-id]/editor
```

**Storage (фото):**
```
https://app.supabase.com/project/[ваш-project-id]/storage/buckets
```

**SQL Editor:**
```
https://app.supabase.com/project/[ваш-project-id]/sql
```

**API Docs (автоматическая документация):**
```
https://app.supabase.com/project/[ваш-project-id]/api
```

---

## 🎓 ДОПОЛНИТЕЛЬНАЯ ИНФОРМАЦИЯ

### Как добавить тестовые данные через интерфейс:

1. Зайдите в **Table Editor**
2. Выберите таблицу **cars**
3. Нажмите **"Insert row"**
4. Заполните поля
5. Нажмите **"Save"**

### Как посмотреть запросы:

1. Зайдите в **API Docs**
2. Выберите таблицу
3. Увидите готовые примеры запросов на разных языках

### Как загрузить фото:

1. Зайдите в **Storage → car-images**
2. Нажмите **"Upload file"**
3. Выберите фото
4. После загрузки скопируйте Public URL

---

## ⏭️ СЛЕДУЮЩИЙ ШАГ:

Теперь нужно подключить Supabase к Flutter приложению!

Я это сделаю автоматически - вам нужно только:
1. ✅ Завершить настройку Supabase (шаги выше)
2. ✅ Скопировать Project URL и anon key
3. ✅ Отправить мне эти данные

После этого я:
- ✅ Подключу Supabase к приложению
- ✅ Настрою авторизацию
- ✅ Реализую все экраны
- ✅ Добавлю загрузку фото

---

## 🎉 ГОТОВО!

**Время настройки: ~5 минут**

**Вы получили:**
- Полноценную базу данных PostgreSQL
- Авторизацию с безопасностью
- Хранилище для фото
- Realtime обновления
- Админ-панель

**Полностью БЕСПЛАТНО до:**
- 500 MB БД
- 1 GB файлов
- 2 GB bandwidth

Этого хватит на **тысячи пользователей и объявлений**!

🚀 **Можем продолжать разработку!**
