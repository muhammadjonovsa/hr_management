import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../ui/core/design_system.dart';

enum AppLocale {
  uz('uz', "O'zbekcha"),
  ru('ru', 'Русский'),
  en('en', 'English');

  const AppLocale(this.code, this.label);

  final String code;
  final String label;

  static AppLocale fromCode(String? code) {
    switch (code) {
      case 'ru':
        return AppLocale.ru;
      case 'en':
        return AppLocale.en;
      default:
        return AppLocale.uz;
    }
  }
}

class AppSettings extends ChangeNotifier {
  AppSettings._();

  static final AppSettings instance = AppSettings._();

  static const _kThemeMode = 'settings.themeMode';
  static const _kLocale = 'settings.locale';

  ThemeMode _themeMode = ThemeMode.light;
  AppLocale _locale = AppLocale.uz;

  ThemeMode get themeMode => _themeMode;
  AppLocale get locale => _locale;
  bool get isDark =>
      _themeMode == ThemeMode.dark ||
      (_themeMode == ThemeMode.system &&
          WidgetsBinding.instance.platformDispatcher.platformBrightness ==
              Brightness.dark);

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_kThemeMode);
    _themeMode = themeIndex != null && themeIndex >= 0 && themeIndex <= 2
        ? ThemeMode.values[themeIndex]
        : ThemeMode.light;
    _locale = AppLocale.fromCode(prefs.getString(_kLocale));
    _apply();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _apply();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kThemeMode, mode.index);
  }

  Future<void> setLocale(AppLocale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    _apply();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocale, locale.code);
  }

  Future<void> reset() async {
    _themeMode = ThemeMode.light;
    _locale = AppLocale.uz;
    _apply();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kThemeMode);
    await prefs.remove(_kLocale);
  }

  void _apply() {
    AppDesign.dark = isDark;
    S.locale = _locale;
  }
}

class S {
  static AppLocale locale = AppLocale.uz;

  static String t(String key) => _lookup(key);

  static String f(String key, [List<Object?> args = const []]) {
    var text = _lookup(key);
    for (var i = 0; i < args.length; i++) {
      text = text.replaceFirst('{$i}', args[i].toString());
    }
    return text;
  }

  static String _lookup(String key) {
    final entry = _dict[key];
    if (entry == null) return key;
    return entry[locale] ?? key;
  }

