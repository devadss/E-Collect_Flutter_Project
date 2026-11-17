import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/model/shared/shared_model.dart';
import '../../storage/shared_pref_helper.dart';
part 'shared_data_state.dart';
part 'shared_data_event.dart';


class SharedDataBloc extends Bloc<SharedDataEvent, SharedDataState>{
  SharedDataBloc():super(SharedDataInitialState()){
    on<EventSharedData>((event , emit) async {
      final result = await Future.wait([
        SharedPref.shared.getECollectMerchantIntegrationStatus(),
        SharedPref.shared.getECollectMerchantBranchCode(),
        SharedPref.shared.getECollectTypeList(),
        SharedPref.shared.getECollectExternalBranchCode(),
        SharedPref.shared.getExternalAgentID(),
        SharedPref.shared.getECollectUrlList(),
        SharedPref.shared.getECollectUserToken(),
        SharedPref.shared.getECollectMerchantName(),
        SharedPref.shared.getECollectMerchantID(),
        SharedPref.shared.getECollectUserNumber(),
        SharedPref.shared.getFcmToken(),
        SharedPref.shared.getECollectUserID(),
        SharedPref.shared.getECollectUserEmail(),
        SharedPref.shared.getECollectMerchantRegName(),
        SharedPref.shared.getECollectBranchName(),
        SharedPref.shared.getECollectUserRole(),
        SharedPref.shared.getECollectCommRate(),
        SharedPref.shared.getECollectActiveStatus(),
        SharedPref.shared.getECollectVerifyStatus(),
      ]);
      // Assign values
      String integrationStatus = result[0] as String;
      String branCode = result[1] as String;
      List<String> type = result[2] as List<String>;
      String eCollectBranchID = result[3] as String;
      String eCollectAgentID = result[4] as String;
      List<String> eCollectUrlList = result[5] as List<String>;
      String eCollectUserToken = result[6] as String;
      String eCollectUserName = result[7] as String;
      String  eCollectMerchantId = result[8] as String;
      String eCollectMerchantNumber = result[9] as String;
      String fcmToken = result[10] as String;
      String eCollectUserID = result[11] as String;
      String eCollectMerchantEmail = result[12] as String;
      String eCollectMerchantRegName = result[13] as String;
      String eCollectBranchName = result[14] as String;
      String eCollectUserRole = result[15] as String;
      String eCollectCommRate = result[16] as String;
      bool eCollectActiveStatus = result[17] as bool;
      bool eCollectVerifyStatus = result[18] as bool;

      emit(SharedDataSuccessState(SharedModel(
          eCollectMerchantIntegrationStatus: integrationStatus,
          eCollectMerchantBranchCode: branCode,
          getECollectTypeList: type,
          getECollectExternalBranchCode: eCollectBranchID,
          getExternalAgentID: eCollectAgentID,
          getECollectUrlList: eCollectUrlList,
          getECollectUserToken: eCollectUserToken,
          getECollectMerchantName: eCollectUserName,
          getECollectMerchantID: eCollectMerchantId,
          getECollectUserNumber: eCollectMerchantNumber,
          getFcmToken: fcmToken,
          getECollectUserID:eCollectUserID,
          getECollectUserEmail: eCollectMerchantEmail,
          getECollectMerchantRegName: eCollectMerchantRegName,
          getECollectBranchName: eCollectBranchName,
          getECollectUserRole: eCollectUserRole,
          getECollectCommRate: eCollectCommRate,
          getECollectActiveStatus: eCollectActiveStatus,
          getECollectVerifyStatus: eCollectVerifyStatus

      )));
    });
  }
}