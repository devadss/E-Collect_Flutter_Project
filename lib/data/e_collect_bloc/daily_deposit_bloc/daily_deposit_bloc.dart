import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/model/daily_deposit/daily_deposit_model.dart';
import '../../../domain/model/daily_deposit/daily_deposit_request.dart';
import '../../../domain/model/daily_deposit/daily_deposit_success.dart';
import '../../repository/daily_deposit/dailly_deposit_repo.dart';
part 'daily_deposit_event.dart';
part 'daily_deposit_state.dart';

class DailyDepositBloc extends Bloc<DailyDepositEvent, DailyDepositState> {
  final DailyDepositRepo dailyDepositRepo;
  DailyDepositBloc(this.dailyDepositRepo) : super(DailyDepositInitialState()) {
    late DailyDepositOkModel originalModel;
    on<DailyEventDeposit>((event, emit) async {
      emit(DailyDepositLoaderState());
      final DailyDepositModel data = await dailyDepositRepo
          .getDailyDepositCustomers(event.dailyDepositRequest, event.baseUrlValue);

      if (data is DailyDepositOkModel) {
        originalModel = data;

        emit(DailyDepositSuccessState(data));
      } else if (data is DailyDepositNotOkModel) {
        emit(DailyDepositFailureState(data));
      }
    });
    on<DailyDepositSearchFilter>((event, emit) {
      DailyDepositOkModel duplicate =
      DailyDepositOkModel(DailyDepositSuccess(customerList:
          CustomerList(data: originalModel.dailyDepositSuccess.customerList.data.where((item)=>
              item.customerName?.toLowerCase().contains(event.searchValue.toLowerCase())== true ||
              item.accountNumber?.trim().contains(event.searchValue) == true
          ).toList(), totalCount:  originalModel.dailyDepositSuccess.customerList.data.where((item)=>
              item.customerName?.toLowerCase().contains(event.searchValue.toLowerCase()) == true||
                  item.accountNumber?.contains(event.searchValue) == true
          ).toList().length)

      ));

      emit(DailyDepositSuccessState(duplicate));
      });
  }
}
