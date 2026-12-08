<%@ page contentType="text/html;charset=utf-8"%>
<%@ page import="java.util.ArrayList" %>
<%@ page import="java.util.UUID" %>
<%@ page import="kr.co.funology.fw.mgr.ConfigurationMgr" %>
<%@ page import="kr.co.funology.fw.util.DateTimeUtil" %>
<%@ page import="kr.co.funology.fw.util.IntegerCryptoUtil" %>
<%@ page import="kr.co.funology.fw.util.WebPageCtrlUtil" %>
<%@ page import="kr.co.funology.fw.util.StrUtil" %>
<%@ page import="kr.co.funology.fw.util.FormatUtil" %>
<%@ page import="kr.co.funology.fw.util.CryptoDESUtil" %>
<%@ page import="kr.co.mp.c.*" %>
<%@ include file="../ManagerLoginCheck.jsp" %>
<%
request.setCharacterEncoding("utf-8");
WebPageCtrlUtil.setHistoryBack(request, session);

CompanyVO pvo  = new CompanyVO();
String strPage = (StrUtil.nvl(request.getParameter("page"), "1")).replaceAll("-", "");
if (StrUtil.isOnlyNumeric(strPage)) pvo.PAGE = Integer.parseInt(strPage);
else pvo.PAGE = 1;
pvo.ROW_CNT = 20;
pvo.CPY_BUSINESS_NO    = StrUtil.nvl(request.getParameter("bizno")).replaceAll("-", "");
pvo.CPY_NAME           = StrUtil.nvl(request.getParameter("nm"));
pvo.CPY_GUBUN          = StrUtil.nvl(request.getParameter("gubun"), "0");
pvo.CU_USE_YN          = StrUtil.nvl(request.getParameter("cu_use_yn"), "X");
pvo.MOBILE_YN          = StrUtil.nvl(request.getParameter("mobile_yn"), "X");
pvo.REVERSE_YN         = StrUtil.nvl(request.getParameter("reverse_yn"), "X");
pvo.SIGN_EXCLUDE_YN    = StrUtil.nvl(request.getParameter("sign_exclude_yn"), "X");
pvo.CONFIRM_SETTLE_YN  = StrUtil.nvl(request.getParameter("confirm_settle_yn"), "X");
pvo.MPTAX_MONTH_USE_YN = StrUtil.nvl(request.getParameter("mptax_month_use_yn"), "X");
pvo.CST_ID             = StrUtil.nvl(request.getParameter("cst_id"), "0");
pvo.PHONE              = StrUtil.nvl(request.getParameter("tel")).replaceAll("-", "");
pvo.CPY_ADDR           = StrUtil.nvl(request.getParameter("addr")).trim();

