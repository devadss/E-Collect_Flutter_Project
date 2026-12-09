import 'package:e_Collect/core/colors.dart';
import 'package:e_Collect/presentation/account_dues/rdcl/rdcl_due_detail.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/customer_list_bloc/customer_list_bloc.dart';
import '../../../domain/model/customer_list_model/customer_list_success.dart'
    as prefix0;


class RdclListModel{
  String? branchid;
  String? agentPhoneNumber;
  String? agentIdValue;
  String? eCollectMerchantName;
  String? eCollectAgentEmail;
  String? eCollectAgentBranchCode;
  String? eCollectAgentMerchantID;
  String? eCollectAgentOriginId;
  String? eCollectAgentId;
  String? eCollectToken;
  List<String>? eCollectUrlList;
  RdclListModel({
    required this.branchid,
    required this.agentPhoneNumber,
    required this.agentIdValue,
    required this.eCollectMerchantName,
    required this.eCollectAgentEmail,
    required this.eCollectAgentBranchCode,
    required this.eCollectAgentMerchantID,
    required this.eCollectAgentOriginId,
    required this.eCollectAgentId,
    required this.eCollectToken,
    required this.eCollectUrlList,
});
}

class RdclDueListBocPage extends StatefulWidget {
  final RdclListModel rdclListModel;
  const RdclDueListBocPage(
      {super.key, required this.rdclListModel});

  @override
  State<RdclDueListBocPage> createState() => RdclDueListBocPageState();
}

class RdclDueListBocPageState extends State<RdclDueListBocPage> {
  String? _rdclDetailUrl;
  String? _rdclUrl;
  static const String rdcLCustomerListCode = "getRdclCustomerunderAgentList";
  static const String rdcLCustomerDetailCode = "GetRdclDuesListunderAgent";
  final searchController = TextEditingController();
  bool iconSwitch = false;
  final FocusNode _searchFocusNode = FocusNode();
  bool iscustListDialog = false;
  @override
  void initState() {
    super.initState();

    searchController.addListener(_onSearchChanged);
    loadSharedPrefs();
  }


  Future<void> loadSharedPrefs() async {
    for (var x in widget.rdclListModel.eCollectUrlList!) {
      if (x.contains(rdcLCustomerListCode)) {

          _rdclUrl = x;
         print("full url : $_rdclUrl");
      } else if (x.contains(rdcLCustomerDetailCode)) {

          _rdclDetailUrl = x;

      }
    }


    if (!mounted) return;
    context.read<CustomerListBloc>().add(
          CustomerListFetchEvent(
              _rdclUrl!, "", widget.rdclListModel.branchid.toString(), "0", "0", ""),
        );
  }

