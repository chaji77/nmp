<%@ page contentType="text/html;charset=utf-8"%>
<%@ page import="kr.co.funology.fw.util.StrUtil" %>
<%@ page import="kr.co.funology.fw.util.FormatUtil" %>
<%@ page import="kr.co.funology.fw.util.IntegerCryptoUtil" %>
<%@ page import="kr.co.mp.trade.CyclnBean" %>
<%@ page import="kr.co.mp.trade.CyclnOrderDetailVO" %>
<%@ page import="kr.co.mp.trade.CyclnOrderVO" %>
<%--
  싸이클론 거래 상세 본문. Header / Navigation 뒤에 include 해서 쓴다.
  거래관리 목록용 CyclnOrder.jsp 와 회원정보 탭용 CyclnOrderPerCpy.jsp 가 같이 쓴다.
  orderno 파라미터 한 건을 읽고, 없으면 알림 후 이전 화면으로 돌린다.
--%>
<%!
// 8자리(yyyyMMdd)일 때만 구분자를 넣는다.
String ymd(String s) {
  s = StrUtil.nvl(s).trim();
  return (s.length()==8) ? FormatUtil.addSeparatorDate(s) : s;
}
// 값이 없으면 '-' 로 보인다.
String dash(String s) {
  s = StrUtil.nvl(s).trim();
  return s.equals("") ? "-" : s;
}
// 숫자만 남기고 long 으로. 합계 계산용.
long num(String s) {
  s = StrUtil.nvl(s).replaceAll("[^0-9.-]", "");
  try {
    return new java.math.BigDecimal(s).setScale(0, java.math.RoundingMode.HALF_UP).longValue();
  } catch (NumberFormatException e) {
    return 0L;
  }
}
// 금액 표시. 0으로 채워 넘어오는 값(0000033016500)을 정규화한 뒤 콤마를 찍는다.
String amt(String s) {
  return StrUtil.addComma(Long.toString(num(s)));
}
// 회원정보 링크. CPY_ID 가 없으면 링크 없이 이름만 보인다.
String cpyLink(String strCpyId, String strName, String strCtx) {
  strCpyId = StrUtil.nvl(strCpyId).trim();
  if (!StrUtil.isOnlyNumeric(strCpyId) || strCpyId.equals("")) return dash(strName);
  return "<a href='" + strCtx + "/mgr/customer/Company.jsp?cpy_id="
       + IntegerCryptoUtil.crypt(strCpyId) + "'>" + dash(strName) + "</a>";
}
// 수수료율. 결제금액 대비 수수료 비율을 소수점 3자리까지 '(0.165%)' 형태로 돌려준다.
// 결제금액이 0이면 빈 문자열.
String feeRate(String strFee, String strSetl) {
  long lngSetl = num(strSetl);
  if (lngSetl==0L)         return "";
  if (num(strFee)==0L)     return "(0%)"; // stripTrailingZeros 가 0 을 0E-3 으로 만드는 JDK 를 피한다.
  java.math.BigDecimal b = new java.math.BigDecimal(num(strFee))
      .multiply(new java.math.BigDecimal("100"))
      .divide(new java.math.BigDecimal(lngSetl), 3, java.math.RoundingMode.HALF_UP);
  return "(" + b.stripTrailingZeros().toPlainString() + "%)";
}
// 발주계약서 상태코드. 정의에 없으면 코드를 그대로 보인다.
String orderStatusNm(String s) {
  s = StrUtil.nvl(s).trim();
  for (String[] f : CyclnOrderVO.ORDER_STATUS) {
    if (f[0].equals(s)) return f[1];
  }
  return s;
}
// 매매계약정보·결제예정정보 제목 오른쪽의 재전송·상태값 변경 버튼과 상태 선택칸.
// 고를 수 있는 구매사 취소요청·판매사 취소요청만 보인다.
// 막는 사유(CL090 먼저 취소 등)가 있으면 버튼을 눌렀을 때 알린다.
String tmsgCtrl(CyclnOrderDetailVO vo, String strKncd) {
  StringBuilder sb = new StringBuilder("<span class='tmsg-ctrl'>");
  if (vo.isTmsgFailed(strKncd)) {
    sb.append("<a onclick='resendTmsg(\"").append(strKncd).append("\");' class='btn'>재전송</a> ");
  }
  if (vo.canAdminCancel(strKncd)) {
    String strWhy = vo.getAdminCancelError(strKncd).replace("'", "&#39;").replace("\"", "&quot;");
    sb.append("<a onclick='openStatus(\"").append(strKncd).append("\", this);' data-why=\"").append(strWhy)
      .append("\" class='btn darkred'>상태값 변경</a>");
  }
  sb.append("</span>");
  return sb.toString();
}
String tmsgPanel(CyclnOrderDetailVO vo, String strKncd) {
  StringBuilder sb = new StringBuilder();
  if (vo.canAdminCancel(strKncd)) {
    String strNow = StrUtil.nvl(vo.STATUS).trim();
    sb.append("<div id='status_").append(strKncd).append("' class='status-panel' style='display:none;'>");
    for (String[] f : CyclnOrderVO.ORDER_STATUS) {
      if (!f[0].equals(CyclnOrderVO.STATUS_BUYER_CANREQ) && !f[0].equals(CyclnOrderVO.STATUS_SELLER_CANREQ)) continue;
      sb.append("<label>")
        .append("<input type='radio' name='status_").append(strKncd).append("' value='").append(f[0]).append("'")
        .append(f[0].equals(strNow) ? " checked" : "").append("> ")
        .append(f[1]).append("</label>");
    }
    sb.append("<a onclick='changeStatus(\"").append(strKncd).append("\");' class='btn darkred'>변경</a>")
      .append(" <a onclick='$(\"#status_").append(strKncd).append("\").hide();' class='btn'>닫기</a></div>");
  }
  return sb.toString();
}
// 전문 처리상태(CYCLN_QUEUE.STATUS). 전문이 없으면 '-'.
String queueStatusNm(String s) {
  s = StrUtil.nvl(s).trim();
  if (s.equals(""))  return "-";
  if (s.equals("0")) return "전송대기";
  if (s.equals("1")) return "처리중";
  if (s.equals("2")) return "완료";
  if (s.equals("9")) return "실패";
  return s;
}
// 거래구분(TRX_CLS). 01-등록, 02-취소.
String trxClsNm(String s) {
  s = StrUtil.nvl(s).trim();
  if (s.equals("01")) return "등록";
  if (s.equals("02")) return "변경";
  if (s.equals("03")) return "취소";
  return dash(s);
}
// 결제통보 거래구분. 01-결제, 02-취소, 03-싸이클론 대출, 04-싸이클론 대출취소.
String trxClsPayNm(String s) {
  s = StrUtil.nvl(s).trim();
  if (s.equals("01")) return "구매자금 결제";
  if (s.equals("02")) return "구매자금 결제취소";
  if (s.equals("03")) return "싸이클론 대출";
  if (s.equals("04")) return "싸이클론 대출취소";
  return dash(s);
}
%>
<%
String strOrderNo = StrUtil.nvl(request.getParameter("orderno"), "");

