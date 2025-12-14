import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/finance_summary_model.dart';
import '../../data/models/account_model.dart';
import '../../data/repositories/finance_repository.dart';

// Events
abstract class FinanceEvent extends Equatable {
  const FinanceEvent();

  @override
  List<Object?> get props => [];
}

class LoadTransactionsEvent extends FinanceEvent {
  final String userId;

  const LoadTransactionsEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class LoadTransactionsByMonthEvent extends FinanceEvent {
  final String userId;
  final int year;
  final int month;

  const LoadTransactionsByMonthEvent({
    required this.userId,
    required this.year,
    required this.month,
  });

  @override
  List<Object?> get props => [userId, year, month];
}

class LoadSummaryEvent extends FinanceEvent {
  final String userId;
  final DateTime fromDate;
  final DateTime toDate;

  const LoadSummaryEvent({
    required this.userId,
    required this.fromDate,
    required this.toDate,
  });

  @override
  List<Object?> get props => [userId, fromDate, toDate];
}

class CreateTransactionEvent extends FinanceEvent {
  final TransactionModel transaction;

  const CreateTransactionEvent({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class UpdateTransactionEvent extends FinanceEvent {
  final TransactionModel transaction;

  const UpdateTransactionEvent({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class DeleteTransactionEvent extends FinanceEvent {
  final String transactionId;

  const DeleteTransactionEvent({required this.transactionId});

  @override
  List<Object?> get props => [transactionId];
}

// Account Events
class LoadAccountsEvent extends FinanceEvent {
  final String userId;

  const LoadAccountsEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class CreateAccountEvent extends FinanceEvent {
  final AccountModel account;

  const CreateAccountEvent({required this.account});

  @override
  List<Object?> get props => [account];
}

class UpdateAccountEvent extends FinanceEvent {
  final AccountModel account;

  const UpdateAccountEvent({required this.account});

  @override
  List<Object?> get props => [account];
}

class DeleteAccountEvent extends FinanceEvent {
  final String accountId;

  const DeleteAccountEvent({required this.accountId});

  @override
  List<Object?> get props => [accountId];
}

class AddTransactionToAccountEvent extends FinanceEvent {
  final AccountTransactionModel transaction;

  const AddTransactionToAccountEvent({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

// States
abstract class FinanceState extends Equatable {
  const FinanceState();

  @override
  List<Object?> get props => [];
}

class FinanceInitial extends FinanceState {
  const FinanceInitial();
}

class FinanceLoading extends FinanceState {
  const FinanceLoading();
}

class FinanceLoaded extends FinanceState {
  final List<TransactionModel> transactions;
  final FinanceSummaryModel? summary;

  const FinanceLoaded({
    required this.transactions,
    this.summary,
  });

  @override
  List<Object?> get props => [transactions, summary];
}

class FinanceError extends FinanceState {
  final String message;

  const FinanceError({required this.message});

  @override
  List<Object?> get props => [message];
}

class FinanceSuccess extends FinanceState {
  final String message;

  const FinanceSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class AccountsLoaded extends FinanceState {
  final List<AccountModel> accounts;
  final Map<String, List<AccountTransactionModel>> transactionsByAccount;

  const AccountsLoaded({
    required this.accounts,
    this.transactionsByAccount = const {},
  });

  @override
  List<Object?> get props => [accounts, transactionsByAccount];
}

class AccountOperationSuccess extends FinanceState {
  final String message;

  const AccountOperationSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

// BLoC
class FinanceBloc extends Bloc<FinanceEvent, FinanceState> {
  final FinanceRepository repository;

  FinanceBloc({required this.repository}) : super(const FinanceInitial()) {
    on<LoadTransactionsEvent>(_onLoadTransactions);
    on<LoadTransactionsByMonthEvent>(_onLoadTransactionsByMonth);
    on<LoadSummaryEvent>(_onLoadSummary);
    on<CreateTransactionEvent>(_onCreateTransaction);
    on<UpdateTransactionEvent>(_onUpdateTransaction);
    on<DeleteTransactionEvent>(_onDeleteTransaction);
    on<LoadAccountsEvent>(_onLoadAccounts);
    on<CreateAccountEvent>(_onCreateAccount);
    on<UpdateAccountEvent>(_onUpdateAccount);
    on<DeleteAccountEvent>(_onDeleteAccount);
    on<AddTransactionToAccountEvent>(_onAddTransactionToAccount);
  }

  Future<void> _onLoadTransactions(
    LoadTransactionsEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(const FinanceLoading());
    try {
      final transactions = await repository.getUserTransactions(event.userId);
      emit(FinanceLoaded(transactions: transactions));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onLoadTransactionsByMonth(
    LoadTransactionsByMonthEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(const FinanceLoading());
    try {
      final transactions = await repository.getTransactionsByMonth(
        event.userId,
        event.year,
        event.month,
      );

      final summary = await repository.getSummary(
        event.userId,
        DateTime(event.year, event.month, 1),
        DateTime(event.year, event.month + 1, 1),
      );

      emit(FinanceLoaded(transactions: transactions, summary: summary));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onLoadSummary(
    LoadSummaryEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(const FinanceLoading());
    try {
      final summary = await repository.getSummary(
        event.userId,
        event.fromDate,
        event.toDate,
      );
      emit(FinanceLoaded(transactions: const [], summary: summary));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onCreateTransaction(
    CreateTransactionEvent event,
    Emitter<FinanceState> emit,
  ) async {
    try {
      await repository.createTransaction(event.transaction);
      emit(const FinanceSuccess(message: 'Transaction created successfully'));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onUpdateTransaction(
    UpdateTransactionEvent event,
    Emitter<FinanceState> emit,
  ) async {
    try {
      await repository.updateTransaction(event.transaction);
      emit(const FinanceSuccess(message: 'Transaction updated successfully'));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onDeleteTransaction(
    DeleteTransactionEvent event,
    Emitter<FinanceState> emit,
  ) async {
    try {
      await repository.deleteTransaction(event.transactionId);
      emit(const FinanceSuccess(message: 'Transaction deleted successfully'));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  // Account handlers
  Future<void> _onLoadAccounts(
    LoadAccountsEvent event,
    Emitter<FinanceState> emit,
  ) async {
    emit(const FinanceLoading());
    try {
      final userAccounts = await repository.getUserAccounts(event.userId);
      emit(AccountsLoaded(accounts: userAccounts));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onCreateAccount(
    CreateAccountEvent event,
    Emitter<FinanceState> emit,
  ) async {
    try {
      await repository.createAccount(event.account);
      emit(const AccountOperationSuccess(message: 'Account created successfully'));
      add(LoadAccountsEvent(userId: event.account.userId));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onUpdateAccount(
    UpdateAccountEvent event,
    Emitter<FinanceState> emit,
  ) async {
    try {
      await repository.updateAccount(event.account);
      emit(const AccountOperationSuccess(message: 'Account updated successfully'));
      add(LoadAccountsEvent(userId: event.account.userId));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onDeleteAccount(
    DeleteAccountEvent event,
    Emitter<FinanceState> emit,
  ) async {
    try {
      // Fetch account to get userId before deletion
      final account = await repository.getAccount(event.accountId);
      await repository.deleteAccount(event.accountId);

      emit(const AccountOperationSuccess(message: 'Account deleted successfully'));
      add(LoadAccountsEvent(userId: account.userId));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }

  Future<void> _onAddTransactionToAccount(
    AddTransactionToAccountEvent event,
    Emitter<FinanceState> emit,
  ) async {
    try {
      // TODO: Implement account repository method
      emit(const AccountOperationSuccess(message: 'Transaction added successfully'));
    } catch (e) {
      emit(FinanceError(message: e.toString()));
    }
  }
}
