import 'package:flutter_riverpod/flutter_riverpod.dart';

// Paper Mode toggle (true = Paper Mode, false = Live Mode)
final paperModeProvider = StateProvider<bool>((ref) => true);

// Algo running state (true = RUNNING, false = STOPPED)
final algoRunningProvider = StateProvider<bool>((ref) => false);

// Last action timestamp
final lastActionProvider = StateProvider<String>((ref) => '--');
