
part of 'daily_deposit_bloc.dart';

abstract class DailyDepositEvent {}

class DailyEventDeposit extends DailyDepositEvent{
  final String baseUrlValue;
  final DailyDepositRequest dailyDepositRequest;
  DailyEventDeposit({required this.dailyDepositRequest,required this.baseUrlValue});
}

class DailyDepositSearchFilter extends DailyDepositEvent{
  final String searchValue;
  DailyDepositSearchFilter(this.searchValue);
}