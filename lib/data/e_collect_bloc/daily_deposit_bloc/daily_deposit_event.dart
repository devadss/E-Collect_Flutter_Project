
part of 'daily_deposit_bloc.dart';

abstract class DailyDepositEvent {}

class DailyEventDeposit extends DailyDepositEvent{
  final DailyDepositRequest dailyDepositRequest;
  DailyEventDeposit(this.dailyDepositRequest);
}

class DailyDepositSearchFilter extends DailyDepositEvent{
  final String searchValue;
  DailyDepositSearchFilter(this.searchValue);
}