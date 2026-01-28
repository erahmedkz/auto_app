/**
 * Database Seed - Начальные данные
 * =================================
 * Создание тестовых данных для разработки
 */

const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

// Демо данные
const demoUsers = [
    {
        email: 'demo@automarket.kz',
        password: 'DemoPass123!',
        name: 'Демо',
        surname: 'Пользователь',
        phone: '+7 700 000 00 00',
        city: 'Алматы',
        isVerified: true,
    },
    {
        email: 'dealer@automarket.kz',
        password: 'DealerPass123!',
        name: 'Автосалон',
        surname: 'Премиум',
        phone: '+7 700 111 11 11',
        city: 'Астана',
        isDealer: true,
        dealerName: 'Премиум Авто',
        isVerified: true,
    },
];

const demoCars = [
    {
        brand: 'Toyota',
        model: 'Camry',
        year: 2021,
        price: 15000000,
        mileage: 42000,
        engineVolume: 2.5,
        transmission: 'automatic',
        bodyType: 'sedan',
        fuelType: 'petrol',
        driveType: 'fwd',
        color: 'Белый',
        condition: 'used',
        description: 'Отличный автомобиль в идеальном состоянии. Один владелец, полная история обслуживания в официальном сервисе. Не бита, не крашена.',
        city: 'Алматы',
        phoneNumber: '+7 700 000 00 00',
        mainImageUrl: 'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=800',
        imageUrls: [
            'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=800',
            'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?w=800',
        ],
        owners: 1,
        hasAccident: false,
        isExchangePossible: true,
        isCreditPossible: true,
    },
    {
        brand: 'BMW',
        model: 'X5',
        year: 2022,
        price: 35000000,
        mileage: 25000,
        engineVolume: 3.0,
        transmission: 'automatic',
        bodyType: 'suv',
        fuelType: 'diesel',
        driveType: 'awd',
        color: 'Черный',
        condition: 'used',
        description: 'Премиальный внедорожник в максимальной комплектации. M-пакет, панорамная крыша, премиум аудиосистема.',
        city: 'Астана',
        phoneNumber: '+7 700 111 11 11',
        mainImageUrl: 'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=800',
        imageUrls: [
            'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=800',
        ],
        owners: 1,
        hasAccident: false,
        isFeatured: true,
    },
    {
        brand: 'Mercedes-Benz',
        model: 'E-Class',
        year: 2020,
        price: 28000000,
        mileage: 55000,
        engineVolume: 2.0,
        transmission: 'automatic',
        bodyType: 'sedan',
        fuelType: 'petrol',
        driveType: 'rwd',
        color: 'Серебристый',
        condition: 'used',
        description: 'Классический бизнес-седан. AMG комплектация, кожаный салон, все опции.',
        city: 'Алматы',
        phoneNumber: '+7 700 222 22 22',
        mainImageUrl: 'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?w=800',
        imageUrls: [],
        owners: 2,
    },
    {
        brand: 'Hyundai',
        model: 'Tucson',
        year: 2023,
        price: 18500000,
        mileage: 12000,
        engineVolume: 2.0,
        transmission: 'automatic',
        bodyType: 'crossover',
        fuelType: 'petrol',
        driveType: 'awd',
        color: 'Синий',
        condition: 'used',
        description: 'Практически новый кроссовер. Гарантия от производителя до 2026 года.',
        city: 'Шымкент',
        phoneNumber: '+7 700 333 33 33',
        mainImageUrl: 'https://images.unsplash.com/photo-1583121274602-3e2820c69888?w=800',
        imageUrls: [],
        owners: 1,
        hasAccident: false,
        isCreditPossible: true,
    },
    {
        brand: 'Kia',
        model: 'K5',
        year: 2021,
        price: 13500000,
        mileage: 38000,
        engineVolume: 2.0,
        transmission: 'automatic',
        bodyType: 'sedan',
        fuelType: 'petrol',
        driveType: 'fwd',
        color: 'Красный',
        condition: 'used',
        description: 'Стильный седан в отличном состоянии. Полный фарш, все опции включены.',
        city: 'Караганда',
        phoneNumber: '+7 700 444 44 44',
        mainImageUrl: 'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?w=800',
        imageUrls: [],
        owners: 1,
    },
    {
        brand: 'Lexus',
        model: 'RX 350',
        year: 2019,
        price: 32000000,
        mileage: 68000,
        engineVolume: 3.5,
        transmission: 'automatic',
        bodyType: 'suv',
        fuelType: 'petrol',
        driveType: 'awd',
        color: 'Белый перламутр',
        condition: 'used',
        description: 'Надежный люксовый кроссовер. Регулярное обслуживание, все документы.',
        city: 'Алматы',
        phoneNumber: '+7 700 555 55 55',
        mainImageUrl: 'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=800',
        imageUrls: [],
        owners: 2,
        isFeatured: true,
    },
];

async function main() {
    console.log('🌱 Starting database seed...');

    // Очистка существующих данных
    console.log('🧹 Cleaning existing data...');
    await prisma.message.deleteMany();
    await prisma.chatParticipant.deleteMany();
    await prisma.chat.deleteMany();
    await prisma.favorite.deleteMany();
    await prisma.car.deleteMany();
    await prisma.savedSearch.deleteMany();
    await prisma.refreshToken.deleteMany();
    await prisma.user.deleteMany();

    // Создание пользователей
    console.log('👤 Creating users...');
    const createdUsers = [];
    for (const userData of demoUsers) {
        const passwordHash = await bcrypt.hash(userData.password, 12);
        const user = await prisma.user.create({
            data: {
                email: userData.email,
                passwordHash,
                name: userData.name,
                surname: userData.surname,
                phone: userData.phone,
                city: userData.city,
                isVerified: userData.isVerified || false,
                isDealer: userData.isDealer || false,
                dealerName: userData.dealerName,
            },
        });
        createdUsers.push(user);
        console.log(`  ✅ Created user: ${user.email}`);
    }

    // Создание автомобилей
    console.log('🚗 Creating cars...');
    for (let i = 0; i < demoCars.length; i++) {
        const carData = demoCars[i];
        const userId = createdUsers[i % createdUsers.length].id;

        const car = await prisma.car.create({
            data: {
                userId,
                brand: carData.brand,
                model: carData.model,
                year: carData.year,
                price: carData.price,
                mileage: carData.mileage,
                engineVolume: carData.engineVolume,
                transmission: carData.transmission,
                bodyType: carData.bodyType,
                fuelType: carData.fuelType,
                driveType: carData.driveType,
                color: carData.color,
                condition: carData.condition,
                description: carData.description,
                city: carData.city,
                phoneNumber: carData.phoneNumber,
                mainImageUrl: carData.mainImageUrl,
                imageUrls: carData.imageUrls || [],
                owners: carData.owners,
                hasAccident: carData.hasAccident || false,
                isExchangePossible: carData.isExchangePossible || false,
                isCreditPossible: carData.isCreditPossible || false,
                isFeatured: carData.isFeatured || false,
            },
        });
        console.log(`  ✅ Created car: ${car.brand} ${car.model} (${car.year})`);
    }

    console.log('✨ Seed completed successfully!');
    console.log(`   - Users: ${demoUsers.length}`);
    console.log(`   - Cars: ${demoCars.length}`);
}

main()
    .catch((e) => {
        console.error('❌ Seed error:', e);
        process.exit(1);
    })
    .finally(async () => {
        await prisma.$disconnect();
    });
