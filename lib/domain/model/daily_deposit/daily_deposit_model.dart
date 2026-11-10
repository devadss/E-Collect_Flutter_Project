

import 'daily_deposit_failure.dart';
import 'daily_deposit_success.dart';

abstract class DailyDepositModel {}

class DailyDepositOkModel extends DailyDepositModel{
  final DailyDepositSuccess dailyDepositSuccess;
  DailyDepositOkModel(this.dailyDepositSuccess);
}

class DailyDepositNotOkModel extends DailyDepositModel{
  final DailyDepositFailure dailyDepositFailure;
  DailyDepositNotOkModel(this.dailyDepositFailure);
}