  static final Map<String, Map<AppLocale, String>> _dict = {
    // ============ Umumiy / Common ============
    'Ха': {
      AppLocale.ru: 'Да',
      AppLocale.en: 'Yes',
    },
    'Йўқ': {
      AppLocale.ru: 'Нет',
      AppLocale.en: 'No',
    },
    'Сақлаш': {
      AppLocale.ru: 'Сохранить',
      AppLocale.en: 'Save',
    },
    'Бекор қилиш': {
      AppLocale.ru: 'Отмена',
      AppLocale.en: 'Cancel',
    },
    'Рўйхат': {
      AppLocale.ru: 'Список',
      AppLocale.en: 'List',
    },
    'Қўшиш': {
      AppLocale.ru: 'Добавить',
      AppLocale.en: 'Add',
    },
    'Ўчириш': {
      AppLocale.ru: 'Удалить',
      AppLocale.en: 'Delete',
    },
    'Хатолик': {
      AppLocale.ru: 'Ошибка',
      AppLocale.en: 'Error',
    },
    'Маълумот топилмади': {
      AppLocale.ru: 'Данные не найдены',
      AppLocale.en: 'No data found',
    },
    'Қидириш': {
      AppLocale.ru: 'Поиск',
      AppLocale.en: 'Search',
    },
    'Ҳужжатлар': {
      AppLocale.ru: 'Документы',
      AppLocale.en: 'Documents',
    },
    'Барчаси': {
      AppLocale.ru: 'Все',
      AppLocale.en: 'All',
    },
    'Ҳақиқатан ҳам': {
      AppLocale.ru: 'Действительно',
      AppLocale.en: 'Really',
    },
    'Тасдиқлаш': {
      AppLocale.ru: 'Подтвердить',
      AppLocale.en: 'Confirm',
    },
    'Янгилаш': {
      AppLocale.ru: 'Обновить',
      AppLocale.en: 'Refresh',
    },
    'Орқага': {
      AppLocale.ru: 'Назад',
      AppLocale.en: 'Back',
    },
    'Таҳрирлаш': {
      AppLocale.ru: 'Редактировать',
      AppLocale.en: 'Edit',
    },
    'Кўриш': {
      AppLocale.ru: 'Просмотр',
      AppLocale.en: 'View',
    },
    'Бундай ҳаракатни бажариш учун рухсат йўқ': {
      AppLocale.ru: 'Нет доступа для выполнения этого действия',
      AppLocale.en: 'No permission to perform this action',
    },
    'Бундай ҳаракатни бажариш учун рухсат йўқ.' : {
      AppLocale.ru: 'Нет доступа для выполнения этого действия.',
      AppLocale.en: 'No permission to perform this action.',
    },
    'Сервер билан боғланишда хатолик': {
      AppLocale.ru: 'Ошибка связи с сервером',
      AppLocale.en: 'Server connection error',
    },
    'Файл танланмаган': {
      AppLocale.ru: 'Файл не выбран',
      AppLocale.en: 'No file selected',
    },
    'Файл танлаш ва юклаш': {
      AppLocale.ru: 'Выбрать и загрузить файл',
      AppLocale.en: 'Choose and upload file',
    },
    'Юклаш': {
      AppLocale.ru: 'Загрузить',
      AppLocale.en: 'Upload',
    },
    'Янги ҳужжат қўшиш': {
      AppLocale.ru: 'Добавить новый документ',
      AppLocale.en: 'Add new document',
    },

    // ============ Кириш / Login ============
    'HR Management System': {
      AppLocale.ru: 'HR Management System',
      AppLocale.en: 'HR Management System',
    },
    'Рўйхатдан ўтиш': {
      AppLocale.ru: 'Регистрация',
      AppLocale.en: 'Sign up',
    },
    'Кириш': {
      AppLocale.ru: 'Вход',
      AppLocale.en: 'Sign in',
    },
    'ФИО': {
      AppLocale.ru: 'ФИО',
      AppLocale.en: 'Full name',
    },
    'Email': {
      AppLocale.ru: 'Email',
      AppLocale.en: 'Email',
    },
    'Пароль': {
      AppLocale.ru: 'Пароль',
      AppLocale.en: 'Password',
    },
    'Email ёки парол нотўғри': {
      AppLocale.ru: 'Неверный email или пароль',
      AppLocale.en: 'Invalid email or password',
    },
    'Аккаунтингиз борми? Кириш': {
      AppLocale.ru: 'Есть аккаунт? Войти',
      AppLocale.en: 'Have an account? Sign in',
    },
    'Аккаунтингиз йўқми? Рўйхатдан ўтиш': {
      AppLocale.ru: 'Нет аккаунта? Зарегистрироваться',
      AppLocale.en: 'No account? Sign up',
    },
    'Тизимдан чиқиш': {
      AppLocale.ru: 'Выход из системы',
      AppLocale.en: 'Log out',
    },
    'Ҳақиқатан ҳам тизимдан чиқмоқчимисиз?': {
      AppLocale.ru: 'Вы действительно хотите выйти из системы?',
      AppLocale.en: 'Do you really want to log out?',
    },
    'Chiqish': {
      AppLocale.ru: 'Выйти',
      AppLocale.en: 'Log out',
    },

    // ============ Меню / Nav ============
    'Ходимлар': {
      AppLocale.ru: 'Сотрудники',
      AppLocale.en: 'Employees',
    },
    'Ходим қўшиш': {
      AppLocale.ru: 'Добавить сотрудника',
      AppLocale.en: 'Add employee',
    },
    'Ходимни ўчириш': {
      AppLocale.ru: 'Удалить сотрудника',
      AppLocale.en: 'Remove employee',
    },
    'Меҳнат таътили': {
      AppLocale.ru: 'Отпуск',
      AppLocale.en: 'Vacation',
    },
    'Нафақа': {
      AppLocale.ru: 'Пенсия',
      AppLocale.en: 'Pension',
    },
    'Штат': {
      AppLocale.ru: 'Штат',
      AppLocale.en: 'Staff',
    },
    'Касаллик тарихи': {
      AppLocale.ru: 'История болезни',
      AppLocale.en: 'Medical history',
    },
    'Мукофот': {
      AppLocale.ru: 'Награда',
      AppLocale.en: 'Award',
    },
    'Ҳисобот': {
      AppLocale.ru: 'Отчёт',
      AppLocale.en: 'Report',
    },
    'Интизомий жазо': {
      AppLocale.ru: 'Дисциплинарное взыскание',
      AppLocale.en: 'Disciplinary action',
    },
    'Ечиш': {
      AppLocale.ru: 'Снять',
      AppLocale.en: 'Remove',
    },

    // ============ Дашборд / Dashboard ============
    'Бошқарув панели': {
      AppLocale.ru: 'Панель управления',
      AppLocale.en: 'Dashboard',
    },
    'Жами ходимлар': {
      AppLocale.ru: 'Всего сотрудников',
      AppLocale.en: 'Total employees',
    },
    'Бўлимлар сони': {
      AppLocale.ru: 'Количество отделов',
      AppLocale.en: 'Number of departments',
    },
    'Актив': {
      AppLocale.ru: 'Активен',
      AppLocale.en: 'Active',
    },
    'Меҳнат таътилида': {
      AppLocale.ru: 'В отпуске',
      AppLocale.en: 'On vacation',
    },
    'Касалликда': {
      AppLocale.ru: 'На больничном',
      AppLocale.en: 'On sick leave',
    },
    'Нафақада': {
      AppLocale.ru: 'На пенсии',
      AppLocale.en: 'Retired',
    },
    'Ишдан бўшатилган': {
      AppLocale.ru: 'Уволен',
      AppLocale.en: 'Dismissed',
    },
    'Яқинлашиб келаётган таътиллар': {
      AppLocale.ru: 'Ближайшие отпуска',
      AppLocale.en: 'Upcoming vacations',
    },
    'Яқинлашиб келаётган таътиллар мавжуд эмас': {
      AppLocale.ru: 'Ближайших отпусков нет',
      AppLocale.en: 'No upcoming vacations',
    },
    'Охирги таътиллар': {
      AppLocale.ru: 'Последние отпуска',
      AppLocale.en: 'Recent vacations',
    },
    'Охирги таътиллар мавжуд эмас': {
      AppLocale.ru: 'Последних отпусков нет',
      AppLocale.en: 'No recent vacations',
    },
    'Таътил қолдиқлари': {
      AppLocale.ru: 'Остатки отпуска',
      AppLocale.en: 'Vacation balances',
    },
    'Таътил қолдиқлари мавжуд эмас': {
      AppLocale.ru: 'Остатков отпуска нет',
      AppLocale.en: 'No vacation balances',
    },

    // ============ Настройки / Settings ============
    'Созламалар': {
      AppLocale.ru: 'Настройки',
      AppLocale.en: 'Settings',
    },
    'Ташқи кўриниш': {
      AppLocale.ru: 'Оформление',
      AppLocale.en: 'Appearance',
    },
    'Мавзу': {
      AppLocale.ru: 'Тема',
      AppLocale.en: 'Theme',
    },
    'Ёруғ мавзу': {
      AppLocale.ru: 'Светлая тема',
      AppLocale.en: 'Light theme',
    },
    'Қоронғу мавзу': {
      AppLocale.ru: 'Тёмная тема',
      AppLocale.en: 'Dark theme',
    },
    'Тизим билан': {
      AppLocale.ru: 'Как в системе',
      AppLocale.en: 'Follow system',
    },
    'Тил': {
      AppLocale.ru: 'Язык',
      AppLocale.en: 'Language',
    },
    'Асл тилга қайтариш': {
      AppLocale.ru: 'Вернуть исходный язык',
      AppLocale.en: 'Reset to original language',
    },
    'Барча созламаларни асл ҳолатига қайтариш': {
      AppLocale.ru: 'Сбросить все настройки',
      AppLocale.en: 'Reset all settings',
    },
    'Барча созламалар асл ҳолатига қайтарилади. Давом этиш?' : {
      AppLocale.ru: 'Все настройки будут сброшены. Продолжить?',
      AppLocale.en: 'All settings will be reset. Continue?',
    },
    'Илова маълумотлари': {
      AppLocale.ru: 'О приложении',
      AppLocale.en: 'About',
    },
    'Илова версияси': {
      AppLocale.ru: 'Версия приложения',
      AppLocale.en: 'App version',
    },
    'Созламалар сақланди': {
      AppLocale.ru: 'Настройки сохранены',
      AppLocale.en: 'Settings saved',
    },
  };
}
