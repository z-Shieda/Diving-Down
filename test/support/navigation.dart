import 'package:diving_down/ui/home_shell.dart';
import 'package:diving_down/ui/lobby_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// A barra de navegação visível: a inferior no Android, a lateral no Windows.
Finder navigationBar() {
  final bottom = find.byType(NavigationBar);
  return bottom.evaluate().isNotEmpty ? bottom : find.byType(NavigationRail);
}

/// A aba [tab] na barra de navegação visível.
Finder tabButton(HomeTab tab) {
  final bar = navigationBar();
  return bar.evaluate().single.widget is NavigationBar
      ? find.descendant(of: bar, matching: find.byType(NavigationDestination)).at(tab.index)
      : find.descendant(of: bar, matching: find.byType(Text)).at(tab.index);
}

/// Toca na aba [tab], sem esperar a tela (para telas que leem asset de verdade).
Future<void> tapTab(WidgetTester tester, HomeTab tab) => tester.tap(tabButton(tab));

/// Toca na aba [tab] da barra de navegação e espera a tela.
Future<void> openTab(WidgetTester tester, HomeTab tab) async {
  await tapTab(tester, tab);
  await tester.pumpAndSettle();
}

/// Abre as Configurações pela engrenagem: no pé da barra lateral no Windows,
/// no Início nos demais.
Future<void> openSettings(WidgetTester tester, {String tooltip = 'Configurações'}) async {
  if (!usesSideNavigation) await openTab(tester, HomeTab.home);
  await tester.tap(find.byTooltip(tooltip));
  await tester.pumpAndSettle();
}

/// Rola o Início até [finder] ficar à vista, como o usuário faria antes de tocar.
Future<void> scrollLobbyTo(WidgetTester tester, Finder finder) async {
  final scrollable = find.descendant(of: find.byType(LobbyPage), matching: find.byType(Scrollable)).first;
  await tester.scrollUntilVisible(finder, 100, scrollable: scrollable);
  await tester.pumpAndSettle();
}