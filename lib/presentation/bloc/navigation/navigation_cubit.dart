import 'package:flutter_bloc/flutter_bloc.dart';

class NavigationState {
  final int tabIndex;
  final String currentScreen;
  final dynamic arguments;

  NavigationState({
    required this.tabIndex,
    required this.currentScreen,
    this.arguments,
  });

  NavigationState copyWith({
    int? tabIndex,
    String? currentScreen,
    dynamic arguments,
  }) {
    return NavigationState(
      tabIndex: tabIndex ?? this.tabIndex,
      currentScreen: currentScreen ?? this.currentScreen,
      arguments: arguments ?? this.arguments,
    );
  }
}

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit() : super(NavigationState(tabIndex: 0, currentScreen: 'home'));

  void setTab(int index) {
    String screen = 'home';
    switch (index) {
      case 0:
        screen = 'home';
        break;
      case 1:
        screen = 'datenow';
        break;
      case 2:
        screen = 'admirers';
        break;
      case 3:
        screen = 'chatlist';
        break;
      case 4:
        screen = 'events';
        break;
    }
    emit(NavigationState(tabIndex: index, currentScreen: screen));
  }

  void navigateTo(String screen, {dynamic arguments}) {
    emit(state.copyWith(
      currentScreen: screen,
      arguments: arguments,
    ));
  }

  void goBack() {
    // Basic back routing
    final List<String> sidebarScreens = [
      'edit_profile',
      'my_profile',
      'boosts_coins',
      'premium',
      'preferences',
      'privacy_safety',
      'help_support',
      'settings',
    ];

    if (sidebarScreens.contains(state.currentScreen)) {
      setTab(state.tabIndex);
    } else if (state.currentScreen == 'profile_detail' || state.currentScreen == 'notifications') {
      setTab(state.tabIndex);
    } else if (state.currentScreen == 'chat_conversation') {
      navigateTo('chatlist');
    } else if (state.currentScreen == 'compliment_ideas') {
      navigateTo('profile_detail', arguments: state.arguments);
    } else {
      setTab(0);
    }
  }
}
