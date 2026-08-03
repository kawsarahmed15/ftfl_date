import 'package:flutter_bloc/flutter_bloc.dart';

class ComplimentState {
  final String? sectionName;
  final String text;
  final bool isRoseSelected;
  final bool isSending;
  final bool isSent;

  ComplimentState({
    this.sectionName,
    required this.text,
    required this.isRoseSelected,
    required this.isSending,
    required this.isSent,
  });

  factory ComplimentState.initial() {
    return ComplimentState(
      sectionName: null,
      text: '',
      isRoseSelected: true,
      isSending: false,
      isSent: false,
    );
  }

  ComplimentState copyWith({
    String? sectionName,
    String? text,
    bool? isRoseSelected,
    bool? isSending,
    bool? isSent,
  }) {
    return ComplimentState(
      sectionName: sectionName ?? this.sectionName,
      text: text ?? this.text,
      isRoseSelected: isRoseSelected ?? this.isRoseSelected,
      isSending: isSending ?? this.isSending,
      isSent: isSent ?? this.isSent,
    );
  }
}

class ComplimentCubit extends Cubit<ComplimentState> {
  ComplimentCubit() : super(ComplimentState.initial());

  void openComplimentSheet(String section) {
    emit(ComplimentState.initial().copyWith(sectionName: section));
  }

  void updateText(String text) {
    if (text.length <= 140) {
      emit(state.copyWith(text: text));
    }
  }

  void toggleRose() {
    emit(state.copyWith(isRoseSelected: !state.isRoseSelected));
  }

  void selectIdea(String idea) {
    emit(state.copyWith(text: idea));
  }

  Future<void> sendCompliment() async {
    if (state.text.isEmpty) return;
    
    emit(state.copyWith(isSending: true));
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 1000));
    emit(state.copyWith(isSending: false, isSent: true));
  }

  void reset() {
    emit(ComplimentState.initial());
  }
}
