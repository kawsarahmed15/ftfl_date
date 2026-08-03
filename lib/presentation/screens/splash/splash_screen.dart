import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/navigation/navigation_cubit.dart';
import '../../bloc/home/home_bloc.dart';
import '../../bloc/chat/chat_cubit.dart';
import 'package:ftfl_birds/fftl_logo_animation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Pre-trigger home feed fetch during splash loading
    context.read<HomeBloc>().add(FetchHomeUsers());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: FtflLogoAnimation(
          onComplete: () {
            // Initialize chats when home bloc loads
            final homeState = context.read<HomeBloc>().state;
            if (homeState.status == HomeStatus.loaded) {
              context.read<ChatCubit>().initializeChats(homeState.users);
            }
            context.read<NavigationCubit>().navigateTo('home');
          },
        ),
      ),
    );
  }
}
