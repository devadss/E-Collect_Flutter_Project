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
          event.agentID,
          event.eCollectToken);
      if (data is TransactionSuccessModel) {
        var newTotal = 0.0;
        var newTotalCash = 0.0;
        var newTotalUpi = 0.0;
        var totalSuccessTransactionCount = 0;
        var totalRDTransactionCount = 0;// Imagine as RD
        var totalRdclTransactionCount = 0;// Imagine as RDCL
        var totalLoanTransactionCount = 0;// Imagine as LOAN
        var totalSBTransactionCount = 0;// Imagine as SB
        var cashTransactionCount = 0;// Imagine as LOAN
        var upiTransactionCount = 0;// Imagine as LOAN
        Map<String, dynamic> transactionTotalCountList = {};
        for (var total in data.transactionOkReport.data) {
          print("total collection type : ${total.collectionType}");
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
          //   totalRDTransactionCount++;
          // }

          if(total.collectionType.toLowerCase().trim().contains("loan") &&
              total.status == "SUCCESS"
          ){
            totalLoanTransactionCount++;
            transactionTotalCountList["loan"] = totalLoanTransactionCount;
            print("transactionTotalCountList inside LOAN: $transactionTotalCountList");

          }
          if(total.collectionType.toLowerCase().contains("rd") &&!total.collectionType.toLowerCase().contains("rdcl")&&
              total.status == "SUCCESS"){
            totalRDTransactionCount++;
            transactionTotalCountList["rd"] = totalRDTransactionCount;
            print("transactionTotalCountList inside RD: $transactionTotalCountList");
            print("transactionTotalCountList inside RD collectionType: ${total.collectionType}");
          }
          if(total.collectionType.toLowerCase().contains("rdcl") &&
              total.status == "SUCCESS"){
            totalRdclTransactionCount++;
            transactionTotalCountList["rdcl"] = totalRdclTransactionCount;
            print("transactionTotalCountList inside RDCL: $transactionTotalCountList");

          }
          if(total.collectionType.toLowerCase().contains("sb")&&
              total.status == "SUCCESS"){
            totalSBTransactionCount++;
            transactionTotalCountList["sb"] = totalSBTransactionCount;
            print("transactionTotalCountList inside SB: $transactionTotalCountList");


          }
          // if(total.status.toLowerCase().contains("success")){
          //   totalSuccessTransactionCount++;
          // }
          // if(total.status.toLowerCase().startsWith("failed")){
          //   totalLoanTransactionCount++;
          // }

        }
        totalSuccessTransactionCount = totalSBTransactionCount+totalRDTransactionCount+totalLoanTransactionCount+totalRdclTransactionCount;

        print("transactionTotalCountList : $transactionTotalCountList");
        if (data.transactionOkReport.data.isNotEmpty) {
          emit(TransactionReportSuccessState(
              data,
              newTotal,
              newTotalCash,
              newTotalUpi,
              totalRdclTransactionCount,
              totalSuccessTransactionCount,
              totalLoanTransactionCount,totalRDTransactionCount, totalSBTransactionCount, transactionTotalCountList));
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
        (event.merchantID,event.agentID, event.fromDate, event.toDate, event.status, event.eCollectToken);
      if (data is TransactionSuccessModel) {
        emit(TransactionReportSuccessState(data,
              0, 0, 0,0, 0, 0,0, 0, {}));
      }
      else if (data is TransactionFailModel) {
        emit(TransactionReportFailureState(data));
      }

    });
    on<SettlementTransactionEvent>((event, emit) {});
  }
}
