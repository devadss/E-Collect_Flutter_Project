import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../domain/model/branch_model/branch_model.dart';
import '../../domain/model/branch_model/branch_success_response.dart';

class BranchListRepo {

  Future<BranchModel> getBranchList(
      String branchFetchUrl
      ) async {
    var uri = Uri.parse(branchFetchUrl);
    final request = await http.get(uri, headers: {
      "Content-Type":"application/json"
    });

    print("getBranchList : ${request.body}");
    print("getBranchList statusCode: ${request.statusCode}");
    if(request.statusCode == 200){
      final jsonResponse = jsonDecode(request.body);

      final branchList = BranchList.fromJsonToModel(
        jsonResponse['BranchList'] as Map<String, dynamic>,
      );

      return BranchListOkModel(branchList);
    }else{
      return BranchListFailModel("Error");
    }
  }
}