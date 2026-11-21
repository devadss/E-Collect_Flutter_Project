class BranchList {
  List<Data> data;

  BranchList({required this.data});

  factory BranchList.fromJsonToModel(Map<String, dynamic> json) {
    return BranchList(
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => Data.fromJsonToModel(
        item as Map<String, dynamic>,
      ))
          .toList(),
    );
  }
}

class Data {
  String branchCode;
  String branchName;
  String branchAddress;

  Data({
    required this.branchCode,
    required this.branchName,
    required this.branchAddress,
  });

  factory Data.fromJsonToModel(Map<String, dynamic> json) {
    return Data(
      branchCode: json["Branch_Code"]?.toString() ?? '',
      branchName: json["Branch_Name"]?.toString() ?? '',
      branchAddress: json["Address"]?.toString() ?? '',
    );
  }
}
// class BranchList {
//   List<Data> data;
//   BranchList({required this.data});
//
//   factory BranchList.fromJsonToModel(Map<String, dynamic> json) {
//     return BranchList(
//         data: (json['data'] as List<dynamic>? ?? [])
//             .map((item) => Data.fromJsonToModel(item))
//             .toList());
//   }
// }
//
// class Data {
//   String branchCode;
//   String branchName;
//   String branchAddress;
//
//   Data({
//     required this.branchCode,
//     required this.branchName,
//     required this.branchAddress,
//   });
//
//   factory Data.fromJsonToModel(Map<String, dynamic> json) {
//     return Data(
//         branchCode: json["Branch_Code"],
//         branchName: json["Branch_Name"],
//         branchAddress: json["Address"]);
//   }
// }
//
