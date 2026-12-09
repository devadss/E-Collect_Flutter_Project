import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../../core/constants.dart';
import '../../../../domain/model/e_collect/transaction_report/transaction_ok_report.dart';
import '../../../../domain/model/e_collect/transaction_report/transaction_report.dart';

class TransactionReportRepository {
  String baseUrl = "";
  final String transactionReportEndpoint =
      "api/Payment/transaction-history?merchantId=";

  String fromToDatRange(){
    String pastY = DateTime.now().subtract(Duration(days: 30)).year.toString();
    String pastM = DateTime.now().subtract(Duration(days: 30)).month.toString();
    String pastD = DateTime.now().subtract(Duration(days: 30)).day.toString();
    String futureY = DateTime.now().year.toString();
    String futureM= DateTime.now().month.toString();
    String futureD= DateTime.now().day.toString();

    String pastDate = "$pastY-$pastM-$pastD";
    String futureDate = "$futureY-$futureM-$futureD";

    return "$pastDate*$futureDate";
  }



  Future<TransactionReport> getTransactionReportByMerchantId(
      String merchantID,
      String agentID,

      String eCollectToken) async {
    if(merchantID == uatAgentID.toString()){
        baseUrl = uatUrl;
      }else{
        baseUrl = liveUrl;
    }
  var dates = fromToDatRange();
    var s = dates.split("*");
    final uri = Uri.parse("$baseUrl$transactionReportEndpoint$merchantID&fromDate=${s.first}&toDate=${s.last}&agentId=$agentID");
    final request = await http.get(uri, headers: {
      'Authorization': "Bearer $eCollectToken",
      "Content-Type": "application/json"
    });

    print("$baseUrl$transactionReportEndpoint$merchantID&fromDate=${s.first}&toDate=${s.last}&agentId=$agentID");
    print("Bearer $eCollectToken");
    print("merchantID $merchantID");
    print("TransactionReport status code ${request.statusCode}");
    print("TransactionReport ${request.body}");
    var data = request.body;
    var d = data.toString().contains("totalCount :0");
    if (request.statusCode == 200 && !d) {
      return TransactionSuccessModel(
          TransactionOkReport.fromJson(jsonDecode(request.body)));
    } else {
      return TransactionFailModel("No transaction Found");
    }
  }

  Future<TransactionReport> getTransactionReportByMerchantIdDateStatus(
      String merchantID,
      String agentID,
      String fromDate, String toDate, String status,String eCollectToken) async {
    if(merchantID == uatAgentID.toString()){
    //if(merchantID == "28"){
      baseUrl = uatUrl;
    }else{
      baseUrl = liveUrl;
    }
    final uri = Uri.parse(
        "${baseUrl}api/Payment/transaction-history?merchantId=$merchantID&fromDate=$fromDate&toDate=$toDate&status=$status&agentId=$agentID");
    final request =
        await http.get(uri, headers: { 'Authorization': "Bearer $eCollectToken","Content-Type": "application/json"});

    print("TransactionReport ${request.body}");
    print(
        "${baseUrl}api/Payment/transaction-history?merchantId=$merchantID&fromDate=$fromDate&toDate=$toDate&status=$status&agentId=$agentID");
    if (request.statusCode == 200) {
      return TransactionSuccessModel(
          TransactionOkReport.fromJson(jsonDecode(request.body)));
    } else {
      return TransactionFailModel("No transaction Found");
    }
  }
}
