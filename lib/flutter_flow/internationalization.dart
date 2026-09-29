import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLocaleStorageKey = '__locale_key__';

class FFLocalizations {
  FFLocalizations(this.locale);

  final Locale locale;

  static FFLocalizations of(BuildContext context) =>
      Localizations.of<FFLocalizations>(context, FFLocalizations)!;

  static List<String> languages() => ['en', 'sw'];

  static late SharedPreferences _prefs;
  static Future initialize() async =>
      _prefs = await SharedPreferences.getInstance();
  static Future storeLocale(String locale) =>
      _prefs.setString(_kLocaleStorageKey, locale);
  static Locale? getStoredLocale() {
    final locale = _prefs.getString(_kLocaleStorageKey);
    return locale != null && locale.isNotEmpty ? createLocale(locale) : null;
  }

  String get languageCode => locale.toString();
  String? get languageShortCode =>
      _languagesWithShortCode.contains(locale.toString())
          ? '${locale.toString()}_short'
          : null;
  int get languageIndex => languages().contains(languageCode)
      ? languages().indexOf(languageCode)
      : 0;

  String getText(String key) =>
      (kTranslationsMap[key] ?? {})[locale.toString()] ?? '';

  String getVariableText({
    String? enText = '',
    String? swText = '',
  }) =>
      [enText, swText][languageIndex] ?? '';

  static const Set<String> _languagesWithShortCode = {
    'ar',
    'az',
    'ca',
    'cs',
    'da',
    'de',
    'dv',
    'en',
    'es',
    'et',
    'fi',
    'fr',
    'gr',
    'he',
    'hi',
    'hu',
    'it',
    'km',
    'ku',
    'mn',
    'ms',
    'no',
    'pt',
    'ro',
    'ru',
    'rw',
    'sv',
    'th',
    'uk',
    'vi',
  };
}

/// Used if the locale is not supported by GlobalMaterialLocalizations.
class FallbackMaterialLocalizationDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationDelegate();

  @override
  bool isSupported(Locale locale) => _isSupportedLocale(locale);

  @override
  Future<MaterialLocalizations> load(Locale locale) async =>
      SynchronousFuture<MaterialLocalizations>(
        const DefaultMaterialLocalizations(),
      );

  @override
  bool shouldReload(FallbackMaterialLocalizationDelegate old) => false;
}

/// Used if the locale is not supported by GlobalCupertinoLocalizations.
class FallbackCupertinoLocalizationDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationDelegate();

  @override
  bool isSupported(Locale locale) => _isSupportedLocale(locale);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      SynchronousFuture<CupertinoLocalizations>(
        const DefaultCupertinoLocalizations(),
      );

  @override
  bool shouldReload(FallbackCupertinoLocalizationDelegate old) => false;
}

class FFLocalizationsDelegate extends LocalizationsDelegate<FFLocalizations> {
  const FFLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => _isSupportedLocale(locale);

  @override
  Future<FFLocalizations> load(Locale locale) =>
      SynchronousFuture<FFLocalizations>(FFLocalizations(locale));

  @override
  bool shouldReload(FFLocalizationsDelegate old) => false;
}

Locale createLocale(String language) => language.contains('_')
    ? Locale.fromSubtags(
        languageCode: language.split('_').first,
        scriptCode: language.split('_').last,
      )
    : Locale(language);

bool _isSupportedLocale(Locale locale) {
  final language = locale.toString();
  return FFLocalizations.languages().contains(
    language.endsWith('_')
        ? language.substring(0, language.length - 1)
        : language,
  );
}

final kTranslationsMap = <Map<String, Map<String, String>>>[
  // HomePage
  {
    'az5dy63v': {
      'en': 'HomePage',
      'sw': '',
    },
  },
  // onsplash
  {
    'x4kctgtn': {
      'en': 'splash',
      'sw': '',
    },
  },
  // pilot
  {
    'kaid63ds': {
      'en': 'Page Title',
      'sw': '',
    },
    'tacmyhn3': {
      'en': 'Home',
      'sw': '',
    },
  },
  // completeProfile
  {
    'r7wsqi7y': {
      'en': 'Home',
      'sw': '',
    },
  },
  // Authentication
  {
    'mgca7n03': {
      'en': 'Home',
      'sw': '',
    },
  },
  // Miscellaneous
  {
    'kl2juyvm': {
      'en': '',
      'sw': '',
    },
    'ys9ult9g': {
      'en': '',
      'sw': '',
    },
    'gdt52zhu': {
      'en': '',
      'sw': '',
    },
    '0lbhahuw': {
      'en': '',
      'sw': '',
    },
    '8vq5oweu': {
      'en': '',
      'sw': '',
    },
    '2ov80fv1': {
      'en': '',
      'sw': '',
    },
    'y5gtra4o': {
      'en': '',
      'sw': '',
    },
    '96wmp0f2': {
      'en': '',
      'sw': '',
    },
    'hl9mcnw9': {
      'en': '',
      'sw': '',
    },
    'ic2hsoa5': {
      'en': '',
      'sw': '',
    },
    '4g5n1w61': {
      'en': '',
      'sw': '',
    },
    'r0f5dahs': {
      'en': '',
      'sw': '',
    },
    'j1eutils': {
      'en': '',
      'sw': '',
    },
    'vnzgjbry': {
      'en': '',
      'sw': '',
    },
    'w5i85w09': {
      'en': '',
      'sw': '',
    },
    '4l2256vk': {
      'en': '',
      'sw': '',
    },
    'bykfomsb': {
      'en': '',
      'sw': '',
    },
    'ptlll3kx': {
      'en': '',
      'sw': '',
    },
    'fjwrummr': {
      'en': '',
      'sw': '',
    },
    'a80434cv': {
      'en': '',
      'sw': '',
    },
    'joogc6wf': {
      'en': '',
      'sw': '',
    },
    'snaiwobr': {
      'en': '',
      'sw': '',
    },
    'umibkk38': {
      'en': '',
      'sw': '',
    },
    'pvx7rcg0': {
      'en': '',
      'sw': '',
    },
    'jbrw01ze': {
      'en': '',
      'sw': '',
    },
    'narktyzx': {
      'en': '',
      'sw': '',
    },
    'c2q4h2gp': {
      'en': '',
      'sw': '',
    },
  },
].reduce((a, b) => a..addAll(b));
