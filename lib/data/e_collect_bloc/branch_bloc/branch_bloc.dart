import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/model/branch_model/branch_model.dart';
import '../../repository/branch_list_repo.dart';
part 'branch_event.dart';
part 'branch_state.dart';



class BranchBloc extends Bloc<BranchEvent, BranchState>{
  final BranchListRepo branchListRepo;
  BranchBloc(this.branchListRepo):super(BranchListInitialState()){
    on<BranchListEvent>((event , emit) async {
      final data = await branchListRepo.getBranchList(event.branchFetchUrl);

      if(data is BranchListOkModel){
        emit(BranchListSuccessState(data)) ;
      }
      else if(data is BranchListFailModel){
        emit(BranchListFailureState(data));
      }
    });
  }
}