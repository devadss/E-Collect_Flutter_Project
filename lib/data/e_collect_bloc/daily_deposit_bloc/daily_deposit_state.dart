part of 'daily_deposit_bloc.dart';

abstract class DailyDepositState {}

class DailyDepositInitialState extends DailyDepositState{}
class DailyDepositLoaderState extends DailyDepositState{}

class DailyDepositSuccessState extends DailyDepositState{
  final DailyDepositOkModel dailyDepositOkModel;
  DailyDepositSuccessState(this.dailyDepositOkModel);
}
class DailyDepositFailureState extends DailyDepositState{
  final DailyDepositNotOkModel dailyDepositNotOkModel;
  DailyDepositFailureState(this.dailyDepositNotOkModel);
}
