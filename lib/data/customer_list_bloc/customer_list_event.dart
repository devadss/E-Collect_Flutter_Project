part of 'customer_list_bloc.dart';

abstract class CustomerListEvent {
  const CustomerListEvent();
}

class CustomerListFetchEvent extends CustomerListEvent{
  final String baseUrl;
  final String agentId;
  final String branchId;
  final String pageNo;
  final String pageSize;
  final String customerName;
  const CustomerListFetchEvent(this.baseUrl,this.agentId, this.branchId, this.pageNo, this.pageSize, this.customerName);
}
//--------------------------RD----------------------------------------------
class RdCustomerListFetchEvent extends CustomerListEvent{
  final String requestUrl;
  final String agentId;
  final String branchId;
  const RdCustomerListFetchEvent(this.requestUrl, this.agentId, this.branchId);
}

//--------------------------RDCL FILTER----------------------------------------------

class RdclCustomerListFilterEvent extends CustomerListEvent{
  final String filterName;
  const RdclCustomerListFilterEvent(this.filterName);
}
//--------------------------RD FILTER----------------------------------------------

class RdCustomerListFilterEvent extends CustomerListEvent{
  final String filterName;
  const RdCustomerListFilterEvent(this.filterName);
}

//--------------------------LOAN FILTER----------------------------------------------

class LoanCustomerListFilterEvent extends CustomerListEvent{
  final String filterName;
  const LoanCustomerListFilterEvent(this.filterName);
}
//--------------------------LOAN----------------------------------------------

class LoanCustomerListFetchEvent extends CustomerListEvent{
  final String baseUrl;
  final String agentId;
  final String branchId;
  final String schemeCode;
  final String accNo;
  const LoanCustomerListFetchEvent(this.baseUrl,this.agentId, this.branchId, this.schemeCode, this.accNo);
}
//--------------------------LOAN_DETAIL----------------------------------------------

class LoanDetailListFetchEvent extends CustomerListEvent{
  final String requestUrl;
      final String flag;
  final String branchId;
      final String schemeCode;
  final String demandDate;
      final String accountNumber;
  const LoanDetailListFetchEvent(this.requestUrl,this.flag, this.branchId, this.schemeCode, this.demandDate, this.accountNumber);
}

