import 'dart:ui';

/// Línguas da interface (AD-005).
const supportedLocales = [Locale('pt'), Locale('en')];

/// UI-02: na primeira abertura, usa a língua do sistema se for português ou
/// inglês; nos outros casos, português.
Locale initialLocale(Locale system) =>
    system.languageCode == 'en' ? const Locale('en') : const Locale('pt');
