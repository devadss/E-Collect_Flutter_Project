part of 'shared_data_bloc.dart';

abstract class SharedDataState {}

class SharedDataInitialState extends SharedDataState{}

class SharedDataSuccessState extends SharedDataState{
  final SharedModel sharedModel;
  SharedDataSuccessState(this.sharedModel);
}