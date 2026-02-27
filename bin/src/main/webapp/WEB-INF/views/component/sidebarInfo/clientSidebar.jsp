<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<!-- 화주의 사이드바 메뉴를 표시하는 컴포넌트 -->
<div id="menu-shipper" class="menu-group">

	<a href="/client/member/dashboard/dashboard" class="menu-category no-arrow"
		style="display: flex; text-decoration: none; cursor: pointer; justify-content: center;">
		대시보드 </a>

	<div class="menu-category">정보센터</div>
	<ul class="sidebar-menu">
		<li><a href="/client/information/notice/noticelist">공지사항</a></li>
		<li><a href="/client/information/announcement/announcement_list">행정예고</a></li>
		<li><a href="/client/information/complaint/complaint_list">민원사항</a></li>
	</ul>

	<div class="menu-category">기준정보 조회</div>
	<ul class="sidebar-menu">
		<li><a href="#">HS코드 및 세율 조회</a></li>
		<li><a href="#">자료실/양식 다운로드</a></li>
	</ul>

	<div class="menu-category">화물/물류 정보</div>
	<ul class="sidebar-menu">
		<li><a href="#">화물 진행정보 조회</a></li>
		<li><a href="#">화물관리번호 조회</a></li>
		<li><a href="#">예외처리 조회</a></li>
	</ul>

	<div class="menu-category">수입 진행 관리</div>
	<ul class="sidebar-menu">
		<li><a href="/client/ims/imswrite/importBase">수입신고서 작성</a></li>
		<li><a href="/client/ims/status/list">수입신고 현황 조회</a></li>
		<li><a href="#">수입신고 반려 이력</a></li>
		<li>
		<a href="/client/ims/importreport/list">수입신고 완료/필증 다운로드</a>
		</li>
	</ul>

	<div class="menu-category">수출 진행 관리</div>
	<ul class="sidebar-menu">
		<li><a href="/client/exp/expwrite/exportBase">수출신고서 작성</a></li>
		<li><a href="/client/exp/status/list">수출 신고 현황 조회</a></li>
		<li><a href="#">수출신고 반려 이력</a></li>
		<li><a href="#">수출신고 완료/필증 다운로드</a></li>
	</ul>
	
	<div class="menu-category">보완 정정 관리</div>
	<ul class="sidebar-menu">
		<li><a href="#">수입신고 정정요청 신청</a></li>
		<li><a href="#">수입신고 보완요청 신청</a></li>
		<li><a href="#">수출신고서 정정요청 신청</a></li>
		<li><a href="#">수출신고서 보완요청 신청</a></li>
	</ul>

	<div class="menu-category">세액 및 납부</div>
	<ul class="sidebar-menu">
		<li><a href="/client/pay/payment/payment">고지서 조회</a></li>
		<li><a href="#">납부 이력 조회</a></li>
		<li><a href="#">미납 세액 조회</a></li>
	</ul>

	<div class="menu-category">증명 관리</div>
	<ul class="sidebar-menu">
		<li><a href="#">FTA 원산지 증명 관리</a></li>
		<li><a href="#">전략물자 판정서</a></li>
	</ul>
	
	<div class="menu-category">사후 관리</div>
	<ul class="sidebar-menu">
		<li><a href="#">사후대상 통지 조회</a></li>
		<li><a href="#">증빙자료 제출</a></li>
		<li><a href="#">추징 조회</a></li>
		<li><a href="#">사후대상 결과 조회</a></li>
		<li><a href="#">법규 위반/제재 이력</a></li>
	</ul>

	<div class="menu-category">관세 환급</div>
	<ul class="sidebar-menu">
		<li><a href="#">개별 환급신청</a></li>
		<li><a href="#">환급 심사/지급 현황</a></li>
	</ul>
</div>