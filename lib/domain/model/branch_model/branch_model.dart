
import 'package:e_Collect/domain/model/branch_model/branch_success_response.dart';

abstract class BranchModel {
}

class BranchListOkModel extends BranchModel{
  final BranchList branchSuccessResponse;
  BranchListOkModel(this.branchSuccessResponse);
}

class BranchListFailModel extends BranchModel{
  final String error;
  BranchListFailModel(this.error);
}