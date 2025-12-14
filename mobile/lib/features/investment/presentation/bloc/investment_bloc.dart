import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/investment_asset_model.dart';
import '../../data/models/portfolio_summary_model.dart';
import '../../data/models/investment_transaction_model.dart';
import '../../data/repositories/investment_repository.dart';

// Events
abstract class InvestmentEvent extends Equatable {
  const InvestmentEvent();

  @override
  List<Object?> get props => [];
}

class LoadPortfolioEvent extends InvestmentEvent {
  final String userId;

  const LoadPortfolioEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class CreateAssetEvent extends InvestmentEvent {
  final InvestmentAssetModel asset;

  const CreateAssetEvent({required this.asset});

  @override
  List<Object?> get props => [asset];
}

class UpdateAssetEvent extends InvestmentEvent {
  final InvestmentAssetModel asset;

  const UpdateAssetEvent({required this.asset});

  @override
  List<Object?> get props => [asset];
}

class AddInvestmentTransactionEvent extends InvestmentEvent {
  final InvestmentTransactionModel transaction;

  const AddInvestmentTransactionEvent({required this.transaction});

  @override
  List<Object?> get props => [transaction];
}

class LoadAssetDetailsEvent extends InvestmentEvent {
  final String assetId;
  final String userId;

  const LoadAssetDetailsEvent({required this.assetId, required this.userId});

  @override
  List<Object?> get props => [assetId, userId];
}

class DeleteAssetEvent extends InvestmentEvent {
  final String assetId;

  const DeleteAssetEvent({required this.assetId});

  @override
  List<Object?> get props => [assetId];
}

// States
abstract class InvestmentState extends Equatable {
  const InvestmentState();

  @override
  List<Object?> get props => [];
}

class InvestmentInitial extends InvestmentState {
  const InvestmentInitial();
}

class InvestmentLoading extends InvestmentState {
  const InvestmentLoading();
}

class InvestmentLoaded extends InvestmentState {
  final PortfolioSummaryModel portfolio;

  const InvestmentLoaded({required this.portfolio});

  @override
  List<Object?> get props => [portfolio];
}

class InvestmentError extends InvestmentState {
  final String message;

  const InvestmentError({required this.message});

  @override
  List<Object?> get props => [message];
}

class InvestmentSuccess extends InvestmentState {
  final String message;

  const InvestmentSuccess({required this.message});

  @override
  List<Object?> get props => [message];
}

class InvestmentDetailsLoaded extends InvestmentState {
  final InvestmentAssetModel asset;
  final List<InvestmentTransactionModel> transactions;
  final double? currentPrice;

  const InvestmentDetailsLoaded({
    required this.asset,
    required this.transactions,
    this.currentPrice,
  });

  @override
  List<Object?> get props => [asset, transactions, currentPrice];
}

// BLoC
class InvestmentBloc extends Bloc<InvestmentEvent, InvestmentState> {
  final InvestmentRepository repository;

  InvestmentBloc({required this.repository})
      : super(const InvestmentInitial()) {
    on<LoadPortfolioEvent>(_onLoadPortfolio);
    on<CreateAssetEvent>(_onCreateAsset);
    on<UpdateAssetEvent>(_onUpdateAsset);
    on<DeleteAssetEvent>(_onDeleteAsset);
    on<AddInvestmentTransactionEvent>(_onAddTransaction);
    on<LoadAssetDetailsEvent>(_onLoadAssetDetails);
  }

  Future<void> _onLoadPortfolio(
    LoadPortfolioEvent event,
    Emitter<InvestmentState> emit,
  ) async {
    emit(const InvestmentLoading());
    try {
      final portfolio = await repository.getPortfolioSummary(event.userId);
      emit(InvestmentLoaded(portfolio: portfolio));
    } catch (e) {
      emit(InvestmentError(message: e.toString()));
    }
  }

  Future<void> _onCreateAsset(
    CreateAssetEvent event,
    Emitter<InvestmentState> emit,
  ) async {
    try {
      await repository.createAsset(event.asset);
      emit(const InvestmentSuccess(message: 'Asset created successfully'));
    } catch (e) {
      emit(InvestmentError(message: e.toString()));
    }
  }

  Future<void> _onUpdateAsset(
    UpdateAssetEvent event,
    Emitter<InvestmentState> emit,
  ) async {
    try {
      await repository.updateAsset(event.asset);
      emit(const InvestmentSuccess(message: 'Asset updated successfully'));
    } catch (e) {
      emit(InvestmentError(message: e.toString()));
    }
  }

  Future<void> _onDeleteAsset(
    DeleteAssetEvent event,
    Emitter<InvestmentState> emit,
  ) async {
    try {
      await repository.deleteAsset(event.assetId);
      emit(const InvestmentSuccess(message: 'Asset deleted successfully'));
    } catch (e) {
      emit(InvestmentError(message: e.toString()));
    }
  }

  Future<void> _onAddTransaction(
    AddInvestmentTransactionEvent event,
    Emitter<InvestmentState> emit,
  ) async {
    try {
      await repository.createTransaction(event.transaction);
      emit(const InvestmentSuccess(message: 'Investment transaction added'));
    } catch (e) {
      emit(InvestmentError(message: e.toString()));
    }
  }

  Future<void> _onLoadAssetDetails(
    LoadAssetDetailsEvent event,
    Emitter<InvestmentState> emit,
  ) async {
    emit(const InvestmentLoading());
    try {
      final asset = await repository.getAsset(event.assetId);
      final txs = await repository.getAssetTransactions(event.assetId);
      double? price;
      if (asset.assetType == InvestmentType.stock ||
          asset.assetType == InvestmentType.gold) {
        price = await repository.fetchCurrentPrice(
          code: asset.name,
          type: asset.assetType,
        );
      }
      emit(InvestmentDetailsLoaded(
        asset: asset,
        transactions: txs,
        currentPrice: price,
      ));
    } catch (e) {
      emit(InvestmentError(message: e.toString()));
    }
  }
}
