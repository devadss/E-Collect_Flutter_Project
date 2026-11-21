part of 'branch_bloc.dart';


abstract class BranchEvent {}

class BranchListEvent extends BranchEvent{
String branchFetchUrl;
BranchListEvent(this.branchFetchUrl);
}