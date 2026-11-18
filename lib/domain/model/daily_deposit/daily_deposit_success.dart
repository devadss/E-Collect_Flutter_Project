class DailyDepositSuccess {
  CustomerList customerList;

  DailyDepositSuccess({required this.customerList});

  factory DailyDepositSuccess.fromJsonToModel(Map<String, dynamic> json) {
    return DailyDepositSuccess(customerList: CustomerList.fromJsonToModel(json["CustomerList"]));
  }
}

class CustomerList {
  List<Data> data;
  int totalCount;
  CustomerList({required this.data, required this.totalCount});

  factory CustomerList.fromJsonToModel(Map<String, dynamic> json) {
    return CustomerList(
        data: (json["data"] as List<dynamic>)
            .map((item) => Data.fromJsonToModel(item as Map<String, dynamic>))
            .toList(),
        totalCount: json["TotalCount"]);
  }
}

class Data {
  String? customerID;
  String? customerName;
  String? accountNumber;
  String? schemeName;
  String? schemeCode;

  Data({
    required this.customerID,
    required this.customerName,
    required this.accountNumber,
    required this.schemeName,
    required this.schemeCode,
  });

  factory Data.fromJsonToModel(Map<String, dynamic> json) {
    return Data(
        customerID: json["Cust_Id"],
        customerName: json["Cust_Name"],
        accountNumber: json["Dep_GlobalAccNo"],
        schemeName: json["Sch_Name"],
        schemeCode: json["Sch_Code"]);
  }
}
