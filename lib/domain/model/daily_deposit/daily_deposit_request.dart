
class DailyDepositRequest {
  String agentID;
  String branchID;
  int pageNumber;
  int pageSize;
  String accountNumber;
  String customerName;

  DailyDepositRequest({
    required this.agentID,
    required this.branchID,
    required this.pageNumber,
    required this.pageSize,
    required this.accountNumber,
    required this.customerName,
});

  Map<String, Object> fromModelToJson(){
    return {
      "agent_id":agentID,
      "branch_id":branchID,
      "PageNumber":pageNumber,
      "PageSize":pageSize,
      "acc_number":accountNumber,
      "cust_name":customerName,
    };
  }
}