ArrayList<CompanyVO> arr = new CustomerBean().COMPANY_SEARCH_PROC(pvo);
int intTotalCnt = 0;
%>
<%@ include file="../Header.jsp" %>
<!-- page head block -->
<title>회원관리</title>
<style>
.bigo span {padding:2px;border:1px solid #bbb;margin-right:5px;}
.searchbox label.long {
  display: inline-block;
  min-width: 80px;
}
table.searchbox td {overflow:visible;}
.chk-dropdown {position:relative;display:inline-block;}
.chk-dropdown summary {cursor:pointer;padding:4px 10px;border:1px solid #bbb;background:#fff;list-style:none;user-select:none;}
.chk-dropdown summary::-webkit-details-marker {display:none;}
.chk-dropdown summary::after {content:' ▾';}
.chk-dropdown .chk-list {position:absolute;z-index:100;top:100%;left:0;background:#fff;border:1px solid #bbb;padding:6px 10px;white-space:nowrap;box-shadow:0 2px 6px rgba(0,0,0,.15);}
.chk-dropdown .chk-list label {display:block;width:auto;min-width:auto;padding:3px 0;cursor:pointer;}
.chk-dropdown .chk-list input {min-width:auto !important;width:auto !important;}
</style>
<script>
function goPage(p) {
  document.frmSearch.page.value = p;
  document.frmSearch.action = "Companies.jsp";
  document.frmSearch.target = "_top";
  document.frmSearch.submit();
}
function goDetail(url) {
  document.frmSearch.cpy_id.value = url;
  document.frmSearch.action = "Company.jsp";
  document.frmSearch.target = "_top";
  document.frmSearch.submit();
}
$(document).ready(function(){
  $(".searchbox input[name='bizno'], .searchbox input[name='nm'], .searchbox input[name='tel'], .searchbox input[name='addr']").keydown(function(key) {
    if (key.keyCode == 13) goPage(1);
  });
  $("a.magnify").on("click", function() {
  	if ($("table.searchbox").is(":visible")) $("table.searchbox").slideUp();
  	else $("table.searchbox").slideDown();
  });

  // 상세조건 드롭다운: 선택 개수 표시, 바깥 클릭 시 닫기, 변경 후 닫히면 검색
  var $dd = $("details.chk-dropdown");
  var $chk = $dd.find("input[type='checkbox']");
  var initState = $chk.map(function(){ return this.checked; }).get().join();
  function updateSummary() {
    var n = $chk.filter(":checked").length;
    $dd.find("summary").text(n > 0 ? "상세조건 (" + n + ")" : "상세조건");
  }
  updateSummary();
  $chk.on("change", updateSummary);
  $(document).on("click", function(e) {
    if ($dd.prop("open") && !$(e.target).closest("details.chk-dropdown").length) $dd.prop("open", false);
  });
  $dd.on("toggle", function() {
    if (!this.open && $chk.map(function(){ return this.checked; }).get().join() != initState) goPage(1);
  });
});
</script>
<!-- // page head block -->
<%@ include file="../Navigation.jsp" %>

<div class='page-title-block'>
  <span class='title'>회원관리</span>
  <span class='more'>
    <a class='btn magnify white mobile_show'>검색</a>
  </span>
</div>

<form name='frmSearch' method="post" autocomplete="off">
<input type='hidden' name='page' value='<%=pvo.PAGE%>'>
<input type='hidden' name='cpy_id' value=''>
<table class='searchbox mobile_hide'>
<tbody>
  <tr>
    <td>
     <ul>
        <li>
          <label>사업자번호</label>
          <input type='text' name='bizno' maxlength='12' pattern="[0-9]+" onkeypress='return checkNumber(event)' value='<%=pvo.CPY_BUSINESS_NO %>' placeholder='사업자번호'>
        </li>
        <li>
          <label class= "long">회사명/대표자</label>
		  <input type='text' name='nm' maxlength='20' value='<%=pvo.CPY_NAME %>' placeholder='회사명 또는 대표자명'>
        </li>
        <li>
          <label class= "long">담당자 전화번호</label>
		  <input type='text' name='tel' maxlength='20' value='<%=pvo.PHONE %>' placeholder='담당자 전화번호'>
        </li>
        <li>
          <label>주소</label>
		  <input type='text' name='addr' maxlength='100' value='<%=pvo.CPY_ADDR %>' placeholder='주소'>
        </li>
        <li>
          <label>회원구분</label>
          <select name='gubun'  onchange='goPage(1);'>
          <option value='0'<%=(pvo.CPY_GUBUN.equals("0"))?" selected":"" %>>전체</option>
          <option value='1'<%=(pvo.CPY_GUBUN.equals("1"))?" selected":"" %>>구매사</option>
          <option value='2'<%=(pvo.CPY_GUBUN.equals("2"))?" selected":"" %>>판매사</option>
          <option value='3'<%=(pvo.CPY_GUBUN.equals("3"))?" selected":"" %>>구매&판매사</option>
          </select>
        </li>
        <li>
          <details class='chk-dropdown'>
            <summary>상세조건</summary>
            <div class='chk-list'>
              <label><input type='checkbox' name='cst_id' value='1' <%=(pvo.CST_ID.equals("1"))?"checked":"" %>> 미승인</label>
              <label><input type='checkbox' name='cu_use_yn' value='Y' <%=(pvo.CU_USE_YN.equals("Y"))?"checked":"" %>> 스크랩거래</label>
              <label><input type='checkbox' name='confirm_settle_yn' value='Y' <%=(pvo.CONFIRM_SETTLE_YN.equals("Y"))?"checked":"" %>> 확인결제</label>
              <label><input type='checkbox' name='mobile_yn' value='Y' <%=(pvo.MOBILE_YN.equals("Y"))?"checked":"" %>> 모바일승인</label>
              <label><input type='checkbox' name='reverse_yn' value='Y' <%=(pvo.REVERSE_YN.equals("Y"))?"checked":"" %>> 역발행</label>
              <label><input type='checkbox' name='sign_exclude_yn' value='Y' <%=(pvo.SIGN_EXCLUDE_YN.equals("Y"))?"checked":"" %>> 서명예외</label>
              <label><input type='checkbox' name='mptax_month_use_yn' value='Y' <%=(pvo.MPTAX_MONTH_USE_YN.equals("Y"))?"checked":"" %>> 월합발행</label>
            </div>
          </details>
        </li>
      </ul>
    </td>
    <td class='fill'></td>
    <td class='btn' style='text-align:right;'>
      <a onclick='javascript:goPage(1);'><i class="fa-solid fa-magnifying-glass" style='font-size:1.7em;margin-right:10px;'></i></a>
      <a href='Companies.jsp'><i class="fa-solid fa-rotate-right" style='font-size:1.7em;margin-right:10px;'></i></a>
    </td>
  </tr>
</tbody>
</table>
</form>


<table id='target-list' class='list detail clickable-tr'>
  <thead>
   <tr class='mobile_hide'>
     <th class='left'>구분</th>
     <th class='left'>사업자번호</th>
     <th class='left'>회사명</th>
     <th class='left'>대표자명</th>
     <th class='left'>소재지</th>
     <th class='left'>등록일</th>
     <th class='left'>승인일</th>
     <th class='left'>비고</th>
   </tr>
  </thead>
  <tbody>
<%
if (arr!=null && arr.size()>0) {
  for (int i = 0; i < arr.size();) {
    CompanyVO v = arr.remove(i);
    intTotalCnt = v.TOTAL_CNT;
    String strId = IntegerCryptoUtil.crypt(v.CPY_ID);
%>
   <tr onclick='goDetail("<%=strId %>");'>
     <td class='mobile_hide'><%
     if (v.CPY_GUBUN.equals("1")) out.print("구매사");
     else if (v.CPY_GUBUN.equals("2")) out.print("판매사");
     else out.print("구매&amp;판매사");
     %></td>
     <td><%=FormatUtil.addDashBizNo(v.CPY_BUSINESS_NO) %><div class='mobile_show'><br/><%=v.CPY_NAME %> (<%=v.CPY_CEO_NAME %>)</div></td>
     <td class='mobile_hide'><%=v.CPY_NAME %></td>
     <td class='mobile_hide'><%=v.CPY_CEO_NAME %></td>
     <td class='mobile_hide'><%=v.CPY_ADDR %></td>
     <td class='mobile_hide'><%=v.CPY_CREDATE %></td>
     <td class='mobile_hide'><%=v.CPY_VALIDATE %></td>
     <td class='mobile_hide bigo'>
       <%=(v.CU_USE_YN.equals("Y"))?"<span>스크랩</span>":"" %>
       <%=(v.CONFIRM_SETTLE_YN.equals("Y"))?"<span>확인결제</span>":"" %>
       <%=(v.MOBILE_YN.equals("Y"))?"<span>모바일승인</span>":"" %>
       <%=(v.REVERSE_YN.equals("Y"))?"<span>역발행</span>":"" %>
       <%=(v.SIGN_EXCLUDE_YN.equals("Y"))?"<span>서명예외</span>":"" %>
       <%=(v.MPTAX_MONTH_USE_YN.equals("Y"))?"<span>월합발행</span>":"" %>
       <%=(v.CPY_DISHONOR.equals("3"))?"<span>폐업</span>":(v.CPY_DISHONOR.equals("4"))?"<span>휴업</span>":"" %>
     </td>
   </tr>
<%
	}
}
%>
  </tbody>
</table>

<div id="paging">
  <script>
  getPaging('goPage','<%=pvo.PAGE%>', '<%=intTotalCnt%>', '<%=pvo.ROW_CNT%>', 5, '');
  </script>
</div>

<%@ include file="../Footer.jsp" %>
