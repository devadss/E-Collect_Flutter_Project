import 'dart:convert';

import 'package:e_Collect/domain/model/daily_deposit/daily_deposit_request.dart';
import 'package:http/http.dart' as http;
import '../../../domain/model/daily_deposit/daily_deposit_failure.dart';
import '../../../domain/model/daily_deposit/daily_deposit_model.dart';
import '../../../domain/model/daily_deposit/daily_deposit_success.dart';
class DailyDepositRepo {
  
  Future<DailyDepositModel> getDailyDepositCustomers(DailyDepositRequest dailyDepositRequest) async {
    final uri = Uri.parse("https://doorstepvenad.digicob.in/getSBCustomerunderAgentList");
    final request = await http.post(uri,
    body: jsonEncode(dailyDepositRequest.fromModelToJson()),
      headers: {
      "Content-Type":"application/json"
      }
    );
print("DailyDepositRepo: ${request.body}");
    if(request.statusCode ==200){
      return DailyDepositOkModel(DailyDepositSuccess.fromJsonToModel(jsonDecode(request.body)));
    }else{
      return DailyDepositNotOkModel(DailyDepositFailure.fromJsonToModel(jsonDecode(request.body)));
    }
  }
  
}