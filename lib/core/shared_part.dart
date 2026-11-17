import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/e_collect_bloc/shared_data_bloc/shared_data_bloc.dart';

abstract class SharedPart {

  void callSharedBloc(BuildContext context){
    context.read<SharedDataBloc>().add(EventSharedData());
  }

  SharedDataSuccessState getSharedData(BuildContext context){
    late var ss;
    var state = context.read<SharedDataBloc>().state;
     if(state is SharedDataSuccessState) ss= SharedDataSuccessState;
     return ss;
  }

}