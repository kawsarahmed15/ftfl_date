import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
import 'injection/locator.dart';
import 'domain/usecase/get_home_users.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_colors.dart';
import 'presentation/bloc/navigation/navigation_cubit.dart';
import 'presentation/bloc/home/home_bloc.dart';
import 'presentation/bloc/compliment/compliment_cubit.dart';
import 'presentation/bloc/chat/chat_cubit.dart';
import 'presentation/bloc/theme/theme_cubit.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/profile/profile_detail_screen.dart';
import 'presentation/screens/profile/compliment_ideas_screen.dart';
import 'presentation/screens/chat/chat_list_screen.dart';
import 'presentation/screens/chat/chat_conversation_screen.dart';
import 'presentation/screens/date/date_now_screen.dart';
import 'presentation/screens/admirers/admirers_screen.dart';
import 'presentation/screens/events/events_screen.dart';
import 'presentation/screens/notification/notifications_screen.dart';
import 'presentation/screens/settings/side_menu_drawer.dart';
import 'presentation/screens/settings/sidebar_screens.dart';
import 'presentation/widgets/bottom_nav.dart';

import 'core/services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupLocator();
  await locator<LocalStorageService>().init();
  runApp(const FTFLBirdsApp());
}

class FTFLBirdsApp extends StatelessWidget {
  const FTFLBirdsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NavigationCubit>(create: (context) => NavigationCubit()),
        BlocProvider<HomeBloc>(
          create: (context) => HomeBloc(getHomeUsers: locator<GetHomeUsers>()),
        ),
        BlocProvider<ComplimentCubit>(create: (context) => ComplimentCubit()),
        BlocProvider<ChatCubit>(create: (context) => ChatCubit()),
        BlocProvider<ThemeCubit>(
          create: (context) =>
              ThemeCubit(storageService: locator<LocalStorageService>()),
        ),
      ],
      child: BlocBuilder<ThemeCubit, bool>(
        builder: (context, isDark) {
          return MaterialApp(
            title: 'FTFL Birds',
            debugShowCheckedModeBanner: false,
            theme: isDark ? AppTheme.darkTheme : AppTheme.lightTheme,
            home: const AppShellScaffold(),
          );
        },
      ),
    );
  }
}

class AppShellScaffold extends StatefulWidget {
  const AppShellScaffold({super.key});

  @override
  State<AppShellScaffold> createState() => _AppShellScaffoldState();
}

class _AppShellScaffoldState extends State<AppShellScaffold> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  DateTime? _lastBackPressTime;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, NavigationState>(
      builder: (context, state) {
        // If splash, render it standalone
        if (state.currentScreen == 'splash' ||
            state.currentScreen == 'home' &&
                state.tabIndex == 0 &&
                state.currentScreen == 'home' &&
                context.read<HomeBloc>().state.status == HomeStatus.initial) {
          return const SplashScreen();
        }

        final bool isSplash = state.currentScreen == 'splash';
        if (isSplash) return const SplashScreen();

        // Check if we should render bottom nav bar
        final List<String> mainTabs = [
          'home',
          'datenow',
          'admirers',
          'chatlist',
          'events',
        ];
        final bool showBottomNav = mainTabs.contains(state.currentScreen);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop) return;

            final navCubit = context.read<NavigationCubit>();
            final currentScreen = navCubit.state.currentScreen;

            if (currentScreen == 'home') {
              final now = DateTime.now();
              if (_lastBackPressTime == null ||
                  now.difference(_lastBackPressTime!) >
                      const Duration(seconds: 2)) {
                _lastBackPressTime = now;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Press back again to exit FTFL Birds'),
                    duration: Duration(seconds: 2),
                    backgroundColor: AppColors.brandPrimary,
                  ),
                );
              } else {
                SystemNavigator.pop();
              }
            } else {
              final List<String> otherMainTabs = [
                'datenow',
                'admirers',
                'chatlist',
                'events',
              ];
              if (otherMainTabs.contains(currentScreen)) {
                navCubit.setTab(0);
              } else {
                navCubit.goBack();
              }
            }
          },
          child: Scaffold(
            key: _scaffoldKey,
            drawer: const SideMenuDrawer(),
            body: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, animation) {
                return FadeTransition(opacity: animation, child: child);
              },
              child: _buildScreen(state.currentScreen, state.arguments),
            ),
            bottomNavigationBar: showBottomNav
                ? BottomNav(
                    currentIndex: state.tabIndex,
                    onTap: (index) =>
                        context.read<NavigationCubit>().setTab(index),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildScreen(String screenName, dynamic arguments) {
    switch (screenName) {
      case 'home':
        return HomeScreen(
          key: const ValueKey('home'),
          scaffoldKey: _scaffoldKey,
        );
      case 'profile_detail':
        return ProfileDetailScreen(
          key: const ValueKey('profile_detail'),
          user: arguments,
        );
      case 'compliment_ideas':
        return ComplimentIdeasScreen(
          key: const ValueKey('compliment_ideas'),
          user: arguments,
        );
      case 'chatlist':
        return const ChatListScreen(key: ValueKey('chatlist'));
      case 'chat_conversation':
        return ChatConversationScreen(
          key: const ValueKey('chat_conversation'),
          user: arguments,
        );
      case 'datenow':
        return const DateNowScreen(key: ValueKey('datenow'));
      case 'admirers':
        return const AdmirersScreen(key: ValueKey('admirers'));
      case 'events':
        return const EventsScreen(key: ValueKey('events'));
      case 'edit_profile':
        return const EditProfileScreen(key: ValueKey('edit_profile'));
      case 'my_profile':
        return const MyProfileScreen(key: ValueKey('my_profile'));
      case 'boosts_coins':
        return const BoostsCoinsScreen(key: ValueKey('boosts_coins'));
      case 'premium':
        return const PremiumScreen(key: ValueKey('premium'));
      case 'preferences':
        return const PreferencesScreen(key: ValueKey('preferences'));
      case 'privacy_safety':
        return const PrivacySafetyScreen(key: ValueKey('privacy_safety'));
      case 'help_support':
        return const HelpSupportScreen(key: ValueKey('help_support'));
      case 'settings':
        return const SettingsScreen(key: ValueKey('settings'));
      case 'notifications':
        return const NotificationsScreen(key: ValueKey('notifications'));
      default:
        return HomeScreen(
          key: const ValueKey('default_home'),
          scaffoldKey: _scaffoldKey,
        );
    }
  }
}
