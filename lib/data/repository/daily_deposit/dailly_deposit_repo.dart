import 'dart:convert';

import 'package:e_Collect/domain/model/daily_deposit/daily_deposit_request.dart';
import 'package:http/http.dart' as http;
import '../../../domain/model/daily_deposit/daily_deposit_failure.dart';
import '../../../domain/model/daily_deposit/daily_deposit_model.dart';
import '../../../domain/model/daily_deposit/daily_deposit_success.dart';
class DailyDepositRepo {
  
  Future<DailyDepositModel> getDailyDepositCustomers(DailyDepositRequest dailyDepositRequest,
      String baseUrlValue) async {
    final uri = Uri.parse(baseUrlValue);
    final request = await http.post(uri,
    body: jsonEncode(dailyDepositRequest.fromModelToJson()),
      headers: {
      "Content-Type":"application/json"
      }
    );
print("DailyDepositRepo: ${request.body}");
print("DailyDeposit Request: ${dailyDepositRequest.fromModelToJson()}");
print("URL DailyDepositRepo: $baseUrlValue");
var data = request.body.toString();

    if(request.statusCode ==200 && !data.contains("error")){
      print("Executed this");
      return DailyDepositOkModel(DailyDepositSuccess.fromJsonToModel(jsonDecode(request.body)));
    }else{
      print("Not Executed this");
      return DailyDepositNotOkModel(DailyDepositFailure.fromJsonToModel(jsonDecode(request.body)));
    }
  }
  
}