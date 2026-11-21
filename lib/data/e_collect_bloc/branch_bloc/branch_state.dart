
part of 'branch_bloc.dart';

abstract class BranchState {}

class BranchListInitialState extends BranchState{}

class BranchListLoaderState extends BranchState{}

class BranchListSuccessState extends BranchState{
  final BranchListOkModel branchListOkModel;
  BranchListSuccessState(this.branchListOkModel);
}

class BranchListFailureState extends BranchState{
  final BranchListFailModel branchListFailModel;
  BranchListFailureState(this.branchListFailModel);
}