  @override
  void dispose() {
    _searchFocusNode.dispose();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }
  void _onSearchChanged() {
    context
        .read<CustomerListBloc>()
        .add(RdclCustomerListFilterEvent(searchController.text));
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: buildAppBar(),
      body: Column(
        children: [

          _buildSearchField(),

          Expanded(

            child: BlocConsumer<CustomerListBloc, CustomerListState>(builder: (context , state){
              prefix0.CustomerList? data;

              if (state is CustomerListFailState) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.error_outline_rounded,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "Oops! Something went wrong",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          state.customerListFailModel.customerListFailResponse
                              .error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (state is CustomerListSuccessState) {
                data = state.customerListSuccessModel
                    .customerListSuccessResponse.customerList;

                if (data?.data == null || data!.data!.isEmpty) {

                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 104,
                            height: 104,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1F6),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Icon(
                              Icons.person_search_rounded,
                              size: 48,
                              color: Color(0xFFEA307B),
                            ),
                          ),

                          const SizedBox(height: 24),

                          const Text(
                            "No customers found",
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.5,
                              color: Color(0xFF172B4D),
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            "We couldn't find anyone matching your search.\nTry a different name or account number.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.6,
                              color: Color(0xFF8491A5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );

                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: data.data?.length ?? 0,
                  itemBuilder: (context, index) {
                    final customer = data?.data?[index];
                    return


                      Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFE9EDF4),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF172B4D).withValues(alpha: 0.035),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RdclDueDetail(
                                    rdclDetailModel: RdclDetailModel(
                                      customerNumber:
                                      widget.rdclListModel.agentPhoneNumber.toString(),
                                      baseUrl: _rdclDetailUrl!,
                                      customerAccountNumber:
                                      customer!.rdclGlobalAccNo.toString(),
                                      custId: customer.custId.toString(),
                                      eCollectAgentNumber:
                                      widget.rdclListModel.agentPhoneNumber,
                                      eCollectMerchantName:
                                      widget.rdclListModel.eCollectMerchantName,
                                      eCollectAgentEmail:
                                      widget.rdclListModel.eCollectAgentEmail,
                                      eCollectCollectionType: 'RDCL',
                                      eCollectAgentBranchCode:
                                      widget.rdclListModel.eCollectAgentBranchCode,
                                      eCollectAgentMerchantID:
                                      widget.rdclListModel.eCollectAgentMerchantID,
                                      eCollectAgentOriginId:
                                      widget.rdclListModel.eCollectAgentOriginId,
                                      eCollectAgentId:
                                      widget.rdclListModel.eCollectAgentId,
                                      eCollectToken:
                                      widget.rdclListModel.eCollectToken,
                                    ),
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 9,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  // CUSTOMER HEADER
                                  Row(
                                    children: [
                                      Container(
                                        height: 32,
                                        width: 32,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFEDF4),
                                          borderRadius: BorderRadius.circular(9),
                                        ),
                                        child: const Icon(
                                          Icons.person_rounded,
                                          color: Color(0xFFEA307B),
                                          size: 17,
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              customer?.custName?.trim() ?? "",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFF172B4D),
                                              ),
                                            ),
                                            const Text(
                                              "RDCL Account",
                                              style: TextStyle(
                                                fontSize: 9,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: Color(0xFFEA307B),
                                        size: 19,
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 9),

                                  // ACCOUNT NUMBER
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF7FA),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.credit_card_rounded,
                                              color: Color(0xFFEA307B),
                                              size: 15,
                                            ),
                                            const SizedBox(width: 5),
                                            const Text(
                                              "ACCOUNT NUMBER",
                                              style: TextStyle(
                                                fontSize: 8,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.4,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          customer?.rdclGlobalAccNo ?? "",
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.3,
                                            color: Color(0xFFEA307B),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 9),

                                  // SCHEME DETAILS
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Expanded(
                                        flex: 2,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              "SCHEME NAME",
                                              style: TextStyle(
                                                fontSize: 8,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.3,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              customer?.schName ?? "",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF334155),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      Container(
                                        width: 1,
                                        height: 27,
                                        margin: const EdgeInsets.symmetric(horizontal: 10),
                                        color: const Color(0xFFE9EDF4),
                                      ),

                                      Expanded(
                                        flex: 1,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              "SCHEME CODE",
                                              style: TextStyle(
                                                fontSize: 8,
                                                fontWeight: FontWeight.w600,
                                                letterSpacing: 0.3,
                                                color: Color(0xFF94A3B8),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              customer?.schCode ?? "",
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFEA307B),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );


                    // Container(
                      //   margin: const EdgeInsets.only(bottom: 10),
                      //   decoration: BoxDecoration(
                      //     color: Colors.white,
                      //     borderRadius: BorderRadius.circular(14),
                      //     border: Border.all(
                      //       color: const Color(0xFFE9EDF4),
                      //     ),
                      //     boxShadow: [
                      //       BoxShadow(
                      //         color: const Color(0xFF172B4D).withValues(alpha: 0.035),
                      //         blurRadius: 9,
                      //         offset: const Offset(0, 3),
                      //       ),
                      //     ],
                      //   ),
                      //   child: Material(
                      //     color: Colors.transparent,
                      //     borderRadius: BorderRadius.circular(14),
                      //     child: InkWell(
                      //       borderRadius: BorderRadius.circular(14),
                      //       onTap: () {
                      //         Navigator.push(
                      //           context,
                      //           MaterialPageRoute(
                      //             builder: (context) => RdclDueDetail(
                      //               rdclDetailModel: RdclDetailModel(
                      //                 customerNumber: widget.rdclListModel.agentPhoneNumber.toString(),
                      //                 baseUrl: _rdclDetailUrl!,
                      //                 customerAccountNumber:
                      //                 customer!.rdclGlobalAccNo.toString(),
                      //                 custId: customer.custId.toString(),
                      //                 eCollectAgentNumber:
                      //                 widget.rdclListModel.agentPhoneNumber,
                      //                 eCollectMerchantName:
                      //                 widget.rdclListModel.eCollectMerchantName,
                      //                 eCollectAgentEmail:
                      //                 widget.rdclListModel.eCollectAgentEmail,
                      //                 eCollectCollectionType: 'RDCL',
                      //                 eCollectAgentBranchCode:
                      //                 widget.rdclListModel.eCollectAgentBranchCode,
                      //                 eCollectAgentMerchantID:
                      //                 widget.rdclListModel.eCollectAgentMerchantID,
                      //                 eCollectAgentOriginId:
                      //                 widget.rdclListModel.eCollectAgentOriginId,
                      //                 eCollectAgentId:
                      //                 widget.rdclListModel.eCollectAgentId,
                      //                 eCollectToken:
                      //                 widget.rdclListModel.eCollectToken,
                      //               ),
                      //             ),
                      //           ),
                      //         );
                      //       },
                      //       child: Padding(
                      //         padding: const EdgeInsets.symmetric(
                      //           horizontal: 13,
                      //           vertical: 12,
                      //         ),
                      //         child: Column(
                      //           crossAxisAlignment: CrossAxisAlignment.start,
                      //           children: [
                      //
                      //             // CUSTOMER HEADER
                      //             Row(
                      //               children: [
                      //                 Container(
                      //                   height: 35,
                      //                   width: 35,
                      //                   decoration: BoxDecoration(
                      //                     color: const Color(0xFFFFEDF4),
                      //                     borderRadius: BorderRadius.circular(10),
                      //                   ),
                      //                   child: const Icon(
                      //                     Icons.account_balance_rounded,
                      //                     color: Color(0xFFEA307B),
                      //                     size: 18,
                      //                   ),
                      //                 ),
                      //                 const SizedBox(width: 10),
                      //
                      //                 Expanded(
                      //                   child: Column(
                      //                     crossAxisAlignment: CrossAxisAlignment.start,
                      //                     children: [
                      //                       Text(
                      //                         customer?.custName?.trim() ?? "",
                      //                         maxLines: 1,
                      //                         overflow: TextOverflow.ellipsis,
                      //                         style: const TextStyle(
                      //                           fontSize: 13,
                      //                           fontWeight: FontWeight.w700,
                      //                           color: Color(0xFF172B4D),
                      //                         ),
                      //                       ),
                      //                       const SizedBox(height: 2),
                      //                       const Text(
                      //                         "RDCL Account",
                      //                         style: TextStyle(
                      //                           fontSize: 10,
                      //                           color: Color(0xFF64748B),
                      //                           fontWeight: FontWeight.w500,
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //
                      //                 const Icon(
                      //                   Icons.chevron_right_rounded,
                      //                   color: Color(0xFF94A3B8),
                      //                   size: 19,
                      //                 ),
                      //               ],
                      //             ),
                      //
                      //             const SizedBox(height: 11),
                      //
                      //             // ACCOUNT NUMBER
                      //             Container(
                      //               width: double.infinity,
                      //               padding: const EdgeInsets.symmetric(
                      //                 horizontal: 11,
                      //                 vertical: 9,
                      //               ),
                      //               decoration: BoxDecoration(
                      //                 color: const Color(0xFFFFF7FA),
                      //                 borderRadius: BorderRadius.circular(9),
                      //                 border: Border.all(
                      //                   color: const Color(0xFFFFE1EC),
                      //                 ),
                      //               ),
                      //               child: Column(
                      //                 crossAxisAlignment: CrossAxisAlignment.start,
                      //                 children: [
                      //                   const Text(
                      //                     "ACCOUNT NUMBER",
                      //                     style: TextStyle(
                      //                       fontSize: 9,
                      //                       fontWeight: FontWeight.w700,
                      //                       letterSpacing: 0.5,
                      //                       color: Color(0xFF94A3B8),
                      //                     ),
                      //                   ),
                      //                   const SizedBox(height: 4),
                      //                   Text(
                      //                     customer?.rdclGlobalAccNo ?? "",
                      //                     style: const TextStyle(
                      //                       fontSize: 14,
                      //                       fontWeight: FontWeight.w700,
                      //                       letterSpacing: 0.5,
                      //                       color: Color(0xFFEA307B),
                      //                     ),
                      //                   ),
                      //                 ],
                      //               ),
                      //             ),
                      //
                      //             const SizedBox(height: 11),
                      //
                      //             // SCHEME DETAILS
                      //             Row(
                      //               crossAxisAlignment: CrossAxisAlignment.start,
                      //               children: [
                      //                 Expanded(
                      //                   child: Column(
                      //                     crossAxisAlignment: CrossAxisAlignment.start,
                      //                     children: [
                      //                       const Text(
                      //                         "SCHEME NAME",
                      //                         style: TextStyle(
                      //                           fontSize: 9,
                      //                           fontWeight: FontWeight.w700,
                      //                           letterSpacing: 0.5,
                      //                           color: Color(0xFF94A3B8),
                      //                         ),
                      //                       ),
                      //                       const SizedBox(height: 4),
                      //                       Text(
                      //                         customer?.schName ?? "",
                      //                         maxLines: 2,
                      //                         overflow: TextOverflow.ellipsis,
                      //                         style: const TextStyle(
                      //                           fontSize: 11,
                      //                           fontWeight: FontWeight.w600,
                      //                           height: 1.25,
                      //                           color: Color(0xFF334155),
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //
                      //                 const SizedBox(width: 10),
                      //
                      //                 Container(
                      //                   width: 1,
                      //                   height: 32,
                      //                   color: const Color(0xFFE8EDF5),
                      //                 ),
                      //
                      //                 const SizedBox(width: 10),
                      //
                      //                 Expanded(
                      //                   child: Column(
                      //                     crossAxisAlignment: CrossAxisAlignment.start,
                      //                     children: [
                      //                       const Text(
                      //                         "SCHEME CODE",
                      //                         style: TextStyle(
                      //                           fontSize: 9,
                      //                           fontWeight: FontWeight.w700,
                      //                           letterSpacing: 0.5,
                      //                           color: Color(0xFF94A3B8),
                      //                         ),
                      //                       ),
                      //                       const SizedBox(height: 4),
                      //                       Text(
                      //                         customer?.schCode ?? "",
                      //                         style: const TextStyle(
                      //                           fontSize: 11,
                      //                           fontWeight: FontWeight.w700,
                      //                           color: Color(0xFFEA307B),
                      //                         ),
                      //                       ),
                      //                     ],
                      //                   ),
                      //                 ),
                      //               ],
                      //             ),
                      //
                      //
                      //           ],
                      //         ),
                      //       ),
                      //     ),
                      //   ),
                      // );


                  },
                );
              }

              return const SizedBox.shrink();
            },
                listener: (context , state){

              if(state is CustomerListLoaderState){
                if(iscustListDialog == false){
                  iscustListDialog = true;
                  showProgressDialog(context);

                }
              }

              if(state is CustomerListSuccessState){
                if(iscustListDialog == true){
                  Navigator.pop(context);
                  iscustListDialog = false;

                }

              }
              else if(state is CustomerListFailState){
if(iscustListDialog == true){
  Navigator.pop(context);
  iscustListDialog = false;

}
              }
                })

          ),
        ],
      ),
    );
  }

  void showProgressDialog(
      BuildContext context, {
        String title = "Please wait...",
        String message = "Processing your request",
      }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // FINTECH HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          home1,
                          home1.withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Image.asset(
                            "assets/images/ecollect_white.png",
                            fit: BoxFit.contain,
                          ),
                        ),

                        const SizedBox(width: 10),

                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "e-Collect",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 1),
                              Text(
                                "Secure Payment Platform",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Icon(
                          Icons.verified_user_outlined,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ],
                    ),
                  ),

                  // CONTENT
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      20, 22, 20, 18,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [

                        // COMPACT PROCESSING ANIMATION
                        SizedBox(
                          width: 58,
                          height: 58,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 58,
                                height: 58,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: home1.withValues(alpha: 0.07),
                                ),
                              ),

                              SizedBox(
                                width: 38,
                                height: 38,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.7,
                                  color: home1,
                                ),
                              ),

                              Icon(
                                Icons.lock_outline_rounded,
                                size: 15,
                                color: home1,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // TITLE
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF263238),
                          ),
                        ),

                        const SizedBox(height: 5),

                        // MESSAGE
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: Colors.grey.shade600,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // SECURE STATUS
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: home1.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: home1,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                "SECURELY PROCESSING",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                  color: home1,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 13),

                        // SECURITY NOTE
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shield_outlined,
                              size: 12,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "Please don't close the app",
                              style: TextStyle(
                                fontSize: 9.5,
                                color: Colors.grey.shade500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

/*  void showProgressDialog(
      BuildContext context, {
        String title = "Please wait...",
        String message = "Processing your request",
      })
  {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          insetPadding: const EdgeInsets.symmetric(horizontal: 32),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 35,
                  offset: const Offset(0, 15),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // =====================================================
                  // FINTECH BRAND HEADER
                  // =====================================================
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 18,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          home1,
                          home1.withValues(alpha: 0.88),
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Image.asset(
                            "assets/images/ecollect_white.png",
                            fit: BoxFit.contain,
                          ),
                        ),

                        const SizedBox(width: 12),

                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "e-Collect",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Secure Payment Platform",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // =====================================================
                  // CONTENT
                  // =====================================================
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      26,
                      28,
                      26,
                      24,
                    ),
                    child: Column(
                      children: [
                        // =================================================
                        // PROCESSING ANIMATION
                        // =================================================
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: home1.withValues(alpha: 0.06),
                              ),
                            ),

                            Container(
                              width: 58,
                              height: 58,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                border: Border.all(
                                  color: home1.withValues(alpha: 0.12),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: home1.withValues(alpha: 0.08),
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(
                              width: 32,
                              height: 32,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.8,
                                color: home1,
                              ),
                            ),

                            Icon(
                              Icons.lock_outline_rounded,
                              size: 14,
                              color: home1,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // =================================================
                        // TITLE
                        // =================================================
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF263238),
                            letterSpacing: 0.1,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 8),

                        // =================================================
                        // MESSAGE
                        // =================================================
                        Text(
                          message,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.4,
                            fontWeight: FontWeight.w400,
                            color: Colors.grey.shade600,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 22),

                        // =================================================
                        // SECURE PROCESSING INDICATOR
                        // =================================================
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: home1.withValues(alpha: 0.055),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: home1,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Text(
                                "SECURELY PROCESSING",
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.9,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // =================================================
                        // SECURITY NOTE
                        // =================================================
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 13,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              "Please don't close the app",
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey.shade400,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }*/

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
      child: TextField(
        controller: searchController,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: Color(0xFF252932),
        ),
        onChanged: (value){
          setState(() {});
        },
        cursorColor: home1,
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: "Search by Name / AC No",
          hintStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF9AA0AA),
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 12, right: 8),
            child: Icon(
              Icons.search_rounded,
              size: 19,
              color: home1.withValues(alpha: 0.65),
            ),
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 44,
            minHeight: 44,
          ),

          suffixIcon: searchController.text.isNotEmpty
              ? Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              splashRadius: 18,
              icon: const Icon(
                Icons.close_rounded,
                size: 17,
                color: Color(0xFF737985),
              ),
              onPressed: () {
                searchController.clear();
                setState(() {});
              },
            ),
          )
              : null,

          filled: true,
          fillColor: Colors.white,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
              width: 1,
            ),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Color(0xFFE5E7EB),
              width: 1,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: home1.withValues(alpha: 0.45),
              width: 1.2,
            ),
          ),
        ),
      ),
    );
  }


  AppBar buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: false,
      centerTitle: true,
      title: const Text(
        "Customer List",
        style: TextStyle(
          color: home1,
          fontWeight: FontWeight.w700,
          fontSize: 24,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

