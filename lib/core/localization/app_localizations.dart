import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('ru'),
    Locale('kk'),
    Locale('en'),
  ];

  // Translations
  static final Map<String, Map<String, String>> _localizedValues = {
    'ru': {
      // Common
      'app_name': 'Auto Marketplace',
      'loading': 'Загрузка...',
      'error': 'Ошибка',
      'retry': 'Повторить',
      'cancel': 'Отмена',
      'save': 'Сохранить',
      'delete': 'Удалить',
      'edit': 'Редактировать',
      'share': 'Поделиться',
      'search': 'Поиск',
      'filter': 'Фильтр',
      'sort': 'Сортировка',
      'apply': 'Применить',
      'reset': 'Сбросить',
      'yes': 'Да',
      'no': 'Нет',
      'ok': 'OK',
      'close': 'Закрыть',
      'back': 'Назад',
      'next': 'Далее',
      'finish': 'Завершить',
      'skip': 'Пропустить',
      'done': 'Готово',
      'all': 'Все',
      'new': 'Новый',
      'used': 'Б/У',
      'select': 'Выбрать',
      'view_all': 'Смотреть все',
      
      // Auth
      'login': 'Вход',
      'register': 'Регистрация',
      'logout': 'Выйти',
      'email': 'Email',
      'password': 'Пароль',
      'confirm_password': 'Подтвердите пароль',
      'forgot_password': 'Забыли пароль?',
      'reset_password': 'Восстановить пароль',
      'phone': 'Телефон',
      'name': 'Имя',
      'surname': 'Фамилия',
      'full_name': 'Полное имя',
      'or_continue_with': 'Или продолжить с',
      'already_have_account': 'Уже есть аккаунт?',
      'dont_have_account': 'Нет аккаунта?',
      'create_account': 'Создать аккаунт',
      'sign_in_google': 'Войти через Google',
      'sign_in_apple': 'Войти через Apple',
      
      // Navigation
      'home': 'Главная',
      'search_nav': 'Поиск',
      'add': 'Добавить',
      'favorites': 'Избранное',
      'profile': 'Профиль',
      'chats': 'Чаты',
      'settings': 'Настройки',
      
      // Home Screen
      'popular_cars': 'Популярные автомобили',
      'recent_listings': 'Недавние объявления',
      'recommended': 'Рекомендуемые',
      'nearby': 'Рядом с вами',
      'special_offers': 'Специальные предложения',
      
      // Car Details
      'car_details': 'Детали автомобиля',
      'brand': 'Марка',
      'model': 'Модель',
      'year': 'Год',
      'mileage': 'Пробег',
      'engine': 'Двигатель',
      'transmission': 'КПП',
      'fuel_type': 'Топливо',
      'body_type': 'Кузов',
      'color': 'Цвет',
      'drive_type': 'Привод',
      'condition': 'Состояние',
      'price': 'Цена',
      'description': 'Описание',
      'features': 'Особенности',
      'location': 'Местоположение',
      'seller': 'Продавец',
      'contact_seller': 'Связаться с продавцом',
      'call': 'Позвонить',
      'message': 'Написать',
      'view_on_map': 'Показать на карте',
      'add_to_favorites': 'В избранное',
      'remove_from_favorites': 'Удалить из избранного',
      'report_listing': 'Пожаловаться',
      'vin_code': 'VIN код',
      'license_plate': 'Гос. номер',
      'owners_count': 'Количество владельцев',
      'km': 'км',
      'liter': 'л',
      'hp': 'л.с.',
      
      // Add/Edit Car
      'add_car': 'Добавить автомобиль',
      'edit_car': 'Редактировать объявление',
      'car_info': 'Информация об автомобиле',
      'photos': 'Фотографии',
      'add_photos': 'Добавить фото',
      'main_photo': 'Главное фото',
      'additional_photos': 'Дополнительные фото',
      'contact_info': 'Контактная информация',
      'publish': 'Опубликовать',
      'save_draft': 'Сохранить черновик',
      'required_field': 'Обязательное поле',
      'select_brand': 'Выберите марку',
      'select_model': 'Выберите модель',
      'enter_year': 'Введите год',
      'enter_mileage': 'Введите пробег',
      'enter_price': 'Введите цену',
      'enter_description': 'Введите описание',
      'select_transmission': 'Выберите КПП',
      'select_fuel_type': 'Выберите тип топлива',
      'select_body_type': 'Выберите тип кузова',
      'select_drive_type': 'Выберите привод',
      'select_color': 'Выберите цвет',
      'select_condition': 'Выберите состояние',
      
      // Transmission Types
      'manual': 'Механика',
      'automatic': 'Автомат',
      'cvt': 'Вариатор',
      'robot': 'Робот',
      
      // Fuel Types
      'gasoline': 'Бензин',
      'diesel': 'Дизель',
      'hybrid': 'Гибрид',
      'electric': 'Электро',
      'gas': 'Газ',
      
      // Body Types
      'sedan': 'Седан',
      'hatchback': 'Хэтчбек',
      'suv': 'Внедорожник',
      'crossover': 'Кроссовер',
      'coupe': 'Купе',
      'minivan': 'Минивэн',
      'pickup': 'Пикап',
      'wagon': 'Универсал',
      'convertible': 'Кабриолет',
      
      // Drive Types
      'fwd': 'Передний',
      'rwd': 'Задний',
      'awd': 'Полный',
      '4wd': '4WD',
      
      // Colors
      'white': 'Белый',
      'black': 'Черный',
      'silver': 'Серебристый',
      'gray': 'Серый',
      'blue': 'Синий',
      'red': 'Красный',
      'green': 'Зеленый',
      'brown': 'Коричневый',
      'beige': 'Бежевый',
      'yellow': 'Желтый',
      'orange': 'Оранжевый',
      'purple': 'Фиолетовый',
      
      // Search & Filter
      'search_cars': 'Поиск автомобилей',
      'search_hint': 'Марка, модель или ключевое слово',
      'search_placeholder': 'Поиск автомобилей...',
      'price_range': 'Диапазон цен',
      'year_range': 'Год выпуска',
      'mileage_range': 'Пробег',
      'from': 'От',
      'to': 'До',
      'any': 'Любой',
      'sort_by': 'Сортировать по',
      'price_low_high': 'Цена: по возрастанию',
      'price_high_low': 'Цена: по убыванию',
      'date_newest': 'Дата: сначала новые',
      'date_oldest': 'Дата: сначала старые',
      'mileage_low_high': 'Пробег: по возрастанию',
      'year_new_old': 'Год: сначала новые',
      'no_results': 'Ничего не найдено',
      'try_different_filters': 'Попробуйте изменить параметры поиска',
      
      // Profile
      'my_profile': 'Мой профиль',
      'edit_profile': 'Редактировать профиль',
      'my_listings': 'Мои объявления',
      'saved_searches': 'Сохраненные поиски',
      'purchase_history': 'История покупок',
      'selling_history': 'История продаж',
      'notifications': 'Уведомления',
      'help': 'Помощь',
      'about': 'О приложении',
      'terms_conditions': 'Условия использования',
      'privacy_policy': 'Политика конфиденциальности',
      'rate_app': 'Оценить приложение',
      'share_app': 'Поделиться приложением',
      'contact_support': 'Связаться с поддержкой',
      'change_password': 'Изменить пароль',
      'verify_phone': 'Подтвердить телефон',
      'verify_email': 'Подтвердить email',
      'seller_rating': 'Рейтинг продавца',
      'member_since': 'На сайте с',
      'response_rate': 'Отвечает на',
      'response_time': 'Время ответа',
      'total_ads': 'Всего объявлений',
      'active_ads': 'Активные объявления',
      'sold_cars': 'Продано автомобилей',
      
      // Chat
      'chat': 'Чат',
      'type_message': 'Введите сообщение',
      'send': 'Отправить',
      'online': 'В сети',
      'offline': 'Не в сети',
      'typing': 'Печатает...',
      'delivered': 'Доставлено',
      'read': 'Прочитано',
      'yesterday': 'Вчера',
      'today': 'Сегодня',
      'no_messages': 'Нет сообщений',
      'start_conversation': 'Начните разговор',
      'delete_chat': 'Удалить чат',
      'block_user': 'Заблокировать пользователя',
      'unblock_user': 'Разблокировать пользователя',
      
      // Settings
      'general': 'Общие',
      'account': 'Аккаунт',
      'appearance': 'Внешний вид',
      'language': 'Язык',
      'theme': 'Тема',
      'light_theme': 'Светлая',
      'dark_theme': 'Темная',
      'system_theme': 'Системная',
      'push_notifications': 'Push-уведомления',
      'email_notifications': 'Email-уведомления',
      'sms_notifications': 'SMS-уведомления',
      'new_messages': 'Новые сообщения',
      'price_drops': 'Снижение цены',
      'new_listings': 'Новые объявления',
      'security': 'Безопасность',
      'biometric_auth': 'Биометрическая аутентификация',
      'face_id': 'Face ID',
      'touch_id': 'Touch ID',
      'fingerprint': 'Отпечаток пальца',
      'two_factor_auth': 'Двухфакторная аутентификация',
      'clear_cache': 'Очистить кэш',
      'clear_search_history': 'Очистить историю поиска',
      
      // Validation Messages
      'field_required': 'Это поле обязательно',
      'invalid_email': 'Неверный email',
      'invalid_phone': 'Неверный номер телефона',
      'password_too_short': 'Пароль слишком короткий',
      'passwords_not_match': 'Пароли не совпадают',
      'invalid_year': 'Неверный год',
      'invalid_price': 'Неверная цена',
      'invalid_mileage': 'Неверный пробег',
      'min_photos_required': 'Добавьте хотя бы одно фото',
      'max_photos_exceeded': 'Максимум 10 фотографий',
      
      // Success Messages
      'success': 'Успешно',
      'car_published': 'Объявление опубликовано',
      'car_updated': 'Объявление обновлено',
      'car_deleted': 'Объявление удалено',
      'profile_updated': 'Профиль обновлен',
      'password_changed': 'Пароль изменен',
      'message_sent': 'Сообщение отправлено',
      'saved_to_favorites': 'Добавлено в избранное',
      'removed_from_favorites': 'Удалено из избранного',
      
      // Error Messages
      'something_went_wrong': 'Что-то пошло не так',
      'network_error': 'Ошибка сети',
      'server_error': 'Ошибка сервера',
      'no_internet': 'Нет соединения с интернетом',
      'session_expired': 'Сессия истекла',
      'invalid_credentials': 'Неверные учетные данные',
      'user_not_found': 'Пользователь не найден',
      'email_already_exists': 'Email уже используется',
      'phone_already_exists': 'Телефон уже используется',
      'car_not_found': 'Автомобиль не найден',
      'permission_denied': 'Доступ запрещен',
    },
    'kk': {
      'app_name': 'Auto Marketplace',
      'loading': 'Жүктелуде...',
      'error': 'Қате',
      'home': 'Басты бет',
      'search': 'Іздеу',
      'search_nav': 'Іздеу',
      'add': 'Қосу',
      'favorites': 'Таңдаулылар',
      'profile': 'Профиль',
      'name': 'Аты',
      'phone': 'Телефон',
      'login': 'Кіру',
      'register': 'Тіркелу',
      'email': 'Email',
      'password': 'Құпия сөз',
      // Add more Kazakh translations
    },
    'en': {
      'app_name': 'Auto Marketplace',
      'loading': 'Loading...',
      'error': 'Error',
      'home': 'Home',
      'search': 'Search',
      'search_nav': 'Search',
      'add': 'Add',
      'favorites': 'Favorites',
      'profile': 'Profile',
      'name': 'Name',
      'phone': 'Phone',
      'login': 'Login',
      'register': 'Register',
      'email': 'Email',
      'password': 'Password',
      // Add more English translations
    },
  };

  String translate(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Convenience getters for common translations
  String get appName => translate('app_name');
  String get loading => translate('loading');
  String get error => translate('error');
  String get home => translate('home');
  String get search => translate('search');
  String get searchNav => translate('search_nav');
  String get add => translate('add');
  String get favorites => translate('favorites');
  String get profile => translate('profile');
  String get login => translate('login');
  String get register => translate('register');
  String get email => translate('email');
  String get password => translate('password');
  String get name => translate('name');
  String get phone => translate('phone');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['ru', 'kk', 'en'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
