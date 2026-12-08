import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/model/e_collect/transaction_report/transaction_report.dart';
import '../../repository/e_collect_repository/transation_report/transaction_reposrt_repository.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class PaymentTransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionReportRepository reportRepository;
  PaymentTransactionBloc(this.reportRepository)
      : super(PaymentTransactionInitialState()) {
    on<GetTransactionByMerchant>((event, emit) async {
      emit(TransactionReportLoaderState());
      final data = await reportRepository.getTransactionReportByMerchantId(event.merchantID,
          event.eCollectToken);
      if (data is TransactionSuccessModel) {
        var newTotal = 0.0;
        var newTotalCash = 0.0;
        var newTotalUpi = 0.0;
        var totalSuccessTransactionCount = 0;
        var totalPendingTransactionCount = 0;// Imagine as RD
        var totalFailedTransactionCount = 0;// Imagine as LOAN
        var totalSBTransactionCount = 0;// Imagine as LOAN
        var cashTransactionCount = 0;// Imagine as LOAN
        var upiTransactionCount = 0;// Imagine as LOAN
        for (var total in data.transactionOkReport.data) {
          if(total.status == "SUCCESS"){
            newTotal += total.amount;
            if(total.paymentChannel.contains("UPI")||
                total.paymentChannel.contains("Unified Payments Intent Interface")){
              newTotalUpi += total.amount;
            }
            if(total.paymentChannel.contains("CASH")){
              newTotalCash += total.amount;
            }
          }

          // if(total.status.toLowerCase().startsWith("pending")){
          //   totalPendingTransactionCount++;
          // }

          if(total.collectionType.toLowerCase().trim().contains("loan") &&
              total.status == "SUCCESS"
          ){

            totalFailedTransactionCount++;
          }
          if(total.collectionType.toLowerCase().contains("rd") &&
              total.status == "SUCCESS"){
            totalPendingTransactionCount++;
          }
          if(total.collectionType.toLowerCase().contains("sb")&&
              total.status == "SUCCESS"){
            totalSBTransactionCount++;
          }
          // if(total.status.toLowerCase().contains("success")){
          //   totalSuccessTransactionCount++;
          // }
          // if(total.status.toLowerCase().startsWith("failed")){
          //   totalFailedTransactionCount++;
          // }

        }
        totalSuccessTransactionCount = totalSBTransactionCount+totalPendingTransactionCount+totalFailedTransactionCount;

        if (data.transactionOkReport.data.isNotEmpty) {
          emit(TransactionReportSuccessState(
              data,
              newTotal,
              newTotalCash,
              newTotalUpi,
              totalSuccessTransactionCount,
              totalFailedTransactionCount,totalPendingTransactionCount, totalSBTransactionCount));
        } else {
          emit(TransactionReportFailureState(TransactionFailModel("Error")));
        }
      }
      else if (data is TransactionFailModel) {

        emit(TransactionReportFailureState(data));
      }
    });
    on<GetTransactionByMerchantDateWithStatus>((event, emit) async {
      emit(TransactionReportLoaderState());
      final data = await reportRepository.getTransactionReportByMerchantIdDateStatus
        (event.merchantID, event.fromDate, event.toDate, event.status, event.eCollectToken);
      if (data is TransactionSuccessModel) {
        emit(TransactionReportSuccessState(data,
              0, 0, 0,0, 0, 0,0));
      }
      else if (data is TransactionFailModel) {
        emit(TransactionReportFailureState(data));
      }

    });
    on<SettlementTransactionEvent>((event, emit) {});
  }
}
