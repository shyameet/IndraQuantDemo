import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'positions_provider.dart';

class AccountState {
  final double balance;
  final double initialBalance;
  final double totalPnL;
  final double totalPnLPercentage;

  AccountState({
    required this.balance,
    required this.initialBalance,
    required this.totalPnL,
    required this.totalPnLPercentage,
  });

  AccountState copyWith({
    double? balance,
    double? initialBalance,
    double? totalPnL,
    double? totalPnLPercentage,
  }) {
    return AccountState(
      balance: balance ?? this.balance,
      initialBalance: initialBalance ?? this.initialBalance,
      totalPnL: totalPnL ?? this.totalPnL,
      totalPnLPercentage: totalPnLPercentage ?? this.totalPnLPercentage,
    );
  }
}

class AccountNotifier extends StateNotifier<AccountState> {
  AccountNotifier() : super(AccountState(
    balance: 100000.0,
    initialBalance: 100000.0,
    totalPnL: 0.0,
    totalPnLPercentage: 0.0,
  )) {
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBalance = prefs.getDouble('account_balance') ?? 100000.0;
    final savedInitial = prefs.getDouble('initial_balance') ?? 100000.0;
    
    state = AccountState(
      balance: savedBalance,
      initialBalance: savedInitial,
      totalPnL: savedBalance - savedInitial,
      totalPnLPercentage: ((savedBalance - savedInitial) / savedInitial) * 100,
    );
  }

  Future<void> _saveBalance() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('account_balance', state.balance);
    await prefs.setDouble('initial_balance', state.initialBalance);
  }

  void updateFromPositions(List<Position> positions) {
    if (positions.isEmpty) {
      // No positions, keep current balance
      return;
    }

    // Calculate total PnL from all positions
    double totalPnL = 0.0;
    for (final position in positions) {
      totalPnL += position.pnl;
    }

    final newBalance = state.initialBalance + totalPnL;
    final pnlPercentage = (totalPnL / state.initialBalance) * 100;

    state = AccountState(
      balance: newBalance,
      initialBalance: state.initialBalance,
      totalPnL: totalPnL,
      totalPnLPercentage: pnlPercentage,
    );

    _saveBalance();
  }

  Future<void> resetAccount() async {
    state = AccountState(
      balance: 100000.0,
      initialBalance: 100000.0,
      totalPnL: 0.0,
      totalPnLPercentage: 0.0,
    );
    await _saveBalance();
  }

  Future<void> setInitialBalance(double amount) async {
    state = AccountState(
      balance: amount,
      initialBalance: amount,
      totalPnL: 0.0,
      totalPnLPercentage: 0.0,
    );
    await _saveBalance();
  }
}

final accountProvider = StateNotifierProvider<AccountNotifier, AccountState>((ref) {
  final notifier = AccountNotifier();
  
  // Watch positions and update account
  ref.listen<List<Position>>(positionsProvider, (previous, next) {
    notifier.updateFromPositions(next);
  });
  
  return notifier;
});
