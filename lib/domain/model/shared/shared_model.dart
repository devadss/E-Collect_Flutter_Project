class SharedModel {
  final String eCollectMerchantIntegrationStatus;
  final String eCollectMerchantBranchCode;
  final List<String> getECollectTypeList;
  final String getECollectExternalBranchCode;
  final String getExternalAgentID;
  final List<String> getECollectUrlList;
  final String getECollectUserToken;
  final String getECollectMerchantName;
  final String getECollectMerchantID;
  final String getECollectUserNumber;
  final String getFcmToken;
  final String getECollectUserID;
  final String getECollectUserEmail;
  final String getECollectMerchantRegName;
  final String getECollectBranchName;
  final String getECollectUserRole;
  final String getECollectCommRate;
  final bool getECollectActiveStatus;
  final bool getECollectVerifyStatus;

  SharedModel(
      {required this.eCollectMerchantIntegrationStatus,
      required this.eCollectMerchantBranchCode,
      required this.getECollectTypeList,
      required this.getECollectExternalBranchCode,
      required this.getExternalAgentID,
      required this.getECollectUrlList,
      required this.getECollectUserToken,
      required this.getECollectMerchantName,
      required this.getECollectMerchantID,
      required this.getECollectUserNumber,
      required this.getFcmToken,
      required this.getECollectUserID,
      required this.getECollectUserEmail,
      required this.getECollectMerchantRegName,
      required this.getECollectBranchName,
      required this.getECollectUserRole,
      required this.getECollectCommRate,
      required this.getECollectActiveStatus,
      required this.getECollectVerifyStatus});
}
