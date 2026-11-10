class DailyDepositFailure {
  CustomerList customerList;

  DailyDepositFailure({required this.customerList});

  factory DailyDepositFailure.fromJsonToModel(Map<String, dynamic> json) {
    return DailyDepositFailure(customerList: json["CustomerList"]);
  }
}

class CustomerList {
  String error;
  int totalCount;

  CustomerList({required this.error, required this.totalCount});

  factory CustomerList.fromJsonToModel(Map<String, dynamic> json) {
    return CustomerList(error: json["error"], totalCount: json["TotalCount"]);
  }
}