CyclnOrderDetailVO vo = null;
if (!strOrderNo.equals("")) {
  vo = new CyclnBean().CYCLN_ORDER_DETAIL_PROC(strOrderNo);
}
if (vo==null) {
  out.println("<script>alert('주문 정보를 찾을 수 없습니다.');history.back();</script>");
  return;
}

// 제품 목록 합계
long lngSumPrice = 0L, lngSumTax = 0L, lngSumTotal = 0L;
for (CyclnOrderDetailVO.ItemVO ivo : vo.ITEMS) {
  lngSumPrice += num(ivo.PRICE);
  lngSumTax   += num(ivo.TAXAMT);
  lngSumTotal += num(ivo.TOTALAMT);
}

// 결제통보 합계
long lngSumSfcp = 0L, lngSumLoan = 0L, lngSumFee = 0L;
for (CyclnOrderDetailVO.Cl100VO r : vo.CL100) {
  lngSumSfcp += num(r.SFCP_SETL_PRIC);
  lngSumLoan += num(r.BYCA_LOAN_PRIC);
  lngSumFee  += num(r.FEE_AMT);
}
%>

<%-- 이 파일을 include 하는 두 화면이 같이 쓰도록 여기 둔다. --%>
<style>
h3 .tmsg-ctrl {float:right;font-size:12px;font-weight:normal;}
.status-panel {margin:5px 0 10px;padding:10px;border:1px solid #ddd;background:#fafafa;}
.status-panel label {display:inline-block;margin:0 14px 6px 0;white-space:nowrap;}
</style>

<table class='detail summary'>
  <tbody>
    <tr>
      <th class='left'>매매계약번호</th>
      <td class='left'><strong><%=vo.ORDERNO%></strong></td>
      <th class='left'>구매기업</th>
      <td class='left'><%=cpyLink(vo.CPYBUYER, vo.BC_NAME, request.getContextPath())%></td>
      <th class='left'>판매기업</th>
      <td class='left'><%=cpyLink(vo.CPYSELLER, vo.SC_NAME, request.getContextPath())%></td>
    </tr>
  </tbody>
</table>

<h3>발주계약서정보</h3>

<table class='detail'>
  <tbody>
    <tr>
      <th class='left'>발주계약서명</th>
      <td class='left' colspan='3'><%=dash(vo.ORDERNAME)%></td>
    </tr>
    <tr>
      <th class='left'>거래일자</th>
      <td class='left'><%=ymd(vo.TRADEDATE)%></td>
      <th class='left'>요청납기일</th>
      <td class='left'><%=ymd(vo.REQDLVDATE)%></td>
    </tr>
    <tr>
      <th class='left'>발주계약서 상태</th>
      <td class='left'><%=orderStatusNm(vo.STATUS)%></td>
      <th class='left'>도착지</th>
      <td class='left'><%=dash(vo.DLVADDRESS)%></td>
    </tr>
  </tbody>
</table>

<h3>제품정보</h3>

<table class='detail'>
  <thead>
    <tr>
      <th class='left'>제품코드</th>
      <th class='left'>제품명</th>
      <th class='right'>요청수량</th>
      <th class='right'>요청단가</th>
      <th class='right'>납품수량</th>
      <th class='right'>납품단가</th>
      <th class='right'>세액</th>
      <th class='right'>합계금액</th>
    </tr>
  </thead>
  <tbody>
<%
if (vo.ITEMS.size()>0) {
  for (CyclnOrderDetailVO.ItemVO ivo : vo.ITEMS) {
%>
    <tr>
      <td class='left'><%=dash(ivo.PRD_ID)%></td>
      <td class='left'><%=dash(ivo.PRD_TITLE)%></td>
      <td class='right'><%=dash(ivo.REQQTY)%></td>
      <td class='right'><%=amt(ivo.REQPRICE)%></td>
      <td class='right'><%=dash(ivo.QTY)%></td>
      <td class='right'><%=amt(ivo.PRICE)%></td>
      <td class='right'><%=amt(ivo.TAXAMT)%></td>
      <td class='right'><%=amt(ivo.TOTALAMT)%></td>
    </tr>
<%
  }
%>
    <tr class='sum'>
      <td class='right' colspan='5'>합계금액</td>
      <td class='right'><%=amt(Long.toString(lngSumPrice))%></td>
      <td class='right'><%=amt(Long.toString(lngSumTax))%></td>
      <td class='right'><%=amt(Long.toString(lngSumTotal))%><span id='total_kor'></span></td>
    </tr>
<%
} else out.println("<tr><td colspan='8' class='noentry'>제품 정보가 없습니다.</td></tr>");
%>
  </tbody>
</table>

<h3>매매계약정보<%=tmsgCtrl(vo, "CL080")%></h3>
<%=tmsgPanel(vo, "CL080")%>

<table class='detail'>
  <thead>
    <tr>
      <th class='left'>전문요청일</th>
      <th class='left'>거래품목</th>
      <th class='left'>납품기한</th>
      <th class='right'>매매금액</th>
      <th class='left'>대출여부</th>
      <th class='left'>거래구분</th>
      <th class='left'>상태</th>
    </tr>
  </thead>
  <tbody>
<%
if (vo.CL080.size()>0) {
  for (CyclnOrderDetailVO.Cl080VO r : vo.CL080) {
%>
    <tr>
      <td class='left'><%=ymd(r.REQ_YMD)%></td>
      <td class='left'><%=dash(r.PURC_ITEM)%></td>
      <td class='left'><%=ymd(r.DLVR_YMD)%></td>
      <td class='right'><%=amt(r.PURC_PRIC)%></td>
      <td class='left'><%=dash(r.LOAN_YN)%></td>
      <td class='left'><%=trxClsNm(r.TRX_CLS)%></td>
      <td class='left'><%=queueStatusNm(r.STATUS)%></td>
    </tr>
<%
  }
} else out.println("<tr><td colspan='7' class='noentry'>조회된 내용이 없습니다.</td></tr>");
%>
  </tbody>
</table>

<h3>결제예정정보<%=tmsgCtrl(vo, "CL090")%></h3>
<%=tmsgPanel(vo, "CL090")%>

<table class='detail'>
  <thead>
    <tr>
      <th class='left'>전문요청일</th>
      <th class='right'>매매금액</th>
      <th class='left'>결제예정일</th>
      <th class='right'>결제예정금액</th>
      <th class='left'>세금계산서 발행일</th>
      <th class='left'>거래구분</th>
      <th class='left'>상태</th>
    </tr>
  </thead>
  <tbody>
<%
if (vo.CL090.size()>0) {
  for (CyclnOrderDetailVO.Cl090VO r : vo.CL090) {
%>
    <tr>
      <td class='left'><%=ymd(r.REQ_YMD)%></td>
      <td class='right'><%=amt(r.PURC_PRIC)%></td>
      <td class='left'><%=ymd(r.SETL_PLN_YMD)%></td>
      <td class='right'><%=amt(r.SETL_PLN_PRIC)%></td>
      <td class='left'><%=ymd(r.TAX_ISSU_YMD)%></td>
      <td class='left'><%=trxClsNm(r.TRX_CLS)%></td>
      <td class='left'><%=queueStatusNm(r.STATUS)%></td>
    </tr>
<%
  }
} else out.println("<tr><td colspan='7' class='noentry'>조회된 내용이 없습니다.</td></tr>");
%>
  </tbody>
</table>

<h3>결제통보</h3>

<table class='detail'>
  <thead>
    <tr>
      <th class='left'>전문요청일</th>
      <th class='left'>만기일</th>
      <th class='right'>결제금액</th>
      <th class='right'>자기자금결제금액</th>
      <th class='right'>구매자금대출금액</th>
      <th class='right'>수수료(율)</th>
      <th class='left'>거래구분</th>
      <th class='left'>상태</th>
    </tr>
  </thead>
  <tbody>
<%
if (vo.CL100.size()>0) {
  for (CyclnOrderDetailVO.Cl100VO r : vo.CL100) {
%>
    <tr>
      <td class='left'><%=ymd(r.REQ_YMD)%></td>
      <td class='left'><%=ymd(r.MTR_YMD)%></td>
      <td class='right'><%=amt(r.SETL_PRIC)%></td>
      <td class='right'><%=amt(r.SFCP_SETL_PRIC)%></td>
      <td class='right'><%=amt(r.BYCA_LOAN_PRIC)%></td>
      <td class='right'><%=amt(r.FEE_AMT)%>원<%=feeRate(r.FEE_AMT, r.SETL_PRIC)%></td>
      <td class='left'><%=trxClsPayNm(r.TRX_CLS)%></td>
      <td class='left'><%=queueStatusNm(r.STATUS)%></td>
    </tr>
<%
  }
%>
    <tr class='sum'>
      <td class='right' colspan='3'>합계금액</td>
      <td class='right'><%=amt(Long.toString(lngSumSfcp))%>원</td>
      <td class='right'><%=amt(Long.toString(lngSumLoan))%>원</td>
      <td class='right'><%=amt(Long.toString(lngSumFee))%>원<span id='fee_kor'></span></td>
      <td colspan='2'></td>
    </tr>
<%
} else out.println("<tr><td colspan='8' class='noentry'>조회된 내용이 없습니다.</td></tr>");
%>
  </tbody>
</table>

<script>
$(document).ready(function(){
  $("#total_kor").text("(" + numberToKorean(<%=lngSumTotal%>) + "원)");
  $("#fee_kor").text("(" + numberToKorean(<%=lngSumFee%>) + "원)");
});
var TMSG_NM = {"CL080":"매매계약정보", "CL090":"결제예정정보"};
/* 전문 처리. 전문은 전송대기로 등록만 하고 전송은 통신서버가 한다. 끝나면 화면을 다시 읽어 처리상태를 보인다. */
function postTmsg(param, okMsg) {
  param.orderno = "<%=vo.ORDERNO%>";
  $.post("<%=request.getContextPath()%>/mgr/trade/CyclnOrderStatusProc.jsp", param, function(data) {
    var json = null;
    try { json = JSON.parse($.trim(data)); } catch (e) { json = null; }
    if (json === null) { showAlert("전문 등록에 실패했습니다."); return; }
    if (json.result != "ok") { showAlert(json.msg); return; }
    showAlert(okMsg, function() { window.location.reload(); });
  }).fail(function() { showAlert("전문 등록에 실패했습니다. 잠시 후 다시 시도하십시오."); });
}
/* 상태값 변경 칸을 연다. 막는 사유가 있으면 알리기만 한다. */
function openStatus(kncd, btn) {
  var why = $(btn).attr("data-why");
  if (why) { showAlert(why); return; }
  $("#status_" + kncd).show();
}
/* 고른 취소요청 상태로 바꾸고 그 전문의 취소(03)를 보낸다. */
function changeStatus(kncd) {
  var $sel = $("input[name='status_" + kncd + "']:checked");
  if ($sel.length == 0) { showAlert("바꿀 상태를 고르십시오."); return; }
  var nm = $.trim($sel.parent().text());
  showCustomConfirm("상태를 '" + nm + "'(으)로 바꾸고<br/>" + TMSG_NM[kncd] + " 취소 전문을 보내시겠습니까?", function() {
    postTmsg({"action":"STATUS", "kncd":kncd, "status":$sel.val()}, TMSG_NM[kncd] + " 취소 전문을 등록했습니다.");
  }, function(){});
}
/* 실패한 마지막 전문을 같은 내용으로 다시 보낸다. */
function resendTmsg(kncd) {
  showCustomConfirm(TMSG_NM[kncd] + " 전문을 다시 보내시겠습니까?", function() {
    postTmsg({"action":"RESEND", "kncd":kncd}, TMSG_NM[kncd] + " 전문을 다시 등록했습니다.");
  }, function(){});
}
</script>
